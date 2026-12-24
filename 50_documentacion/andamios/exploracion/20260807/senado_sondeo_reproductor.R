# =============================================================================
# senado_sondeo_reproductor.R
# -----------------------------------------------------------------------------
# Proposito: reproducir de punta a punta el sondeo del backend del Senado
#            (web-back.senado.cl/api) hecho el 2026-08-07 para la auditoria de
#            fuentes: descubrimiento de operaciones, padron de senadores del
#            periodo vigente, espacio de identificadores y catalogo de sesiones.
# Naturaleza: diagnostico de SOLO LECTURA. No forma parte del pipeline
#            (00_run_all.R) ni de PASOS. Se corre a mano.
# Salidas:   una respuesta cruda por llamada en 20_insumos/exploracion/20260807/
#            + _manifiesto_llamadas_senado.csv + _censo_asistencia_sesiones_507.csv
# Cortesia:  Sys.sleep(0.3) entre llamadas; toda respuesta se cachea y NO se
#            re-descarga si el archivo ya existe.
# Fuentes:   (1) https://web-back.senado.cl/api/  backend JSON del sitio del Senado
#            (2) https://datos.bcn.cl/sparql      BCN, fuente INDEPENDIENTE
#            (3) https://tramitacion.senado.cl/wspublico/  servicio XML de tramitacion
# =============================================================================

ROOT <- rprojroot::find_root(rprojroot::is_git_root)
source(file.path(ROOT, "10_utils", "10_utils.R"))
instalar_si_falta(c("httr", "jsonlite", "xml2", "fs"))
library(httr); library(jsonlite)

DIR_CACHE <- file.path(ROOT, "20_insumos", "exploracion", "20260807")
fs::dir_create(DIR_CACHE)
RUTA_MANIFIESTO <- file.path(DIR_CACHE, "_manifiesto_llamadas_senado.csv")
UA_NAV <- "Mozilla/5.0 (transparencia_legislativa_chile; R; datos publicos)"
FECHA_CORRIDA <- as.Date("2026-08-07")   # fecha del sondeo original; fija los conteos

# ---- registro de llamadas ---------------------------------------------------
registrar <- function(fila) {
  fila <- as.data.frame(lapply(fila, as.character), stringsAsFactors = FALSE)
  if (file.exists(RUTA_MANIFIESTO)) {
    prev <- utils::read.csv(RUTA_MANIFIESTO, stringsAsFactors = FALSE, colClasses = "character")
    utils::write.csv(rbind(prev, fila), RUTA_MANIFIESTO, row.names = FALSE)
  } else utils::write.csv(fila, RUTA_MANIFIESTO, row.names = FALSE)
}

# ---- GET generico: guarda SIEMPRE el cuerpo crudo, tambien en 404 -----------
# Un 404 es informacion (probado-y-no-existe), no un fallo a esconder.
sondear <- function(url, archivo, accept = "application/json", timeout_s = 45L) {
  ruta <- file.path(DIR_CACHE, archivo)
  if (file.exists(ruta)) {                       # idempotencia: no re-golpea la API
    # El status real de una llamada cacheada vive en el manifiesto, no aqui: un
    # 404 tambien se cachea (es informacion), asi que NO se asume 200.
    txt <- readChar(ruta, file.info(ruta)$size, useBytes = TRUE); Encoding(txt) <- "UTF-8"
    es_json <- !grepl("^\\s*<", substr(txt, 1, 20))
    return(list(ok = es_json, url = url, status = "cache", archivo = ruta,
                body = txt, cache = TRUE))
  }
  Sys.sleep(0.3)
  r <- tryCatch(GET(url, timeout(timeout_s), user_agent(UA_NAV),
                    add_headers(Accept = accept)), error = function(e) e)
  if (inherits(r, "error")) {
    registrar(data.frame(url = url, archivo = NA, status = NA, content_type = NA,
                         bytes = NA, error = conditionMessage(r), ts = format(Sys.time())))
    return(list(ok = FALSE, url = url, status = NA, error = conditionMessage(r)))
  }
  st <- status_code(r); ct <- headers(r)[["content-type"]] %||% "?"
  raw <- content(r, as = "raw"); writeBin(raw, ruta)
  registrar(data.frame(url = url, archivo = archivo, status = st, content_type = ct,
                       bytes = length(raw), error = NA, ts = format(Sys.time())))
  txt <- rawToChar(raw); Encoding(txt) <- "UTF-8"
  list(ok = st == 200, url = url, status = st, ct = ct, bytes = length(raw),
       body = txt, archivo = ruta, cache = FALSE)
}
leer <- function(archivo) jsonlite::fromJSON(file.path(DIR_CACHE, archivo), simplifyVector = TRUE)
norm <- function(x) { x <- toupper(trimws(as.character(x)))
  x <- iconv(x, to = "ASCII//TRANSLIT"); x <- gsub("[^A-Z ]", "", x); gsub("\\s+", " ", x) }

BASE <- "https://web-back.senado.cl/api/"

# =============================================================================
# BLOQUE 1 — Descubrimiento: que operaciones existen bajo /api/
# El backend es Drupal 10; lo inexistente devuelve 404 con HTML, no JSON.
# =============================================================================
bloque_1_descubrimiento <- function() {
  candidatos <- c("", "legislaturas", "legislatura", "legislatures", "sessions", "sesiones",
                  "comisiones", "committees", "proyectos", "boletines", "materias",
                  "partidos", "circunscripciones", "regiones", "votes", "votaciones",
                  "openapi.json", "swagger.json", "docs")
  for (cd in candidatos) {
    nom <- if (cd == "") "api_root" else gsub("[^A-Za-z0-9]", "_", cd)
    res <- sondear(paste0(BASE, cd), sprintf("senado_probe_%s.json", nom))
    cat(sprintf("%-24s status=%s bytes=%s\n", cd, res$status, res$bytes %||% "cache"))
  }
}

# =============================================================================
# BLOQUE 2 — Padron del periodo vigente y su contraste independiente
# =============================================================================
bloque_2_padron <- function() {
  sondear(paste0(BASE, "parlamentarios?vigentes=1&limit=300"),
          "senado_parlamentarios_vigentes_limit300.json")
  rost <- leer("senado_parlamentarios_vigentes_limit300.json")$data$data
  sen  <- rost[rost$CAMARA == "S", ]
  cat("padron candidato: filas CAMARA=='S' =", nrow(sen),
      "| ids distintos =", length(unique(sen$ID_PARLAMENTARIO)), "\n")
  cat("circunscripciones =", length(unique(sen$CIRCUNSCRIPCION_ID)),
      "| suma de escanos =", sum(table(sen$CIRCUNSCRIPCION_ID)), "\n")
  invisible(sen)
}

# ---- BCN: padron independiente derivado del cargo "Senador" (cl/cargo/2) ----
SPARQL_BCN <- "https://datos.bcn.cl/sparql"
BIO <- "http://datos.bcn.cl/ontologies/bcn-biographies#"
sparql <- function(query, archivo) {
  ruta <- file.path(DIR_CACHE, archivo)
  if (!file.exists(ruta)) {
    Sys.sleep(0.3)
    r <- GET(SPARQL_BCN, query = list(query = query, output = "json"),
             add_headers(Accept = "application/sparql-results+json",
                         `User-Agent` = "transparencia-legislativa-chile/auditoria"),
             timeout(150))
    writeBin(content(r, as = "raw"), ruta)
    registrar(data.frame(url = paste0(SPARQL_BCN, " [SPARQL]"), archivo = archivo,
                         status = status_code(r), content_type = headers(r)[["content-type"]] %||% "?",
                         bytes = file.info(ruta)$size, error = NA, ts = format(Sys.time())))
  }
  txt <- readChar(ruta, file.info(ruta)$size, useBytes = TRUE); Encoding(txt) <- "UTF-8"; txt
}
sparql_df <- function(txt) {
  j <- jsonlite::fromJSON(txt, simplifyVector = FALSE)
  b <- j$results$bindings; if (!length(b)) return(data.frame())
  vars <- unlist(j$head$vars)
  out <- lapply(vars, function(v) vapply(b, function(x)
    if (is.null(x[[v]])) NA_character_ else as.character(x[[v]]$value), character(1)))
  names(out) <- vars; as.data.frame(out, stringsAsFactors = FALSE)
}

bloque_2b_bcn <- function(sen) {
  q <- paste0("SELECT ?persona ?idsen ?label ?cargo ?ini ?fin WHERE { ",
    "?persona <", BIO, "hasParliamentaryAppointment> ?cargo . ",
    "?cargo <", BIO, "hasPosition> <http://datos.bcn.cl/recurso/cl/cargo/2> . ",
    "?cargo <", BIO, "hasBeginning> ?b . ?b <", BIO, "originalDate> ?ini . ",
    "OPTIONAL { ?cargo <", BIO, "hasEnd> ?e . ?e <", BIO, "originalDate> ?fin } ",
    "OPTIONAL { ?persona <", BIO, "idSenado> ?idsen } ",
    "OPTIONAL { ?persona <http://www.w3.org/2004/02/skos/core#prefLabel> ?label } }")
  d <- sparql_df(sparql(q, "bcn_periodos_senador.json"))
  d$ini_d <- as.Date(d$ini); d$fin_d <- as.Date(d$fin)
  vig <- d[!is.na(d$ini_d) & d$ini_d <= FECHA_CORRIDA &
             (is.na(d$fin_d) | d$fin_d >= FECHA_CORRIDA), ]
  ids_A <- sort(unique(as.integer(sen$ID_PARLAMENTARIO)))
  ids_B <- sort(unique(as.integer(vig$idsen)))
  cat("BCN: personas con cargo Senador vigente =", length(unique(vig$persona)),
      "| idSenado distintos =", length(ids_B), "\n")
  cat("cruce backend vs BCN: interseccion =", length(intersect(ids_A, ids_B)),
      "| solo backend =", length(setdiff(ids_A, ids_B)),
      "| solo BCN =", length(setdiff(ids_B, ids_A)), "\n")
  invisible(list(vig = vig, ids_A = ids_A, ids_B = ids_B))
}

# ---- wspublico: se INVENTARIA, no se usa como padron (invariante del encargo)
bloque_2c_wspublico <- function(sen) {
  r <- sondear("https://tramitacion.senado.cl/wspublico/senadores_vigentes.php",
               "senado_wspublico_senadores_vigentes.xml", accept = "application/xml")
  doc <- xml2::read_xml(file.path(DIR_CACHE, "senado_wspublico_senadores_vigentes.xml"))
  n <- xml2::xml_find_all(doc, "//senador")
  pid <- as.integer(vapply(n, function(x) texto_nodo(x, "./PARLID") %||% NA_character_, character(1)))
  cat("wspublico senadores_vigentes.php: nodos //senador =", length(n),
      "| contenidos en el padron del backend =", sum(pid %in% sen$ID_PARLAMENTARIO),
      "| del padron ausentes aqui =", length(setdiff(sen$ID_PARLAMENTARIO, pid)), "\n")
}

# =============================================================================
# BLOQUE 3 — Espacio de identificadores: colision contra el id de la Camara
# =============================================================================
bloque_3_identificadores <- function(sen) {
  sondear(paste0(BASE, "parlamentarios?limit=1000"),
          "senado_parlamentarios_historico_limit1000.json")
  h <- leer("senado_parlamentarios_historico_limit1000.json")$data$data
  cat("padron historico del backend: total =",
      leer("senado_parlamentarios_historico_limit1000.json")$data$total,
      "| filas =", nrow(h), "| ids distintos =", length(unique(h$ID_PARLAMENTARIO)), "\n")
  h$k <- norm(h$NOMBRE_COMPLETO)
  cat("nombres normalizados repetidos (misma persona, dos ids) =",
      length(names(which(table(h$k) > 1))), "de", length(unique(h$k)), "nombres\n")

  dip <- readRDS(file.path(ROOT, "40_salidas", "intermedios", "diputados.rds"))
  ids_cam <- sort(unique(as.integer(dip$diputado_id)))
  ids_sen <- sort(unique(as.integer(sen$ID_PARLAMENTARIO)))
  ch <- intersect(ids_sen, ids_cam)
  cat("COLISION ids senadores vigentes vs diputado_id de la Camara:", length(ch), "valores\n")
  if (length(ch)) {
    comp <- data.frame(id = ch,
      senado = sen$NOMBRE_COMPLETO[match(ch, as.integer(sen$ID_PARLAMENTARIO))],
      camara = dip$nombre[match(ch, as.integer(dip$diputado_id))], stringsAsFactors = FALSE)
    print(comp)
    cat("  de esos, persona DISTINTA en cada espacio:",
        sum(norm(comp$senado) != norm(comp$camara)), "de", nrow(comp), "\n")
  }
  dipb <- h[h$CAMARA == "D" & h$ID_PARLAMENTARIO %in%
              leer("senado_parlamentarios_vigentes_limit300.json")$data$data$ID_PARLAMENTARIO, ]
  m <- match(norm(dipb$NOMBRE_COMPLETO), norm(dip$nombre))
  cat("diputados vigentes empalmados por nombre entre backend y diputados.rds:",
      sum(!is.na(m)), "de", nrow(dipb), "| de esos, con el MISMO numero de id:",
      sum(as.integer(dipb$ID_PARLAMENTARIO[!is.na(m)]) == as.integer(dip$diputado_id[m[!is.na(m)]])), "\n")
}

# =============================================================================
# BLOQUE 4 — Catalogo de sesiones y panel nominal de la legislatura vigente
# =============================================================================
bloque_4_sesiones <- function() {
  sondear(paste0(BASE, "legislatures?limit=100"), "senado_probe_legislatures_limit100.json")
  L <- leer("senado_probe_legislatures_limit100.json")$data
  cat("legislaturas devueltas:", nrow(L), "| NUMERO", min(L$NUMERO), "-", max(L$NUMERO), "\n")
  ID_LEG <- L$ID_LEGISLATURA[1]
  cat("legislatura vigente:", ID_LEG, "(numero", L$NUMERO[1], ",", L$INICIO[1], "-", L$TERMINO[1], ")\n")

  sondear(sprintf("%ssessions?id_legislatura=%s&limit=500", BASE, ID_LEG),
          sprintf("senado_sessions_legislatura_%s_limit500.json", ID_LEG))
  js <- leer(sprintf("senado_sessions_legislatura_%s_limit500.json", ID_LEG))
  ses <- js$data$data; ses$FECHA_D <- as.Date(ses$FECHA, format = "%d/%m/%Y")
  cat("sesiones de la legislatura", ID_LEG, ": total declarado =", js$data$total,
      "| filas =", nrow(ses), "| ID_SESION distintos =", length(unique(ses$ID_SESION)), "\n")
  cat("  celebradas (FECHA <=", format(FECHA_CORRIDA), ") =", sum(ses$FECHA_D <= FECHA_CORRIDA),
      "| agendadas a futuro =", sum(ses$FECHA_D > FECHA_CORRIDA), "\n")
  print(table(ses$TIPO_SESION))

  sondear(sprintf("%ssessions/attendance?id_legislatura=%s", BASE, ID_LEG),
          sprintf("senado_attendance_legislatura_%s.json", ID_LEG))

  # censo: una llamada por sesion del catalogo
  filas <- list(); res <- list()
  for (i in seq_len(nrow(ses))) {
    id <- ses$ID_SESION[i]
    sondear(sprintf("%ssessions/attendance?id_sesion=%s", BASE, id),
            sprintf("senado_attendance_sesion_%s.json", id))
    D <- leer(sprintf("senado_attendance_sesion_%s.json", id))$data$DATA
    if (!is.data.frame(D)) next
    D$ID_SESION_CAT <- id
    filas[[as.character(id)]] <- D[, c("ID_SESION_CAT","ID_PARLAMENTARIO","ASISTENCIA","JUSTIFICACION")]
    t <- table(D$ASISTENCIA)
    res[[length(res)+1]] <- data.frame(id_sesion = id, fecha = ses$FECHA[i],
      tipo = ses$TIPO_SESION[i], n = nrow(D),
      asiste = as.integer(t["Asiste"] %||% 0L), ausente = as.integer(t["Ausente"] %||% 0L),
      justif = sum(!is.na(D$JUSTIFICACION) & trimws(as.character(D$JUSTIFICACION)) != ""),
      stringsAsFactors = FALSE)
  }
  R <- do.call(rbind, res); R$asiste[is.na(R$asiste)] <- 0L
  utils::write.csv(R, file.path(DIR_CACHE, "_censo_asistencia_sesiones_507.csv"), row.names = FALSE)
  P <- do.call(rbind, filas)
  cat("panel nominal: filas =", nrow(P), "| sesiones =", length(unique(P$ID_SESION_CAT)),
      "| senadores distintos =", length(unique(P$ID_PARLAMENTARIO)), "\n")
  cat("sesiones con CERO asistentes (todas las filas 'Ausente') =", sum(R$asiste == 0),
      "de", nrow(R), "\n")

  # conciliacion contra el agregado oficial
  A <- leer(sprintf("senado_attendance_legislatura_%s.json", ID_LEG))$data
  ceros <- names(which(tapply(P$ASISTENCIA == "Asiste", P$ID_SESION_CAT, sum) == 0))
  panel <- tapply(P$ASISTENCIA == "Asiste", P$ID_PARLAMENTARIO, sum)
  ok <- sum(A$DATA$ASISTIO_A == as.integer(panel[as.character(A$DATA$ID_PARLAMENTARIO)]))
  cat("conciliacion ASISTIO_A oficial vs recuento del panel:", ok, "de", nrow(A$DATA), "\n")
  cat("TOTAL_SESIONES declarado =", A$TOTAL_SESIONES, "| sesiones del catalogo =", nrow(R),
      "| sesiones con cero asistentes =", length(ceros), "\n")
  cat("identidad ASISTIO_A + JUSTIFICADO + SIN_JUSTIFICAR, valores distintos:",
      paste(unique(A$DATA$ASISTIO_A + A$DATA$JUSTIFICADO + A$DATA$SIN_JUSTIFICAR),
            collapse = ", "), "\n")
}

# =============================================================================
# BLOQUE 5 — Parametros de /api/votes (paginacion y filtros)
# =============================================================================
bloque_5_votes <- function() {
  for (p in list(c("votes?limit=50", "votes_limit50"),
                 c("votes?limit=50&offset=50", "votes_limit50_offset50"),
                 c("votes?limit=50&page=2", "votes_limit50_page2"),
                 c("votes?id_legislatura=507", "votes_por_legislatura"),
                 c("votes?id_sesion=10241", "votes_por_sesion"),
                 c("votes?boletin=18431-31", "votes_por_boletin"))) {
    r <- sondear(paste0(BASE, p[1]), sprintf("senado_probe_%s.json", p[2]))
    j <- jsonlite::fromJSON(r$archivo)
    cat(sprintf("%-32s total=%-6s filas=%s\n", p[1], j$data$total, nrow(j$data$data)))
  }
  a <- file.path(DIR_CACHE, "senado_probe_votes_limit50.json")
  b <- file.path(DIR_CACHE, "senado_probe_votes_limit50_page2.json")
  cat("limit=50 identico a limit=50&page=2 (=> 'page' se ignora):",
      identical(readBin(a, "raw", file.info(a)$size), readBin(b, "raw", file.info(b)$size)), "\n")
}

# =============================================================================
main <- function() {
  cat("=== BLOQUE 1: descubrimiento ===\n");      bloque_1_descubrimiento()
  cat("\n=== BLOQUE 2: padron ===\n");             sen <- bloque_2_padron()
  cat("\n=== BLOQUE 2b: BCN independiente ===\n"); bloque_2b_bcn(sen)
  cat("\n=== BLOQUE 2c: wspublico ===\n");         bloque_2c_wspublico(sen)
  cat("\n=== BLOQUE 3: identificadores ===\n");    bloque_3_identificadores(sen)
  cat("\n=== BLOQUE 4: sesiones ===\n");           bloque_4_sesiones()
  cat("\n=== BLOQUE 5: votes ===\n");              bloque_5_votes()
}
if (!interactive()) main()
