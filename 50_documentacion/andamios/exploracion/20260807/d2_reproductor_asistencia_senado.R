# =============================================================================
# d2_reproductor_asistencia_senado.R
# -----------------------------------------------------------------------------
# Proposito: re-derivar, con codigo independiente del resto de la auditoria, si
#            el Senado expone ASISTENCIA NOMINAL POR SESION (veredicto D2).
# Naturaleza: diagnostico de SOLO LECTURA. No forma parte del pipeline.
# Fuente:    https://web-back.senado.cl/api/  (backend JSON del sitio del Senado)
# Cortesia:  Sys.sleep(0.5) entre llamadas; toda respuesta se cachea y NO se
#            re-descarga; la rama se detiene sola a los 3 fallos.
# Salidas:   d2_*.json / d2_*.rds / _d2_*.csv en 20_insumos/exploracion/20260807/
# Ejecutar:  Rscript 20_insumos/exploracion/20260807/d2_reproductor_asistencia_senado.R
# =============================================================================

# =============================================================================
# d2_red_01_descubrir.R  — verificacion INDEPENDIENTE de asistencia nominal
# por sesion en el Senado. Codigo propio, cache propio (prefijo d2_).
# Cortesia: Sys.sleep(0.5) entre llamadas; nunca re-descarga un archivo propio.
# =============================================================================
ROOT <- here::here()
source(file.path(ROOT, "10_utils", "10_utils.R"))
instalar_si_falta(c("httr", "jsonlite", "fs"))
library(httr); library(jsonlite)

DIR <- file.path(ROOT, "20_insumos", "exploracion", "20260807")
fs::dir_create(DIR)
MAN <- file.path(DIR, "_manifiesto_d2_asistencia_senado.csv")
UA  <- "Mozilla/5.0 (transparencia_legislativa_chile; R; auditoria datos publicos)"
BASE <- "https://web-back.senado.cl/api/"

reg <- function(url, archivo, status, ct, bytes, error = NA) {
  f <- data.frame(url = url, archivo = archivo, status = as.character(status),
                  content_type = ct, bytes = bytes, error = error,
                  ts = format(Sys.time()), stringsAsFactors = FALSE)
  if (file.exists(MAN)) {
    p <- utils::read.csv(MAN, colClasses = "character", stringsAsFactors = FALSE)
    utils::write.csv(rbind(p, f), MAN, row.names = FALSE)
  } else utils::write.csv(f, MAN, row.names = FALSE)
}

FALLOS <- 0L
get_json <- function(url, archivo) {
  ruta <- file.path(DIR, archivo)
  if (file.exists(ruta)) return(list(cache = TRUE, ruta = ruta, status = "cache"))
  if (FALLOS >= 3L) { cat("!! 3 fallos acumulados: rama detenida, no se reintenta.\n"); return(NULL) }
  Sys.sleep(0.5)
  r <- tryCatch(GET(url, timeout(45), user_agent(UA),
                    add_headers(Accept = "application/json")), error = function(e) e)
  if (inherits(r, "error")) {
    FALLOS <<- FALLOS + 1L
    reg(url, NA, NA, NA, NA, conditionMessage(r))
    cat("ERROR de red:", url, "-", conditionMessage(r), "\n"); return(NULL)
  }
  st <- status_code(r); ct <- headers(r)[["content-type"]] %||% "?"
  raw <- content(r, as = "raw"); writeBin(raw, ruta)
  reg(url, archivo, st, ct, length(raw))
  if (!(st %in% c(200L, 404L))) FALLOS <<- FALLOS + 1L
  list(cache = FALSE, ruta = ruta, status = st, ct = ct, bytes = length(raw))
}
es_json <- function(ruta) {
  txt <- readChar(ruta, min(200, file.info(ruta)$size), useBytes = TRUE)
  !grepl("^\\s*<", txt)
}
leer <- function(archivo) jsonlite::fromJSON(file.path(DIR, archivo), simplifyVector = TRUE)

# ---------------------------------------------------------------------------
cat("=== A. legislaturas (para obtener la vigente con id REAL) ===\n")
get_json(paste0(BASE, "legislatures?limit=100"), "d2_legislatures_limit100.json")
L <- leer("d2_legislatures_limit100.json")$data
cat("filas devueltas:", nrow(L), "| columnas:", paste(names(L), collapse = ", "), "\n")
L$INI <- as.Date(L$INICIO, format = "%d/%m/%Y")
L$FIN <- as.Date(L$TERMINO, format = "%d/%m/%Y")
HOY <- as.Date("2026-08-07")
vig <- L[!is.na(L$INI) & L$INI <= HOY & (is.na(L$FIN) | L$FIN >= HOY), ]
print(vig)
ID_LEG <- vig$ID_LEGISLATURA[1]
cat("ID_LEGISLATURA vigente (derivado por fecha, no asumido):", ID_LEG, "\n")

cat("\n=== B. padron: ids REALES de senador ===\n")
get_json(paste0(BASE, "parlamentarios?vigentes=1&limit=300"), "d2_parlamentarios_vigentes.json")
P <- leer("d2_parlamentarios_vigentes.json")$data
cat("total declarado:", P$total, "| filas:", nrow(P$data), "\n")
R <- P$data
cat("tabla CAMARA:\n"); print(table(R$CAMARA, useNA = "ifany"))
SEN <- R[R$CAMARA == "S", ]
cat("filas CAMARA=='S':", nrow(SEN), "| ID_PARLAMENTARIO distintos:",
    length(unique(SEN$ID_PARLAMENTARIO)), "\n")
cat("rango de ids:", min(as.integer(SEN$ID_PARLAMENTARIO)), "-",
    max(as.integer(SEN$ID_PARLAMENTARIO)), "\n")
saveRDS(SEN, file.path(DIR, "d2_padron_senadores_vigentes.rds"))

cat("\n=== C. catalogo de sesiones de la legislatura vigente ===\n")
get_json(sprintf("%ssessions?id_legislatura=%s&limit=500", BASE, ID_LEG),
         sprintf("d2_sessions_leg_%s.json", ID_LEG))
S <- leer(sprintf("d2_sessions_leg_%s.json", ID_LEG))$data
cat("total declarado:", S$total, "| filas:", nrow(S$data), "\n")
SES <- S$data
cat("columnas:", paste(names(SES), collapse = ", "), "\n")
SES$FECHA_D <- as.Date(SES$FECHA, format = "%d/%m/%Y")
cat("ID_SESION distintos:", length(unique(SES$ID_SESION)), "de", nrow(SES), "filas\n")
cat("rango de fechas:", format(min(SES$FECHA_D, na.rm = TRUE)), "a",
    format(max(SES$FECHA_D, na.rm = TRUE)), "\n")
cat("celebradas hasta", format(HOY), ":", sum(SES$FECHA_D <= HOY, na.rm = TRUE),
    "| futuras:", sum(SES$FECHA_D > HOY, na.rm = TRUE), "\n")
cat("TIPO_SESION:\n"); print(table(SES$TIPO_SESION, useNA = "ifany"))
saveRDS(SES, file.path(DIR, "d2_sesiones_leg_vigente.rds"))
cat("\nprimeras 3 sesiones (ids reales que usare):\n")
print(SES[1:3, c("ID_SESION","NRO_SESION","FECHA","TIPO_SESION")])

# ---------------------------------------------------------------------------
# =============================================================================
# d2_red_02_asistencia.R — busqueda y caracterizacion de endpoints de asistencia
# Todo id usado aqui sale de d2_padron_senadores_vigentes.rds o de
# d2_sesiones_leg_vigente.rds, ambos devueltos por la propia API en el paso 01.
# =============================================================================
ROOT <- here::here()
source(file.path(ROOT, "10_utils", "10_utils.R"))
library(httr); library(jsonlite)
DIR <- file.path(ROOT, "20_insumos", "exploracion", "20260807")
MAN <- file.path(DIR, "_manifiesto_d2_asistencia_senado.csv")
UA  <- "Mozilla/5.0 (transparencia_legislativa_chile; R; auditoria datos publicos)"
BASE <- "https://web-back.senado.cl/api/"
reg <- function(url, archivo, status, ct, bytes, error = NA) {
  f <- data.frame(url = url, archivo = archivo, status = as.character(status),
                  content_type = ct, bytes = bytes, error = error,
                  ts = format(Sys.time()), stringsAsFactors = FALSE)
  if (file.exists(MAN)) {
    p <- utils::read.csv(MAN, colClasses = "character", stringsAsFactors = FALSE)
    utils::write.csv(rbind(p, f), MAN, row.names = FALSE)
  } else utils::write.csv(f, MAN, row.names = FALSE)
}
FALLOS <- 0L
get_json <- function(url, archivo) {
  ruta <- file.path(DIR, archivo)
  if (file.exists(ruta)) return(list(cache = TRUE, ruta = ruta, status = "cache"))
  if (FALLOS >= 3L) { cat("!! 3 fallos: rama detenida.\n"); return(NULL) }
  Sys.sleep(0.5)
  r <- tryCatch(GET(url, timeout(45), user_agent(UA),
                    add_headers(Accept = "application/json")), error = function(e) e)
  if (inherits(r, "error")) { FALLOS <<- FALLOS + 1L; reg(url, NA, NA, NA, NA, conditionMessage(r))
    cat("ERROR de red:", url, "\n"); return(NULL) }
  st <- status_code(r); ct <- headers(r)[["content-type"]] %||% "?"
  raw <- content(r, as = "raw"); writeBin(raw, ruta); reg(url, archivo, st, ct, length(raw))
  if (!(st %in% c(200L, 404L))) FALLOS <<- FALLOS + 1L
  list(cache = FALSE, ruta = ruta, status = st, ct = ct, bytes = length(raw))
}
es_json <- function(ruta) !grepl("^\\s*<", readChar(ruta, min(200, file.info(ruta)$size), useBytes = TRUE))
leer <- function(a) jsonlite::fromJSON(file.path(DIR, a), simplifyVector = TRUE)

SEN <- readRDS(file.path(DIR, "d2_padron_senadores_vigentes.rds"))
SES <- readRDS(file.path(DIR, "d2_sesiones_leg_vigente.rds"))
SES$FECHA_D <- as.Date(SES$FECHA, format = "%d/%m/%Y")
HOY <- as.Date("2026-08-07")
ID_LEG <- 507
# ids REALES
id_sen  <- SEN$ID_PARLAMENTARIO[1]
sen_ok  <- SES[SES$FECHA_D <= HOY, ]
id_ses_reciente <- sen_ok$ID_SESION[1]           # la mas reciente ya celebrada
id_ses_futura   <- SES$ID_SESION[SES$FECHA_D > HOY][1]
cat("ids reales que uso -> senador:", id_sen, "(", SEN$NOMBRE_COMPLETO[1], ")",
    "| sesion celebrada:", id_ses_reciente, "| sesion futura:", id_ses_futura, "\n\n")

cat("=== D. barrido de rutas candidatas de asistencia (status por ruta) ===\n")
cands <- list(
  c(sprintf("sessions/attendance?id_sesion=%s", id_ses_reciente), sprintf("d2_att_sesion_%s.json", id_ses_reciente)),
  c(sprintf("sessions/attendance?id_legislatura=%s", ID_LEG),      sprintf("d2_att_leg_%s.json", ID_LEG)),
  c(sprintf("sessions/attendance?id_parlamentario=%s", id_sen),    sprintf("d2_att_por_parlamentario_%s.json", id_sen)),
  c(sprintf("sessions/attendance?id_legislatura=%s&id_parlamentario=%s", ID_LEG, id_sen),
    sprintf("d2_att_leg_%s_parl_%s.json", ID_LEG, id_sen)),
  c(sprintf("sessions/attendance?id_sesion=%s&limit=200", id_ses_reciente),
    sprintf("d2_att_sesion_%s_limit200.json", id_ses_reciente)),
  c(sprintf("sessions/attendance?id_sesion=%s", id_ses_futura),    sprintf("d2_att_sesion_futura_%s.json", id_ses_futura)),
  c("sessions/attendance",                     "d2_att_sin_parametros.json"),
  c("attendance",                              "d2_probe_attendance.json"),
  c("asistencia",                              "d2_probe_asistencia.json"),
  c("sessions/asistencia",                     "d2_probe_sessions_asistencia.json"),
  c("parlamentarios/attendance",               "d2_probe_parlamentarios_attendance.json"),
  c("committees/attendance",                   "d2_probe_committees_attendance.json"),
  c("comisiones/attendance",                   "d2_probe_comisiones_attendance.json"),
  c("commissions/attendance",                  "d2_probe_commissions_attendance.json"),
  c(sprintf("sessions/attendance/commissions?id_legislatura=%s", ID_LEG), "d2_probe_att_commissions_leg.json"),
  c(sprintf("committees/attendance?id_legislatura=%s", ID_LEG), "d2_probe_committees_att_leg.json")
)
resumen <- list()
for (cd in cands) {
  r <- get_json(paste0(BASE, cd[1]), cd[2])
  if (is.null(r)) next
  ruta <- file.path(DIR, cd[2]); j <- if (es_json(ruta)) TRUE else FALSE
  resumen[[length(resumen)+1]] <- data.frame(ruta = cd[1], archivo = cd[2],
    status = as.character(r$status), json = j, bytes = file.info(ruta)$size,
    stringsAsFactors = FALSE)
  cat(sprintf("%-62s status=%-6s json=%-5s bytes=%s\n", cd[1], r$status, j, file.info(ruta)$size))
}
RES <- do.call(rbind, resumen)
utils::write.csv(RES, file.path(DIR, "_d2_barrido_rutas_asistencia.csv"), row.names = FALSE)

# =============================================================================
# d2_red_03_estructura.R — granularidad y campos de las dos variantes de
# sessions/attendance, sobre respuestas cacheadas en el paso 02.
# =============================================================================
ROOT <- here::here()
library(jsonlite)
DIR <- file.path(ROOT, "20_insumos", "exploracion", "20260807")
leer <- function(a) jsonlite::fromJSON(file.path(DIR, a), simplifyVector = TRUE)
byt  <- function(a) { p <- file.path(DIR, a); readBin(p, "raw", file.info(p)$size) }

cat("=== E1. VARIANTE ?id_sesion=10241 (sesion celebrada 05/08/2026) ===\n")
j <- leer("d2_att_sesion_10241.json")
cat("sobre de primer nivel:", paste(names(j), collapse = ", "), "\n")
cat("status:", j$status, "| results:", j$results, "\n")
cat("claves de data:", paste(names(j$data), collapse = ", "), "\n")
for (n in setdiff(names(j$data), "DATA"))
  cat(sprintf("  %-22s %s\n", n, paste(as.character(j$data[[n]]), collapse = " | ")))
D <- j$data$DATA
cat("class(DATA):", class(D)[1], "| filas:", nrow(D), "| columnas:", ncol(D), "\n")
cat("columnas de DATA:", paste(names(D), collapse = ", "), "\n")
cat("\nprimeras 6 filas:\n"); print(head(D, 6))
cat("\nGRANULARIDAD -> filas:", nrow(D),
    "| ID_PARLAMENTARIO distintos:", length(unique(D$ID_PARLAMENTARIO)),
    "| ID_SESION distintos:", length(unique(D$ID_SESION)), "\n")
cat("par (ID_SESION,ID_PARLAMENTARIO) distintos:",
    nrow(unique(D[, c("ID_SESION","ID_PARLAMENTARIO")])), "de", nrow(D), "filas\n")
cat("TOTAL_SENADORES declarado:", j$data$TOTAL_SENADORES, "| filas de DATA:", nrow(D), "\n")
cat("\ndominio de ASISTENCIA:\n"); print(table(D$ASISTENCIA, useNA = "ifany"))
cat("dominio de JUSTIFICACION:\n"); print(table(D$JUSTIFICACION, useNA = "ifany"))
cat("clase de JUSTIFICACION:", class(D$JUSTIFICACION), "\n")

cat("\n=== E2. limit=200 cambia algo? ===\n")
cat("id_sesion=10241 identico byte a byte a id_sesion=10241&limit=200:",
    identical(byt("d2_att_sesion_10241.json"), byt("d2_att_sesion_10241_limit200.json")), "\n")

cat("\n=== E3. VARIANTE ?id_legislatura=507 (agregado) ===\n")
k <- leer("d2_att_leg_507.json")
cat("claves de data:", paste(names(k$data), collapse = ", "), "\n")
for (n in setdiff(names(k$data), "DATA"))
  cat(sprintf("  %-22s %s\n", n, paste(as.character(k$data[[n]]), collapse = " | ")))
A <- k$data$DATA
cat("filas:", nrow(A), "| columnas:", paste(names(A), collapse = ", "), "\n")
print(head(A, 4))
cat("ID_PARLAMENTARIO distintos:", length(unique(A$ID_PARLAMENTARIO)), "de", nrow(A), "filas\n")
cat("hay columna de sesion en el agregado?",
    any(grepl("SESION", names(A))) , "->", paste(grep("SESION", names(A), value = TRUE), collapse=", "), "\n")
cat("identidad ASISTIO_A + JUSTIFICADO + SIN_JUSTIFICAR (valores distintos):",
    paste(sort(unique(A$ASISTIO_A + A$JUSTIFICADO + A$SIN_JUSTIFICAR)), collapse = ", "), "\n")

cat("\n=== E4. id_parlamentario es un parametro real? ===\n")
cat("bytes de ?id_parlamentario=911:", file.info(file.path(DIR,"d2_att_por_parlamentario_911.json"))$size, "\n")
cat("contenido crudo:", readChar(file.path(DIR,"d2_att_por_parlamentario_911.json"),
    file.info(file.path(DIR,"d2_att_por_parlamentario_911.json"))$size, useBytes=TRUE), "\n")
cat("sin parametros:", readChar(file.path(DIR,"d2_att_sin_parametros.json"),
    file.info(file.path(DIR,"d2_att_sin_parametros.json"))$size, useBytes=TRUE), "\n")
cat("?id_legislatura=507 identico a ?id_legislatura=507&id_parlamentario=911 (=> se ignora):",
    identical(byt("d2_att_leg_507.json"), byt("d2_att_leg_507_parl_911.json")), "\n")

cat("\n=== E5. sesion FUTURA (10250, 12/08/2026): que devuelve? ===\n")
f <- leer("d2_att_sesion_futura_10250.json")
cat("claves de data:", paste(names(f$data), collapse = ", "), "\n")
for (n in setdiff(names(f$data), "DATA"))
  cat(sprintf("  %-22s %s\n", n, paste(as.character(f$data[[n]]), collapse = " | ")))
DF <- f$data$DATA
cat("filas:", nrow(DF), "\n"); print(table(DF$ASISTENCIA, useNA = "ifany"))

# =============================================================================
# d2_red_04_profundidad.R
#  (1) autenticidad del cache previo: re-descarga 4 sesiones y compara byte a byte
#  (2) profundidad historica: legislaturas anteriores, con ids REALES de sesion
#  (3) dossier del parlamentario: que trae el bloque ASISTENCIA_SALA
# =============================================================================
ROOT <- here::here()
source(file.path(ROOT, "10_utils", "10_utils.R"))
library(httr); library(jsonlite)
DIR <- file.path(ROOT, "20_insumos", "exploracion", "20260807")
MAN <- file.path(DIR, "_manifiesto_d2_asistencia_senado.csv")
UA  <- "Mozilla/5.0 (transparencia_legislativa_chile; R; auditoria datos publicos)"
BASE <- "https://web-back.senado.cl/api/"
reg <- function(url, archivo, status, ct, bytes, error = NA) {
  f <- data.frame(url = url, archivo = archivo, status = as.character(status),
                  content_type = ct, bytes = bytes, error = error,
                  ts = format(Sys.time()), stringsAsFactors = FALSE)
  if (file.exists(MAN)) { p <- utils::read.csv(MAN, colClasses="character", stringsAsFactors=FALSE)
    utils::write.csv(rbind(p, f), MAN, row.names = FALSE) } else utils::write.csv(f, MAN, row.names = FALSE)
}
FALLOS <- 0L
get_json <- function(url, archivo) {
  ruta <- file.path(DIR, archivo)
  if (file.exists(ruta)) return(list(cache = TRUE, ruta = ruta, status = "cache"))
  if (FALLOS >= 3L) { cat("!! 3 fallos: rama detenida.\n"); return(NULL) }
  Sys.sleep(0.5)
  r <- tryCatch(GET(url, timeout(45), user_agent(UA), add_headers(Accept="application/json")),
                error = function(e) e)
  if (inherits(r, "error")) { FALLOS <<- FALLOS + 1L; reg(url, NA, NA, NA, NA, conditionMessage(r))
    cat("ERROR de red:", url, "\n"); return(NULL) }
  st <- status_code(r); raw <- content(r, as = "raw"); writeBin(raw, ruta)
  reg(url, archivo, st, headers(r)[["content-type"]] %||% "?", length(raw))
  if (!(st %in% c(200L,404L))) FALLOS <<- FALLOS + 1L
  list(cache = FALSE, ruta = ruta, status = st, bytes = length(raw))
}
leer <- function(a) jsonlite::fromJSON(file.path(DIR, a), simplifyVector = TRUE)
byt <- function(p) readBin(p, "raw", file.info(p)$size)

SES <- readRDS(file.path(DIR, "d2_sesiones_leg_vigente.rds"))
SES$FECHA_D <- as.Date(SES$FECHA, format = "%d/%m/%Y")
HOY <- as.Date("2026-08-07")

cat("=== F. AUTENTICIDAD del cache previo (senado_attendance_sesion_*.json) ===\n")
# 4 sesiones celebradas, elegidas de forma determinista: la 1a, la del cuartil 1,
# la mediana y la ultima del catalogo ya celebrado, ordenado por fecha ascendente
cel <- SES[SES$FECHA_D <= HOY, ]; cel <- cel[order(cel$FECHA_D, cel$ID_SESION), ]
idx <- unique(round(c(1, nrow(cel)*0.25, nrow(cel)*0.5, nrow(cel))))
ids_chk <- cel$ID_SESION[idx]
cat("sesiones re-descargadas para el contraste:", paste(ids_chk, collapse=", "), "\n")
comp <- list()
for (id in ids_chk) {
  a_mio  <- sprintf("d2_att_sesion_%s.json", id)
  a_otro <- sprintf("senado_attendance_sesion_%s.json", id)
  get_json(sprintf("%ssessions/attendance?id_sesion=%s", BASE, id), a_mio)
  p1 <- file.path(DIR, a_mio); p2 <- file.path(DIR, a_otro)
  ok <- file.exists(p2) && identical(byt(p1), byt(p2))
  comp[[length(comp)+1]] <- data.frame(id_sesion = id, existe_previo = file.exists(p2),
                                       identico = ok, stringsAsFactors = FALSE)
  cat(sprintf("  sesion %-6s cache previo existe=%-5s identico byte a byte=%s\n",
              id, file.exists(p2), ok))
}
print(do.call(rbind, comp))

cat("\n=== G. PROFUNDIDAD HISTORICA ===\n")
L <- leer("d2_legislatures_limit100.json")$data
L$INI <- as.Date(L$INICIO, format = "%d/%m/%Y")
L <- L[order(L$INI, decreasing = TRUE), ]
cat("legislaturas del catalogo:", nrow(L), "| mas antigua:", format(min(L$INI, na.rm=TRUE)), "\n")
# 3 legislaturas reales: la anterior a la vigente, una intermedia, la mas antigua
objetivo <- c(L$ID_LEGISLATURA[2], L$ID_LEGISLATURA[round(nrow(L)/2)], L$ID_LEGISLATURA[nrow(L)])
for (idl in objetivo) {
  fila <- L[L$ID_LEGISLATURA == idl, ]
  cat(sprintf("\n-- legislatura ID=%s NUMERO=%s (%s a %s)\n", idl, fila$NUMERO, fila$INICIO, fila$TERMINO))
  get_json(sprintf("%ssessions?id_legislatura=%s&limit=500", BASE, idl),
           sprintf("d2_sessions_leg_%s.json", idl))
  js <- leer(sprintf("d2_sessions_leg_%s.json", idl))
  n_tot <- js$data$total; ss <- js$data$data
  cat("   sesiones: total declarado =", n_tot, "| filas =", if (is.data.frame(ss)) nrow(ss) else 0, "\n")
  if (!is.data.frame(ss) || nrow(ss) == 0) next
  ids <- ss$ID_SESION[1]  # id REAL devuelto por la propia API
  get_json(sprintf("%ssessions/attendance?id_sesion=%s", BASE, ids),
           sprintf("d2_att_hist_sesion_%s.json", ids))
  ja <- leer(sprintf("d2_att_hist_sesion_%s.json", ids))
  D <- ja$data$DATA
  cat("   asistencia nominal de la sesion", ids, "(", ss$FECHA[1], "):",
      if (is.data.frame(D)) sprintf("%d filas, TOTAL_SENADORES=%s", nrow(D), ja$data$TOTAL_SENADORES)
      else "DATA no es data.frame (vacio)", "\n")
  if (is.data.frame(D)) print(table(D$ASISTENCIA, useNA="ifany"))
  get_json(sprintf("%ssessions/attendance?id_legislatura=%s", BASE, idl),
           sprintf("d2_att_hist_leg_%s.json", idl))
  jl <- leer(sprintf("d2_att_hist_leg_%s.json", idl))
  AL <- jl$data$DATA
  cat("   agregado por legislatura:", if (is.data.frame(AL)) sprintf("%d filas, TOTAL_SESIONES=%s", nrow(AL), jl$data$TOTAL_SESIONES) else "vacio", "\n")
}

cat("\n=== H. DOSSIER del parlamentario: bloque ASISTENCIA_SALA ===\n")
SEN <- readRDS(file.path(DIR, "d2_padron_senadores_vigentes.rds"))
idp <- SEN$ID_PARLAMENTARIO[1]
get_json(sprintf("%sparlamentarios?id_parlamentario=%s", BASE, idp),
         sprintf("d2_dossier_parlamentario_%s.json", idp))
dj <- jsonlite::fromJSON(file.path(DIR, sprintf("d2_dossier_parlamentario_%s.json", idp)),
                         simplifyVector = TRUE)
cat("bloques de primer nivel del dossier:", paste(names(dj), collapse = ", "), "\n")
if (!is.null(dj$ASISTENCIA_SALA)) {
  AS <- dj$ASISTENCIA_SALA
  cat("class(ASISTENCIA_SALA):", class(AS)[1], "| filas:", if (is.data.frame(AS)) nrow(AS) else length(AS), "\n")
  cat("columnas:", paste(names(AS), collapse = ", "), "\n")
  print(utils::head(AS, 4))
}

# =============================================================================
# d2_red_05_censo.R — censo nominal propio sobre TODAS las sesiones de la
# legislatura vigente 507 y sobre el tramo enero-marzo 2026 de la 505 (el que
# el contrato de la Camara incluye en su "alcance del anno 2026").
# Reusa las respuestas ya cacheadas (verificadas byte a byte en el paso 04) y
# solo descarga lo que falta. Recuento con codigo propio.
# =============================================================================
ROOT <- here::here()
source(file.path(ROOT, "10_utils", "10_utils.R"))
library(httr); library(jsonlite)
DIR <- file.path(ROOT, "20_insumos", "exploracion", "20260807")
MAN <- file.path(DIR, "_manifiesto_d2_asistencia_senado.csv")
UA  <- "Mozilla/5.0 (transparencia_legislativa_chile; R; auditoria datos publicos)"
BASE <- "https://web-back.senado.cl/api/"
reg <- function(url, archivo, status, ct, bytes, error = NA) {
  f <- data.frame(url=url, archivo=archivo, status=as.character(status), content_type=ct,
                  bytes=bytes, error=error, ts=format(Sys.time()), stringsAsFactors=FALSE)
  if (file.exists(MAN)) { p <- utils::read.csv(MAN, colClasses="character", stringsAsFactors=FALSE)
    utils::write.csv(rbind(p,f), MAN, row.names=FALSE) } else utils::write.csv(f, MAN, row.names=FALSE)
}
FALLOS <- 0L
get_json <- function(url, archivo, alt = NULL) {
  ruta <- file.path(DIR, archivo)
  if (file.exists(ruta)) return(ruta)
  if (!is.null(alt) && file.exists(file.path(DIR, alt))) return(file.path(DIR, alt))
  if (FALLOS >= 3L) { cat("!! 3 fallos: rama detenida.\n"); return(NULL) }
  Sys.sleep(0.5)
  r <- tryCatch(GET(url, timeout(45), user_agent(UA), add_headers(Accept="application/json")),
                error=function(e) e)
  if (inherits(r,"error")) { FALLOS <<- FALLOS+1L; reg(url,NA,NA,NA,NA,conditionMessage(r)); return(NULL) }
  st <- status_code(r); raw <- content(r,as="raw"); writeBin(raw, ruta)
  reg(url, archivo, st, headers(r)[["content-type"]] %||% "?", length(raw))
  if (!(st %in% c(200L,404L))) FALLOS <<- FALLOS+1L
  ruta
}
leerp <- function(p) jsonlite::fromJSON(p, simplifyVector = TRUE)

HOY <- as.Date("2026-08-07")
SES <- readRDS(file.path(DIR, "d2_sesiones_leg_vigente.rds"))
SES$FECHA_D <- as.Date(SES$FECHA, format="%d/%m/%Y")

censar <- function(cat_ses, etiqueta) {
  filas <- list(); res <- list()
  for (i in seq_len(nrow(cat_ses))) {
    id <- cat_ses$ID_SESION[i]
    p <- get_json(sprintf("%ssessions/attendance?id_sesion=%s", BASE, id),
                  sprintf("d2_att_sesion_%s.json", id),
                  alt = sprintf("senado_attendance_sesion_%s.json", id))
    if (is.null(p)) next
    j <- leerp(p); D <- j$data$DATA
    if (!is.data.frame(D) || nrow(D) == 0) {
      res[[length(res)+1]] <- data.frame(id_sesion=id, fecha=cat_ses$FECHA[i],
        tipo=cat_ses$TIPO_SESION[i], n_filas=0L, total_senadores=NA_integer_,
        asiste=0L, ausente=0L, otro=0L, con_justificacion=0L,
        hora_inicio=NA_character_, hora_termino=NA_character_, stringsAsFactors=FALSE); next
    }
    D$ID_SESION_CAT <- id
    jus <- if ("JUSTIFICACION" %in% names(D))
      as.character(D$JUSTIFICACION) else rep(NA_character_, nrow(D))
    filas[[as.character(id)]] <- data.frame(
      id_sesion = id, id_parlamentario = as.character(D$ID_PARLAMENTARIO),
      asistencia = as.character(D$ASISTENCIA), justificacion = jus,
      stringsAsFactors = FALSE)
    t <- table(D$ASISTENCIA)
    res[[length(res)+1]] <- data.frame(id_sesion=id, fecha=cat_ses$FECHA[i],
      tipo=cat_ses$TIPO_SESION[i], n_filas=nrow(D),
      total_senadores=as.integer(j$data$TOTAL_SENADORES),
      asiste=as.integer(t["Asiste"] %||% 0L), ausente=as.integer(t["Ausente"] %||% 0L),
      otro=nrow(D)-sum(as.integer(t["Asiste"] %||% 0L), as.integer(t["Ausente"] %||% 0L), na.rm=TRUE),
      con_justificacion=sum(!is.na(jus) & trimws(jus) != ""),
      hora_inicio=as.character(j$data$FECHA_HORA_INICIO %||% NA),
      hora_termino=as.character(j$data$FECHA_HORA_TERMINO %||% NA),
      stringsAsFactors=FALSE)
  }
  R <- do.call(rbind, res); R$asiste[is.na(R$asiste)] <- 0L; R$ausente[is.na(R$ausente)] <- 0L
  P <- do.call(rbind, filas)
  cat(sprintf("\n[%s] sesiones del catalogo: %d | con respuesta: %d | panel: %d filas\n",
              etiqueta, nrow(cat_ses), nrow(R), if (is.null(P)) 0 else nrow(P)))
  list(R = R, P = P)
}

cat("=== I. CENSO legislatura 507 (todas las sesiones del catalogo) ===\n")
c507 <- censar(SES, "leg 507")
R <- c507$R; P <- c507$P
cat("filas del panel:", nrow(P), "| sesiones distintas:", length(unique(P$id_sesion)),
    "| senadores distintos:", length(unique(P$id_parlamentario)), "\n")
cat("par (sesion,senador) distintos:", nrow(unique(P[,c("id_sesion","id_parlamentario")])),
    "de", nrow(P), "filas -> llave compuesta unica:",
    nrow(unique(P[,c("id_sesion","id_parlamentario")])) == nrow(P), "\n")
cat("panel completo? sesiones x senadores =", length(unique(P$id_sesion)), "x",
    length(unique(P$id_parlamentario)), "=",
    length(unique(P$id_sesion))*length(unique(P$id_parlamentario)), "\n")
cat("\ndominio de ASISTENCIA en el panel completo:\n"); print(table(P$asistencia, useNA="ifany"))
cat("\ndominio de JUSTIFICACION en el panel completo:\n"); print(table(P$justificacion, useNA="ifany"))
cat("filas con justificacion no vacia:", sum(!is.na(P$justificacion) & trimws(P$justificacion)!=""),
    "de", nrow(P), "\n")
cat("\nsesiones con CERO asistentes (firma de 'sin dato'):", sum(R$asiste==0), "de", nrow(R), "\n")
print(R[R$asiste==0, c("id_sesion","fecha","tipo","n_filas","asiste","ausente")])
cat("\nn_filas por sesion: min", min(R$n_filas), "max", max(R$n_filas), "\n")
cat("TOTAL_SENADORES por sesion, valores distintos:", paste(sort(unique(R$total_senadores)), collapse=", "), "\n")
cat("hora_inicio no nula en", sum(!is.na(R$hora_inicio) & R$hora_inicio!="NA"), "de", nrow(R), "sesiones\n")
utils::write.csv(R, file.path(DIR, "_d2_censo_sesiones_507.csv"), row.names=FALSE)
saveRDS(P, file.path(DIR, "d2_panel_nominal_507.rds"))

cat("\n=== J. conciliacion contra el agregado oficial de la legislatura 507 ===\n")
A <- leerp(file.path(DIR, "d2_att_leg_507.json"))$data
AD <- A$DATA
pan <- tapply(P$asistencia == "Asiste", P$id_parlamentario, sum)
m <- as.integer(pan[as.character(AD$ID_PARLAMENTARIO)])
cat("TOTAL_SESIONES del agregado:", A$TOTAL_SESIONES, "| sesiones del catalogo:", nrow(R),
    "| sesiones con >=1 asistente:", sum(R$asiste>0), "\n")
cat("ASISTIO_A oficial == recuento del panel:", sum(m == AD$ASISTIO_A, na.rm=TRUE),
    "de", nrow(AD), "senadores\n")
d <- data.frame(id=AD$ID_PARLAMENTARIO, oficial=AD$ASISTIO_A, panel=m,
                dif=AD$ASISTIO_A-m, stringsAsFactors=FALSE)
cat("diferencias distintas (oficial - panel):", paste(sort(unique(d$dif)), collapse=", "), "\n")
cat("JUSTIFICADO del agregado: valores distintos:", paste(sort(unique(AD$JUSTIFICADO)), collapse=", "),
    "| suma:", sum(AD$JUSTIFICADO), "\n")
cat("SIN_JUSTIFICAR: suma:", sum(AD$SIN_JUSTIFICAR), "| rango:", min(AD$SIN_JUSTIFICAR), "-", max(AD$SIN_JUSTIFICAR), "\n")

# =============================================================================
# d2_red_06_tramo505.R — (1) aritmetica de conciliacion, verificada en codigo;
# (2) tramo enero-marzo 2026 de la legislatura 505, que es el que el contrato de
# la Camara incluye dentro de su "alcance del anno 2026"; (3) PERIODOS del padron
# como insumo del ambito 'en_ejercicio'.
# =============================================================================
ROOT <- here::here()
source(file.path(ROOT, "10_utils", "10_utils.R"))
library(httr); library(jsonlite)
DIR <- file.path(ROOT, "20_insumos", "exploracion", "20260807")
MAN <- file.path(DIR, "_manifiesto_d2_asistencia_senado.csv")
UA <- "Mozilla/5.0 (transparencia_legislativa_chile; R; auditoria datos publicos)"
BASE <- "https://web-back.senado.cl/api/"
reg <- function(url, archivo, status, ct, bytes, error = NA) {
  f <- data.frame(url=url, archivo=archivo, status=as.character(status), content_type=ct,
                  bytes=bytes, error=error, ts=format(Sys.time()), stringsAsFactors=FALSE)
  if (file.exists(MAN)) { p <- utils::read.csv(MAN, colClasses="character", stringsAsFactors=FALSE)
    utils::write.csv(rbind(p,f), MAN, row.names=FALSE) } else utils::write.csv(f, MAN, row.names=FALSE)
}
FALLOS <- 0L
get_json <- function(url, archivo, alt=NULL) {
  ruta <- file.path(DIR, archivo); if (file.exists(ruta)) return(ruta)
  if (!is.null(alt) && file.exists(file.path(DIR, alt))) return(file.path(DIR, alt))
  if (FALLOS >= 3L) { cat("!! 3 fallos: rama detenida.\n"); return(NULL) }
  Sys.sleep(0.5)
  r <- tryCatch(GET(url, timeout(45), user_agent(UA), add_headers(Accept="application/json")),
                error=function(e) e)
  if (inherits(r,"error")) { FALLOS <<- FALLOS+1L; reg(url,NA,NA,NA,NA,conditionMessage(r)); return(NULL) }
  st <- status_code(r); raw <- content(r,as="raw"); writeBin(raw, ruta)
  reg(url, archivo, st, headers(r)[["content-type"]] %||% "?", length(raw))
  if (!(st %in% c(200L,404L))) FALLOS <<- FALLOS+1L
  ruta
}
leerp <- function(p) jsonlite::fromJSON(p, simplifyVector=TRUE)

cat("=== K. ARITMETICA de conciliacion 507 (verificada en codigo) ===\n")
P <- readRDS(file.path(DIR, "d2_panel_nominal_507.rds"))
R <- utils::read.csv(file.path(DIR, "_d2_censo_sesiones_507.csv"), stringsAsFactors=FALSE)
A <- leerp(file.path(DIR, "d2_att_leg_507.json"))$data
ses_sin_dato <- R$id_sesion[R$asiste == 0]
cat("sesiones del catalogo:", nrow(R), "| con firma 'sin dato' (0 asistentes):", length(ses_sin_dato),
    "| diferencia:", nrow(R) - length(ses_sin_dato), "| TOTAL_SESIONES oficial:", A$TOTAL_SESIONES,
    "| coincide:", (nrow(R) - length(ses_sin_dato)) == A$TOTAL_SESIONES, "\n")
Pv <- P[!(P$id_sesion %in% ses_sin_dato), ]
cat("panel EXCLUYENDO las sesiones sin dato:", nrow(Pv), "filas =",
    length(unique(Pv$id_sesion)), "sesiones x", length(unique(Pv$id_parlamentario)), "senadores\n")
n_aus <- sum(Pv$asistencia == "Ausente")
n_jus <- sum(!is.na(Pv$justificacion) & trimws(Pv$justificacion) != "")
cat("ausentes en esas sesiones:", n_aus, "| con justificacion:", n_jus,
    "| sin justificar (resta):", n_aus - n_jus, "\n")
cat("oficial: sum(JUSTIFICADO) =", sum(A$DATA$JUSTIFICADO), "| sum(SIN_JUSTIFICAR) =",
    sum(A$DATA$SIN_JUSTIFICAR), "\n")
cat("=> la identidad cierra:", (n_aus - n_jus) == sum(A$DATA$SIN_JUSTIFICAR) &&
      n_jus == sum(A$DATA$JUSTIFICADO), "\n")
cat("toda fila con justificacion es 'Ausente'?",
    all(P$asistencia[!is.na(P$justificacion) & trimws(P$justificacion)!=""] == "Ausente"), "\n")

cat("\n=== L. tramo 01-01-2026 a 10-03-2026 de la legislatura 505 ===\n")
get_json(sprintf("%ssessions?id_legislatura=505&limit=500", BASE), "d2_sessions_leg_505.json")
S5 <- leerp(file.path(DIR, "d2_sessions_leg_505.json"))$data$data
S5$FECHA_D <- as.Date(S5$FECHA, format="%d/%m/%Y")
tr <- S5[S5$FECHA_D >= as.Date("2026-01-01") & S5$FECHA_D <= as.Date("2026-03-10"), ]
tr <- tr[order(tr$FECHA_D), ]
cat("sesiones de la 505 dentro del anno 2026:", nrow(tr), "de", nrow(S5), "de esa legislatura\n")
print(table(tr$TIPO_SESION))
filas <- list(); res <- list()
for (i in seq_len(nrow(tr))) {
  id <- tr$ID_SESION[i]
  p <- get_json(sprintf("%ssessions/attendance?id_sesion=%s", BASE, id),
                sprintf("d2_att_sesion_%s.json", id),
                alt = sprintf("senado_attendance_sesion_%s.json", id))
  if (is.null(p)) next
  j <- leerp(p); D <- j$data$DATA
  if (!is.data.frame(D) || nrow(D)==0) next
  jus <- if ("JUSTIFICACION" %in% names(D)) as.character(D$JUSTIFICACION) else rep(NA_character_, nrow(D))
  filas[[as.character(id)]] <- data.frame(id_sesion=id, id_parlamentario=as.character(D$ID_PARLAMENTARIO),
    asistencia=as.character(D$ASISTENCIA), justificacion=jus, stringsAsFactors=FALSE)
  t <- table(D$ASISTENCIA)
  res[[length(res)+1]] <- data.frame(id_sesion=id, fecha=tr$FECHA[i], tipo=tr$TIPO_SESION[i],
    n=nrow(D), total=as.integer(j$data$TOTAL_SENADORES),
    asiste=as.integer(t["Asiste"] %||% 0L), stringsAsFactors=FALSE)
}
R5 <- do.call(rbind, res); P5 <- do.call(rbind, filas)
cat("sesiones con respuesta:", nrow(R5), "| filas del panel:", nrow(P5),
    "| senadores distintos:", length(unique(P5$id_parlamentario)),
    "| filas por sesion (distintas):", paste(sort(unique(R5$n)), collapse=", "), "\n")
cat("sesiones con 0 asistentes:", sum(R5$asiste==0), "de", nrow(R5), "\n")
cat("dominio de ASISTENCIA:\n"); print(table(P5$asistencia, useNA="ifany"))
cat("dominio de JUSTIFICACION:\n"); print(table(P5$justificacion, useNA="ifany"))
SENV <- readRDS(file.path(DIR, "d2_padron_senadores_vigentes.rds"))
cat("senadores del tramo 505 que estan en el padron vigente de 50:",
    length(intersect(unique(P5$id_parlamentario), as.character(SENV$ID_PARLAMENTARIO))),
    "de", length(unique(P5$id_parlamentario)), "\n")
utils::write.csv(R5, file.path(DIR, "_d2_censo_sesiones_505_anno2026.csv"), row.names=FALSE)

cat("\n=== M. PERIODOS del padron (insumo del ambito 'en_ejercicio') ===\n")
cat("columnas del padron:", paste(names(SENV), collapse=", "), "\n")
per <- SENV$PERIODOS
cat("class(PERIODOS):", class(per)[1], "| longitud:", length(per), "\n")
p1 <- per[[1]]
cat("columnas de PERIODOS[[1]]:", paste(names(p1), collapse=", "), "\n"); print(p1)
np <- vapply(per, function(x) if (is.data.frame(x)) nrow(x) else 0L, integer(1))
cat("periodos por senador: min", min(np), "max", max(np), "| senadores con >=1:", sum(np>0), "de", length(np), "\n")
vig <- do.call(rbind, lapply(seq_along(per), function(i) {
  x <- per[[i]]; if (!is.data.frame(x) || !nrow(x)) return(NULL)
  x$ID_PARLAMENTARIO <- SENV$ID_PARLAMENTARIO[i]; x }))
cat("filas periodo-senador:", nrow(vig), "| columnas:", paste(names(vig), collapse=", "), "\n")
cat("dominio de CAMARA en PERIODOS:\n"); print(table(vig$CAMARA, useNA="ifany"))
cat("dominio de VIGENTE:\n"); print(table(vig$VIGENTE, useNA="ifany"))
v <- vig[vig$CAMARA=="S" & vig$VIGENTE %in% c(TRUE,"1","S","true"), ]
cat("periodos de Senado marcados vigentes:", nrow(v), "\n")
cat("DESDE distintos en esos periodos:", paste(sort(unique(as.character(v$DESDE))), collapse=", "), "\n")
cat("senadores distintos con periodo S vigente:", length(unique(v$ID_PARLAMENTARIO)), "de 50\n")

ROOT <- here::here()
library(jsonlite)
DIR <- file.path(ROOT, "20_insumos", "exploracion", "20260807")
P <- readRDS(file.path(DIR, "d2_panel_nominal_507.rds"))
cj <- P[!is.na(P$justificacion) & trimws(P$justificacion) != "", ]
cat("filas con JUSTIFICACION no vacia:", nrow(cj), "de", nrow(P), "\n")
cat("cruce ASISTENCIA x JUSTIFICACION en esas filas:\n")
print(table(cj$asistencia, cj$justificacion))
cat("\nsesiones distintas con alguna justificacion:", length(unique(cj$id_sesion)),
    "de", length(unique(P$id_sesion)), "\n")
cat("senadores distintos con alguna justificacion:", length(unique(cj$id_parlamentario)),
    "de", length(unique(P$id_parlamentario)), "\n")
cat("\ndetalle de las filas justificadas con ASISTENCIA=='Asiste':\n")
print(cj[cj$asistencia == "Asiste", ])
# ausentes sin justificacion
aus <- P[P$asistencia == "Ausente", ]
cat("\nausentes totales:", nrow(aus), "| de ellos con justificacion:",
    sum(!is.na(aus$justificacion) & trimws(aus$justificacion)!=""),
    "| sin justificacion:", sum(is.na(aus$justificacion) | trimws(aus$justificacion)==""), "\n")
# tipos de sesion del catalogo 507 vs los del contrato de la Camara
R <- utils::read.csv(file.path(DIR, "_d2_censo_sesiones_507.csv"), stringsAsFactors=FALSE)
cat("\nTIPO_SESION del catalogo 507:\n"); print(table(R$tipo))
cat("\nformato de FECHA_HORA_INICIO (3 ejemplos):", paste(head(R$hora_inicio,3), collapse=" | "), "\n")
cat("formato de fecha del catalogo de sesiones (3 ejemplos):", paste(head(R$fecha,3), collapse=" | "), "\n")

ROOT <- here::here()
library(jsonlite)
DIR <- file.path(ROOT, "20_insumos", "exploracion", "20260807")
P <- readRDS(file.path(DIR, "d2_panel_nominal_507.rds"))
R <- utils::read.csv(file.path(DIR, "_d2_censo_sesiones_507.csv"), stringsAsFactors=FALSE)
A <- fromJSON(file.path(DIR, "d2_att_leg_507.json"), simplifyVector=TRUE)$data$DATA
sin <- R$id_sesion[R$asiste==0]; Pv <- P[!(P$id_sesion %in% sin), ]
agg <- data.frame(
  id = names(tapply(Pv$asistencia, Pv$id_parlamentario, length)),
  n_filas = as.integer(tapply(Pv$asistencia, Pv$id_parlamentario, length)),
  asiste  = as.integer(tapply(Pv$asistencia=="Asiste", Pv$id_parlamentario, sum)),
  ausente = as.integer(tapply(Pv$asistencia=="Ausente", Pv$id_parlamentario, sum)),
  just    = as.integer(tapply(!is.na(Pv$justificacion) & trimws(Pv$justificacion)!="",
                              Pv$id_parlamentario, sum)),
  just_aus= as.integer(tapply((!is.na(Pv$justificacion) & trimws(Pv$justificacion)!="") &
                              Pv$asistencia=="Ausente", Pv$id_parlamentario, sum)),
  stringsAsFactors = FALSE)
A$id <- as.character(A$ID_PARLAMENTARIO)
m <- merge(agg, A[, c("id","ASISTIO_A","JUSTIFICADO","SIN_JUSTIFICAR")], by="id")
cat("senadores conciliados:", nrow(m), "\n")
cat("ASISTIO_A == asiste del panel:", sum(m$ASISTIO_A==m$asiste), "de", nrow(m), "\n")
cat("JUSTIFICADO == justificadas totales del panel:", sum(m$JUSTIFICADO==m$just), "de", nrow(m), "\n")
cat("JUSTIFICADO == justificadas SOLO entre ausentes:", sum(m$JUSTIFICADO==m$just_aus), "de", nrow(m), "\n")
cat("SIN_JUSTIFICAR == ausente - just_aus:", sum(m$SIN_JUSTIFICAR==(m$ausente-m$just_aus)), "de", nrow(m), "\n")
cat("SIN_JUSTIFICAR == ausente - just:", sum(m$SIN_JUSTIFICAR==(m$ausente-m$just)), "de", nrow(m), "\n")
cat("identidad ASISTIO_A+JUSTIFICADO+SIN_JUSTIFICAR == n_filas:",
    sum((m$ASISTIO_A+m$JUSTIFICADO+m$SIN_JUSTIFICAR)==m$n_filas), "de", nrow(m), "\n")
cat("\nfilas donde JUSTIFICADO != just_aus (la anomalia):\n")
print(m[m$JUSTIFICADO != m$just_aus, ])

ROOT <- here::here()
library(jsonlite)
DIR <- file.path(ROOT, "20_insumos", "exploracion", "20260807")

cat("=== N. manifiesto de MIS llamadas ===\n")
M <- utils::read.csv(file.path(DIR, "_manifiesto_d2_asistencia_senado.csv"),
                     colClasses="character", stringsAsFactors=FALSE)
cat("llamadas registradas:", nrow(M), "\n")
print(table(M$status, useNA="ifany"))
cat("errores de red:", sum(!is.na(M$error) & M$error != "" & M$error != "NA"), "de", nrow(M), "\n")
cat("hosts:\n"); print(table(sub("^https?://([^/]+)/.*$", "\\1", M$url)))
cat("rutas distintas (sin querystring):",
    length(unique(sub("\\?.*$", "", M$url))), "\n")
u <- unique(data.frame(ruta=sub("\\?.*$","",M$url), st=M$status, stringsAsFactors=FALSE))
cat("rutas con al menos un 200:", length(unique(u$ruta[u$st=="200"])),
    "| rutas solo 404:", length(setdiff(unique(u$ruta[u$st=="404"]), unique(u$ruta[u$st=="200"]))), "\n")

cat("\n=== O. cruce de anclas temporales Camara vs Senado ===\n")
per <- fromJSON(file.path(ROOT,"40_salidas","json","perfiles","1009.json"), simplifyVector=FALSE)
al <- per$asistencia$alcance_temporal
cat("Camara alcance_temporal: periodo_id =", al$periodo_id, "| periodo_nombre =", al$periodo_nombre,
    "| periodo_inicio =", al$periodo_inicio, "| corte_fecha =", al$corte_fecha, "\n")
L <- fromJSON(file.path(DIR,"d2_legislatures_limit100.json"), simplifyVector=TRUE)$data
l507 <- L[L$ID_LEGISLATURA==507,]
cat("Senado legislatura 507: INICIO =", l507$INICIO, "| TERMINO =", l507$TERMINO, "\n")
cat("periodo_inicio de la Camara == INICIO de la legislatura 507:",
    as.Date(al$periodo_inicio) == as.Date(l507$INICIO, format="%d/%m/%Y"), "\n")
SEN <- readRDS(file.path(DIR,"d2_padron_senadores_vigentes.rds"))
p1 <- SEN$PERIODOS[[1]]; pv <- p1[p1$CAMARA=="S" & p1$VIGENTE %in% c(1,"1",TRUE),]
cat("Senado PERIODOS vigente: ID =", pv$ID, "DESDE =", pv$DESDE, "HASTA =", pv$HASTA, "\n")
cat("periodo_id de la Camara == ID del periodo vigente del Senado:",
    as.character(al$periodo_id) == as.character(pv$ID), "\n")
cat("periodo_nombre de la Camara == paste(DESDE,HASTA):",
    al$periodo_nombre == paste0(pv$DESDE,"-",pv$HASTA), "\n")

cat("\n=== P. cifras finales del contrato de la Camara (recuento propio) ===\n")
arch <- list.files(file.path(ROOT,"40_salidas","json","perfiles"), pattern="\\.json$", full.names=TRUE)
tot <- 0L; sr <- 0L; na_ <- 0L; nj <- 0L; ids <- character(0); ses <- character(0)
for (f in arch) { j <- fromJSON(f, simplifyVector=FALSE); s <- j$asistencia$sesiones
  ids <- c(ids, j$perfil$id)
  for (x in s) { tot <- tot+1L; ses <- c(ses, x$sesion_id)
    if (x$asistencia=="sin_registro") sr <- sr+1L
    if (x$asistencia=="no_asiste") na_ <- na_+1L
    if (!is.null(x$justificacion)) nj <- nj+1L } }
cat("perfiles:", length(arch), "| diputados distintos:", length(unique(ids)),
    "| filas nominales:", tot, "| sesiones distintas:", length(unique(ses)), "\n")
cat("sin_registro:", sr, "| no_asiste:", na_, "| con justificacion:", nj, "\n")
cat("panel rectangular?", length(unique(ids))*length(unique(ses)), "vs", tot, "->",
    length(unique(ids))*length(unique(ses)) == tot, "\n")

cat("\n=== Q. git status acotado (debe ser vacio en pipeline) ===\n")

ROOT <- here::here()
library(jsonlite)
DIR <- file.path(ROOT, "20_insumos", "exploracion", "20260807")
CORTE <- as.Date("2026-08-03")   # CORTE_FECHA del JSON publicado
R507 <- utils::read.csv(file.path(DIR,"_d2_censo_sesiones_507.csv"), stringsAsFactors=FALSE)
R505 <- utils::read.csv(file.path(DIR,"_d2_censo_sesiones_505_anno2026.csv"), stringsAsFactors=FALSE)
R507$F <- as.Date(R507$fecha, format="%d/%m/%Y"); R505$F <- as.Date(R505$fecha, format="%d/%m/%Y")
a507 <- R507[R507$F <= CORTE, ]; a505 <- R505[R505$F <= CORTE, ]
cat("Alcance simetrico 'anno 2026 hasta el corte", format(CORTE), "' del lado del Senado:\n")
cat("  sesiones de la legislatura 505 (01-01-2026 a 10-03-2026):", nrow(a505), "\n")
cat("  sesiones de la legislatura 507 (11-03-2026 al corte):", nrow(a507), "\n")
cat("  TOTAL de sesiones del alcance:", nrow(a505)+nrow(a507), "\n")
cat("  de ellas, con panel nominal poblado (>=1 asistente):",
    sum(a505$asiste>0)+sum(a507$asiste>0), "\n")
cat("  de ellas, con firma 'sin dato' (0 asistentes):",
    sum(a505$asiste==0)+sum(a507$asiste==0), "\n")
print(a507[a507$asiste==0, c("id_sesion","fecha","tipo","n_filas","asiste","ausente")])
cat("  ambito 'periodo_vigente' (desde 11-03-2026, denominador comun):", nrow(a507),
    "sesiones | con dato:", sum(a507$asiste>0), "\n")
cat("  filas nominales del alcance:", (nrow(a505)+nrow(a507))*50, "(50 senadores x sesion)\n")
cat("\nComparacion con la Camara (JSON publicado, corte", format(CORTE), "):\n")
cat("  sesiones del alcance = 69 | periodo_vigente = 51 | filas nominales = 9183 (recontado antes)\n")

# Lectura local: enumerar TODOS los campos del bloque `asistencia` publicado.
ROOT <- here::here()
library(jsonlite)
dirp <- file.path(ROOT, "40_salidas", "json", "perfiles")
arch <- sort(list.files(dirp, pattern = "\\.json$", full.names = TRUE))
cat("perfiles publicados en 40_salidas/json/perfiles/:", length(arch), "\n")
# elegir un perfil REAL: el primero por orden de archivo
p1 <- arch[1]
cat("perfil leido:", basename(p1), "\n")
j <- fromJSON(p1, simplifyVector = FALSE)
cat("bloques de primer nivel:", paste(names(j), collapse = ", "), "\n\n")
a <- j$asistencia
cat("--- claves de `asistencia`:", paste(names(a), collapse = ", "), "\n\n")
cat("--- alcance_temporal (", length(a$alcance_temporal), "campos ):\n")
for (n in names(a$alcance_temporal)) {
  v <- a$alcance_temporal[[n]]
  cat(sprintf("  %-26s %-9s %s\n", n, class(v)[1],
              substr(paste(as.character(v), collapse="|"), 1, 90)))
}
cat("\n--- periodo_vigente (", length(a$periodo_vigente), "campos ):\n")
for (n in names(a$periodo_vigente))
  cat(sprintf("  %-30s %-9s %s\n", n, class(a$periodo_vigente[[n]])[1], a$periodo_vigente[[n]]))
cat("\n--- en_ejercicio (", length(a$en_ejercicio), "campos ):\n")
for (n in names(a$en_ejercicio))
  cat(sprintf("  %-30s %-9s %s\n", n, class(a$en_ejercicio[[n]])[1], a$en_ejercicio[[n]]))
cat("\n--- sesiones[]: n =", length(a$sesiones), "\n")
cat("campos de sesiones[[1]]:", paste(names(a$sesiones[[1]]), collapse=", "), "\n")
for (n in names(a$sesiones[[1]]))
  cat(sprintf("  %-20s %-9s %s\n", n, class(a$sesiones[[1]][[n]])[1],
              substr(paste(as.character(a$sesiones[[1]][[n]]), collapse="|"),1,60)))
# buscar en TODO el perfil una sesion con justificacion no nula, para ver sus campos
idx <- which(vapply(a$sesiones, function(s) !is.null(s$justificacion), logical(1)))
cat("\nsesiones con justificacion no nula en este perfil:", length(idx), "de", length(a$sesiones), "\n")
if (length(idx)) {
  s <- a$sesiones[[idx[1]]]
  cat("campos de justificacion:", paste(names(s$justificacion), collapse=", "), "\n")
  for (n in names(s$justificacion))
    cat(sprintf("  %-20s %-9s %s\n", n, class(s$justificacion[[n]])[1], s$justificacion[[n]]))
}
# universo de campos del bloque asistencia, recorriendo TODOS los perfiles
todos <- character(0)
recorrer <- function(x, pref = "") {
  if (is.list(x) && !is.null(names(x))) {
    for (n in names(x)) { todos <<- c(todos, paste0(pref, n)); recorrer(x[[n]], paste0(pref, n, ".")) }
  } else if (is.list(x) && length(x)) recorrer(x[[1]], paste0(pref, "[].", ""))
}
for (f in arch) { jj <- fromJSON(f, simplifyVector = FALSE); recorrer(jj$asistencia) }
u <- sort(unique(todos))
cat("\n--- UNIVERSO de rutas de campo del bloque asistencia sobre los", length(arch),
    "perfiles:", length(u), "rutas distintas\n")
cat(paste(" ", u, collapse = "\n"), "\n")
# dominio del campo asistencia y de justificacion.codigo/glosa sobre todos los perfiles
est <- character(0); cods <- character(0); glos <- character(0); tipos <- character(0)
nses <- integer(0)
for (f in arch) {
  jj <- fromJSON(f, simplifyVector = FALSE); ss <- jj$asistencia$sesiones
  nses <- c(nses, length(ss))
  for (s in ss) { est <- c(est, s$asistencia); tipos <- c(tipos, s$tipo_sesion)
    if (!is.null(s$justificacion)) { cods <- c(cods, s$justificacion$codigo)
      glos <- c(glos, s$justificacion$glosa) } }
}
cat("\nfilas nominales totales en los perfiles publicados:", length(est), "\n")
cat("sesiones por perfil: min", min(nses), "max", max(nses), "\n")
cat("dominio de sesiones[].asistencia:\n"); print(table(est, useNA="ifany"))
cat("dominio de sesiones[].tipo_sesion:\n"); print(table(tipos, useNA="ifany"))
cat("dominio de justificacion.codigo (n =", length(cods), "):\n"); print(table(cods, useNA="ifany"))
cat("pares codigo->glosa distintos:\n"); print(unique(data.frame(cods, glos))[order(unique(data.frame(cods,glos))$cods),])
# Mapeo campo a campo: se construye como tabla y se cuentan los veredictos.
m <- read.csv(text = 'campo|veredicto
asistencia.alcance_temporal.anio_proceso|derivable
asistencia.alcance_temporal.corte_fecha|derivable
asistencia.alcance_temporal.sesiones_alcance|derivable
asistencia.alcance_temporal.fecha_primera|derivable
asistencia.alcance_temporal.fecha_ultima|derivable
asistencia.alcance_temporal.periodo_id|directo
asistencia.alcance_temporal.periodo_nombre|directo
asistencia.alcance_temporal.periodo_inicio|directo
asistencia.alcance_temporal.sesiones_periodo_vigente|derivable
asistencia.alcance_temporal.nota|derivable
asistencia.periodo_vigente.n_sesiones|derivable
asistencia.periodo_vigente.n_asiste|derivable
asistencia.periodo_vigente.n_no_asiste|derivable
asistencia.periodo_vigente.n_sin_registro|ausente
asistencia.periodo_vigente.n_justificadas|derivable
asistencia.periodo_vigente.n_injustificadas|derivable
asistencia.periodo_vigente.tasa_presencia|derivable
asistencia.periodo_vigente.tasa_presencia_o_justificada|derivable
asistencia.en_ejercicio.n_sesiones|derivable
asistencia.en_ejercicio.n_asiste|derivable
asistencia.en_ejercicio.n_no_asiste|derivable
asistencia.en_ejercicio.n_sin_registro|ausente
asistencia.en_ejercicio.n_justificadas|derivable
asistencia.en_ejercicio.n_injustificadas|derivable
asistencia.en_ejercicio.tasa_presencia|derivable
asistencia.en_ejercicio.tasa_presencia_o_justificada|derivable
asistencia.sesiones[].sesion_id|directo
asistencia.sesiones[].sesion_numero|directo
asistencia.sesiones[].fecha|derivable
asistencia.sesiones[].tipo_sesion|derivable
asistencia.sesiones[].en_periodo_vigente|derivable
asistencia.sesiones[].asistencia|directo
asistencia.sesiones[].justificacion.codigo|ausente
asistencia.sesiones[].justificacion.glosa|directo
asistencia.sesiones[].justificacion.rebaja_asistencia|ausente
asistencia.sesiones[].justificacion.rebaja_quorum|ausente', sep = "|", stringsAsFactors = FALSE)
cat("campos hoja del contrato mapeados:", nrow(m), "\n")
print(table(m$veredicto))
cat("\nausentes:\n"); cat(paste(" ", m$campo[m$veredicto=="ausente"], collapse="\n"), "\n")
cat("\ndirectos:\n"); cat(paste(" ", m$campo[m$veredicto=="directo"], collapse="\n"), "\n")
