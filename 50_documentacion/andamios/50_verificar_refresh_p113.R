# =============================================================================
# 50_verificar_refresh_p113.R
# -----------------------------------------------------------------------------
# Proposito: probar, sin red, las compuertas y la herencia que agrego P-113 para
#            que el refresh semanal no se detenga por causas ajenas al dato, y
#            para que si se detenga cuando debe. Cada caso reproduce una de las
#            seis corridas fallidas entre el 2026-11-16 y el 2026-12-21, o el
#            estado que esa corrida habria encontrado despues.
# Como:      copia el proyecto a un directorio temporal, escribe capturas
#            sinteticas derivadas de una captura real fija y corre los pasos de
#            verdad (no copias de sus funciones). El arbol del proyecto no se toca.
# Uso:       Rscript 50_documentacion/andamios/50_verificar_refresh_p113.R
# Salida:    una linea [ok] o [FALLA] por caso; estado 1 si alguno falla.
# Creado:    2026-12-23 (sesion 26)
# =============================================================================

raiz <- rprojroot::find_root(rprojroot::has_file(".here"))

# ---- Copia de trabajo --------------------------------------------------------
taller <- file.path(tempdir(), "p113")
dir.create(taller, recursive = TRUE)
for (d in c("10_utils", "30_procesamiento", "20_insumos/territorio"))
  fs::dir_copy(file.path(raiz, d), file.path(taller, d))
invisible(file.copy(file.path(raiz, c(".here", "00_run_all.R", ".gitignore")), taller))
for (d in c("20_insumos/camara", "20_insumos/senado", "40_salidas/intermedios"))
  dir.create(file.path(taller, d), recursive = TRUE)

# La base es una captura fija y no la ultima: la ultima cambia cada semana (trae
# reemplazos nuevos, o un anno todavia vacio) y los casos dejarian de ser los mismos.
# Las capturas no se borran (D66), asi que este corte siempre esta.
CORTE_BASE <- "20261109"
real <- function(dir, nombre) {
  f <- file.path(raiz, "20_insumos", dir, sprintf("%s_%s.rds", CORTE_BASE, nombre))
  if (!file.exists(f)) stop("Falta la captura base del arnes: ", f, call. = FALSE)
  readRDS(f)
}
xml_roster_real <- real("camara", "diputados")
nominal_real    <- real("camara", "asistencia_nominal_2026_tope-inf")
periodo_real    <- real("camara", "periodo_legislativo")
sil_real        <- real("senado", "tramitacion_sil_2026_tope-inf")

# Antes de cargar `here`: su raiz se fija una vez por sesion.
setwd(taller)
suppressPackageStartupMessages(library(dplyr))
source("10_utils/10_utils.R")

CORTE   <- "2027-12-20"     # posterior a toda captura real
ASUME   <- "2027-12-15"
CESA    <- "2027-12-10"
compacto <- gsub("-", "", CORTE)
conf <- readLines("10_utils/10_configuracion.R", encoding = "UTF-8")
conf <- sub("^CORTE_FECHA <- .*", sprintf("CORTE_FECHA <- \"%s\"", CORTE), conf)
# Un solo anno de cobertura: el acumulado tiene sus propios casos al final.
anio <- as.integer(substr(CORTE, 1, 4))
conf <- sub("^ANIO_INICIO_COBERTURA <- .*", sprintf("ANIO_INICIO_COBERTURA <- %dL", anio), conf)
writeLines(conf, "10_utils/10_configuracion.R", useBytes = TRUE)

# ---- Red simulada: ninguna llamada sale --------------------------------------
llamadas <- 0L
simular_http <- function(status) {
  llamadas <<- 0L
  falso <- function(...) {
    llamadas <<- llamadas + 1L
    structure(list(status_code = status, headers = list(), content = raw(0)), class = "response")
  }
  utils::assignInNamespace("GET", falso, ns = "httr")
}
simular_http(403L)
# Sin red no hay fuente a la que darle respiro: las pausas entre consultas sobran.
Sys.sleep <- function(...) invisible(NULL)

# ---- Utilidades del arnes ----------------------------------------------------
fallas <- 0L; casos <- 0L
caso <- function(nombre, condicion, detalle = "") {
  casos <<- casos + 1L
  ok <- isTRUE(condicion)
  if (!ok) fallas <<- fallas + 1L
  cat(sprintf("%-8s %s%s\n", if (ok) "[ok]" else "[FALLA]", nombre,
              if (!ok && nzchar(detalle)) paste0("\n         ", detalle) else ""))
}
# Devuelve "" si el paso termina, o el mensaje de su stop().
correr <- function(paso) {
  salida <- capture.output(r <- tryCatch({
    source(file.path("30_procesamiento", paso), local = new.env(parent = globalenv())); ""
  }, error = function(e) conditionMessage(e), warning = function(w) ""))
  attr(r, "log") <- salida
  r
}
intermedio <- function(nm) readRDS(file.path("40_salidas/intermedios", paste0(nm, ".rds")))
captura <- function(obj, nombre, dir = "camara", corte = compacto)
  saveRDS(obj, file.path("20_insumos", dir, sprintf("%s_%s.rds", corte, nombre)))

# Roster sintetico: el real, mas las modificaciones de cada caso.
crosswalk <- utils::read.csv("20_insumos/territorio/20260724_crosswalk_distrito_diputado.csv",
                             comment.char = "#", colClasses = "character")
roster_xml <- function(nuevos = c("90001", "90002"), cesan = 2L, distrito = TRUE,
                       suma_ids = 0L, conflicto = FALSE) {
  x <- xml2::read_xml(xml_roster_real); xml2::xml_ns_strip(x)
  dps <- xml2::xml_find_all(x, "//DiputadoPeriodo")
  ids <- xml2::xml_text(xml2::xml_find_first(dps, "./Diputado/Id"))
  dps <- dps[ids %in% crosswalk$diputado_id]
  ids <- ids[ids %in% crosswalk$diputado_id]
  for (nodo in xml2::xml_find_all(x, "//DiputadoPeriodo/Distrito")) xml2::xml_remove(nodo)
  poner_distrito <- function(dp, d) {
    n <- xml2::xml_add_child(dp, "Distrito"); xml2::xml_add_child(n, "Numero", as.character(d))
  }
  if (distrito) for (k in seq_along(dps)) {
    d <- as.integer(crosswalk$distrito[match(ids[k], crosswalk$diputado_id)])
    if (conflicto && k == 1L) d <- d %% 28L + 1L
    poner_distrito(dps[[k]], d)
  }
  for (k in seq_len(cesan))
    xml2::xml_set_text(xml2::xml_find_first(dps[[k]], "./FechaInicio"), paste0(CESA, "T23:59:59"))
  for (id in nuevos) {
    ultimo <- dps[[length(dps)]]
    xml2::xml_add_sibling(ultimo, ultimo)      # la copia queda justo despues
    n <- xml2::xml_find_first(ultimo, "./following-sibling::DiputadoPeriodo[1]")
    xml2::xml_set_text(xml2::xml_find_first(n, "./Diputado/Id"), id)
    ms <- xml2::xml_find_all(n, ".//Militancia")
    for (m in ms[-1]) xml2::xml_remove(m)
    xml2::xml_set_text(xml2::xml_find_first(ms[[1]], "./FechaInicio"), paste0(ASUME, "T00:00:00"))
  }
  if (suma_ids > 0L) for (n in xml2::xml_find_all(x, "//DiputadoPeriodo/Diputado/Id"))
    xml2::xml_set_text(n, as.character(as.integer(xml2::xml_text(n)) + suma_ids))
  attr_cesan <- ids[seq_len(cesan)]
  structure(as.character(x), cesan = attr_cesan)
}

# ---- 32: roster y territorio -------------------------------------------------
captura(periodo_real, "periodo_legislativo")
x <- roster_xml(); cesan <- attr(x, "cesan")
captura(as.character(x), "diputados")
r <- correr("32_extraer_diputados.R")
d <- if (r == "") intermedio("diputados")
caso("32: dos reemplazos con distrito en la API no detienen el paso", r == "", r)
caso("32: el roster trae a los que entran y a los que cesaron",
     all(c("90001", "90002", cesan) %in% d$diputado_id) && !anyNA(d$distrito) && !anyNA(d$region))

captura(as.character(roster_xml(suma_ids = 50000L)), "diputados")
r <- correr("32_extraer_diputados.R")
caso("32: otra numeracion de ids detiene el paso (corrida 2026-11-16)",
     grepl("cambio la numeracion", r), r)

captura(as.character(roster_xml(conflicto = TRUE)), "diputados")
r <- correr("32_extraer_diputados.R")
caso("32: distrito distinto entre insumo y API detiene el paso", grepl("difieren", r), r)

captura(as.character(roster_xml(distrito = FALSE)), "diputados")
r <- correr("32_extraer_diputados.R")
caso("32: quien entra sin distrito en ninguna fuente detiene el paso (corrida 2026-12-21)",
     grepl("2 diputado\\(s\\) sin distrito", r), r)

captura(as.character(roster_xml(nuevos = character(0), cesan = 0L, distrito = FALSE)), "diputados")
r <- correr("32_extraer_diputados.R")
caso("32: una captura previa a que la API trajera Distrito sigue funcionando", r == "", r)

# Nombres en mayusculas (fuente desde diciembre de 2026): manda el previo del mismo
# id si el apellido coincide; quien no tiene previo se capitaliza.
captura(as.character(roster_xml(nuevos = character(0), cesan = 0L)), "diputados", corte = "20271206")
invisible(correr("32_extraer_diputados.R"))
en_mayus <- xml2::read_xml(as.character(roster_xml()))
for (xp in c("Nombre", "Nombre2", "ApellidoPaterno", "ApellidoMaterno"))
  for (n in xml2::xml_find_all(en_mayus, paste0("//Diputado/", xp)))
    xml2::xml_set_text(n, sub("^FELIX$", "FELIX ELLIOT", chartr("ÁÉÍÓÚ", "AEIOU", toupper(xml2::xml_text(n)))))
captura(as.character(en_mayus), "diputados")
r <- correr("32_extraer_diputados.R")
d <- if (r == "") intermedio("diputados")
prev <- xml2::read_xml(as.character(roster_xml(nuevos = character(0), cesan = 0L)))
nom_prev <- vapply(xml2::xml_find_all(prev, "//DiputadoPeriodo/Diputado"), function(n)
  paste(stats::na.omit(vapply(c("./Nombre", "./Nombre2", "./ApellidoPaterno", "./ApellidoMaterno"),
                              function(xp) texto_nodo(n, xp), character(1))), collapse = " "), character(1))
id_prev  <- xml2::xml_text(xml2::xml_find_all(prev, "//DiputadoPeriodo/Diputado/Id"))
caso("32: un roster en mayusculas conserva los nombres ya publicados",
     r == "" && identical(d$nombre[match(id_prev, d$diputado_id)], nom_prev), r)
nuevo <- d$nombre[d$diputado_id == "90001"]
caso("32: quien no tiene nombre previo se capitaliza", nuevo != toupper(nuevo) && nuevo != tolower(nuevo), nuevo)
file.remove("20_insumos/camara/20271206_diputados.rds") |> invisible()

# Los reemplazos se acumulan en cuatro anos: los que ya estaban en la captura anterior
# no cuentan como desconocidos, y otra numeracion se sigue detectando.
muchos <- as.character(90001:90012)
captura(as.character(roster_xml(nuevos = muchos)), "diputados", corte = "20271206")
captura(as.character(roster_xml(nuevos = c(muchos, "90013"))), "diputados")
r <- correr("32_extraer_diputados.R")
caso("32: trece reemplazos acumulados en el periodo no se confunden con otra numeracion", r == "", r)
captura(as.character(roster_xml(nuevos = muchos, suma_ids = 50000L)), "diputados")
r <- correr("32_extraer_diputados.R")
caso("32: con captura anterior, otra numeracion se sigue deteniendo", grepl("cambio la numeracion", r), r)
file.remove("20_insumos/camara/20271206_diputados.rds") |> invisible()

# ---- 33: ventana de ejercicio ------------------------------------------------
captura(as.character(roster_xml()), "diputados"); invisible(correr("32_extraer_diputados.R"))
# Sesiones: las reales, mas una antes de asumir (con un "no asiste" que la fuente
# atribuye a quien aun no ejercia) y una despues, solo para 90001. De 90002 la
# fuente no publica ninguna fila, que es lo que detenia el paso.
plantilla <- nominal_real[nominal_real$sesion_id == nominal_real$sesion_id[1], ]
sesion <- function(id, fecha, ids, valor) {
  p <- plantilla[rep(1L, length(ids)), ]
  p$sesion_id <- id; p$sesion_numero <- id; p$fecha <- fecha; p$diputado_id <- ids
  p$tipo_valor <- valor; p$justificacion_codigo <- NA_character_; p$justificacion_glosa <- NA_character_
  p
}
siguen <- setdiff(crosswalk$diputado_id, cesan)
nominal <- bind_rows(nominal_real,
                     sesion("990001", "2027-12-12", c(siguen, "90001"),
                            c(rep("1", length(siguen)), "0")),
                     sesion("990002", "2027-12-16", c(siguen, "90001"), "1"))
captura(nominal, sprintf("asistencia_nominal_%d_tope-inf", anio))
r <- correr("33_extraer_asistencia.R")
caso("33: quien entra sin sesiones registradas no detiene el paso", r == "", r)
a  <- intermedio("asistencia_ambitos")
de <- function(id, amb = "periodo_vigente") a[a$diputado_id == id & a$ambito == amb, ]
caso("33: el \"no asiste\" anterior a asumir no cuenta",
     de("90001")$n_sesiones == 1L && de("90001")$n_no_asiste == 0L && de("90001")$tasa_presencia == 1)
caso("33: mismo criterio en el ambito en_ejercicio",
     de("90001", "en_ejercicio")$n_sesiones == 1L && de("90001", "en_ejercicio")$n_no_asiste == 0L)
# 90002 si ejercia el 2027-12-16 y la fuente no lo registro: 1 sesion sin registro.
caso("33: una sesion de su ventana sin fila queda sin_registro, no inasistencia",
     de("90002")$n_sin_registro == 1L && de("90002")$n_no_asiste == 0L)
caso("33: quien no tiene ninguna fila propia queda en 0 sesiones y tasa sin dato",
     de("90002", "en_ejercicio")$n_sesiones == 0L && is.na(de("90002", "en_ejercicio")$tasa_presencia))
completos <- a[a$ambito == "periodo_vigente" & !a$periodo_parcial, ]
caso("33: quien ceso no acumula sesiones posteriores",
     all(vapply(cesan, function(i) de(i)$n_sesiones == completos$n_sesiones[1] - 2L, logical(1))))
caso("33: denominador comun para quienes ejercieron todo el periodo",
     length(unique(completos$n_sesiones)) == 1L && nrow(completos) == length(siguen))

# ---- Historial: quien ceso no sale (D66) -------------------------------------
# Semana 1 (2027-12-06): la fuente todavia lista a los dos que cesaron, con su fin.
# Semana 2 (2027-12-13): retira a los dos. Semana 3 (el corte): retira ademas a una
# tercera persona sin haber declarado nunca su fin.
sin_personas <- function(xml, fuera) {
  x <- xml2::read_xml(xml)
  for (id in fuera) xml2::xml_remove(xml2::xml_find_first(
    x, sprintf("//DiputadoPeriodo[Diputado/Id='%s']", id)))
  as.character(x)
}
tercera <- siguen[1]
s1 <- as.character(roster_xml())
captura(s1, "diputados", corte = "20271206")
captura(sin_personas(s1, cesan), "diputados", corte = "20271213")
captura(sin_personas(s1, c(cesan, tercera)), "diputados")
r <- correr("32_extraer_diputados.R"); d <- if (r == "") intermedio("diputados")
caso("historial: quien la fuente retira sigue en el roster con sus datos",
     r == "" && all(c(cesan, tercera) %in% d$diputado_id) && !anyDuplicated(d$diputado_id) &&
       !anyNA(d$distrito) && !anyNA(d$nombre), r)
caso("historial: queda dicho en que corte se la vio por ultima vez",
     all(d$visto_en_corte[match(cesan, d$diputado_id)] == "2027-12-06") &&
       d$visto_en_corte[d$diputado_id == tercera] == "2027-12-13" &&
       identical(sort(d$diputado_id[!d$en_fuente]), sort(c(cesan, tercera))))
nominal_h <- nominal[!(nominal$diputado_id == tercera & nominal$fecha > "2027-12-12"), ]
captura(nominal_h, sprintf("asistencia_nominal_%d_tope-inf", anio))
r <- correr("33_extraer_asistencia.R"); a <- intermedio("asistencia_ambitos")
caso("historial: conserva el fin declarado aunque la fuente ya no lo publique",
     r == "" && all(vapply(cesan, function(i) de(i)$cesa_el == CESA && !de(i)$cesa_estimada, logical(1))), r)
caso("historial: sin fin declarado usa el ultimo registro y lo marca como estimado",
     de(tercera)$cesa_el == "2027-12-12" && de(tercera)$cesa_estimada)
caso("historial: su asistencia sigue completa",
     all(vapply(c(cesan, tercera), function(i) de(i)$n_sesiones > 0L && !is.na(de(i)$tasa_presencia), logical(1))))
# La fuente omite a alguien por error: no lo lista, pero lo registra en la ultima
# sesion. No se lo publica como cesado.
captura(sin_personas(s1, c(cesan, tercera)), "diputados")
captura(nominal, sprintf("asistencia_nominal_%d_tope-inf", anio))
invisible(correr("32_extraer_diputados.R")); r <- correr("33_extraer_asistencia.R"); a <- intermedio("asistencia_ambitos")
caso("historial: omitido del listado pero con asistencia en la ultima sesion, sigue en el cargo",
     r == "" && is.na(de(tercera)$cesa_el) && !de(tercera)$cesa_estimada, r)
# La fuente reescribe la militancia de alguien que ejercio desde el comienzo, y
# declara un fin a alguien que siguio asistiendo.
cuarta <- siguen[2]; quinta <- siguen[3]
x <- xml2::read_xml(s1)
nodo <- function(id) xml2::xml_find_first(x, sprintf("//DiputadoPeriodo[Diputado/Id='%s']", id))
for (m in xml2::xml_find_all(nodo(cuarta), ".//Militancia/FechaInicio")) xml2::xml_set_text(m, "2027-12-13T00:00:00")
xml2::xml_set_text(xml2::xml_find_first(nodo(quinta), "./FechaInicio"), "2027-12-11T23:59:59")
captura(as.character(x), "diputados")
invisible(correr("32_extraer_diputados.R")); r <- correr("33_extraer_asistencia.R"); a <- intermedio("asistencia_ambitos")
caso("33: una fecha que la asistencia desmiente no se publica",
     r == "" && is.na(de(cuarta)$asume_el) && is.na(de(quinta)$cesa_el) &&
       de(cuarta)$n_sesiones == completos$n_sesiones[1], r)
captura(as.character(roster_xml(suma_ids = 50000L)), "diputados")
r <- correr("32_extraer_diputados.R")
caso("historial: otra numeracion se detiene antes de mezclarse con el historial",
     grepl("cambio la numeracion", r), r)
invisible(file.remove(sprintf("20_insumos/camara/%s_diputados.rds", c("20271206", "20271213"))))
# La fuente corrige el campo: FechaInicio pasa a ser el inicio real del periodo.
corregido <- xml2::read_xml(as.character(roster_xml(nuevos = character(0), cesan = 0L)))
for (n in xml2::xml_find_all(corregido, "//DiputadoPeriodo/FechaInicio"))
  xml2::xml_set_text(n, paste0(periodo_real$inicio, "T00:00:00"))
captura(as.character(corregido), "diputados")
invisible(correr("32_extraer_diputados.R")); r <- correr("33_extraer_asistencia.R")
a <- if (r == "") intermedio("asistencia_ambitos")
caso("33: si la fuente cambia el significado de sus fechas, nadie queda como cesado",
     r == "" && !any(a$periodo_parcial), r)

# ---- 37: SIL sin respuesta ---------------------------------------------------
escribir_intermedio <- function(df, nm) saveRDS(df, file.path("40_salidas/intermedios", paste0(nm, ".rds")))
resueltos <- sil_real$boletin[sil_real$estado == "resuelto"]
universo  <- c(resueltos, "99999-99")
escribir_intermedio(data.frame(boletin = universo, diputado_id = "1", stringsAsFactors = FALSE), "proyectos")
escribir_intermedio(data.frame(boletin = universo[1], stringsAsFactors = FALSE), "votos")
sil_previa <- sil_real[, setdiff(names(sil_real), "corte_captura")]
captura(sil_previa, sprintf("tramitacion_sil_%d_tope-inf", anio), "senado", "20271206")
simular_http(403L)
r <- correr("37_extraer_tramitacion.R")
caso("37: con el SIL en 403 el paso termina (corridas 2026-12-08 y 2026-12-15)", r == "", r)
t37 <- intermedio("tramitacion")
caso("37: hereda todo lo que la captura previa resolvio",
     sum(t37$resuelto) == length(resueltos) && all(stats::na.omit(t37$corte_captura) == "2027-12-06"))
caso("37: un boletin sin ninguna captura queda sin tramites y sin corte",
     { z <- t37[t37$boletin == "99999-99", ]; !z$resuelto && z$n_tramites == 0L && is.na(z$corte_captura) })
caso("37: deja de insistir tras las fallas seguidas declaradas", llamadas == 5L,
     sprintf("llamadas = %d", llamadas))
# Un 200 que no trae XML cuenta como falla, no detiene la corrida.
invisible(file.remove(sprintf("20_insumos/senado/%s_tramitacion_sil_%d_tope-inf.rds", compacto, anio)))
simular_http(200L)
utils::assignInNamespace("content", function(x, ...) "<!DOCTYPE html><html><p>aviso", ns = "httr")
r <- correr("37_extraer_tramitacion.R")
caso("37: una pagina que no es XML con HTTP 200 tampoco detiene", r == "" &&
       sum(intermedio("tramitacion")$resuelto) == length(resueltos), r)
# Ni un host que responde 200 y dice no conocer ningun boletin.
invisible(file.remove(sprintf("20_insumos/senado/%s_tramitacion_sil_%d_tope-inf.rds", compacto, anio)))
utils::assignInNamespace("content", function(x, ...) "<proyectos></proyectos>", ns = "httr")
r <- correr("37_extraer_tramitacion.R")
caso("37: un SIL que de pronto no reconoce ningun boletin no borra lo ya resuelto", r == "" &&
       sum(intermedio("tramitacion")$resuelto) == length(resueltos), r)
simular_http(403L)
invisible(file.remove(sprintf("20_insumos/senado/%s_tramitacion_sil_%d_tope-inf.rds", compacto, anio)))
invisible(correr("37_extraer_tramitacion.R"))
# Segunda semana caida: la captura heredada es la previa y conserva su origen.
invisible(file.rename(sprintf("20_insumos/senado/%s_tramitacion_sil_%d_tope-inf.rds", compacto, anio),
            sprintf("20_insumos/senado/20271213_tramitacion_sil_%d_tope-inf.rds", anio)))
r <- correr("37_extraer_tramitacion.R")
caso("37: la segunda semana caida conserva el corte de origen",
     r == "" && all(stats::na.omit(intermedio("tramitacion")$corte_captura) == "2027-12-06"), r)

# ---- Gate --------------------------------------------------------------------
source("10_utils/10_diff_conteos.R")
version_json <- function(dir, ids, votos, mociones = 1L) {
  dir.create(file.path(dir, "perfiles"), recursive = TRUE)
  for (k in seq_along(ids)) {
    v <- rep(list(list(proyecto = list(boletin = "1-1"))), votos[k])
    writeLines(jsonlite::toJSON(list(votaciones = list(n_votaciones = votos[k], votos = v),
                                     proyectos = list(n_proyectos = mociones)),
                                auto_unbox = TRUE), file.path(dir, "perfiles", paste0(ids[k], ".json")))
  }
  dir
}
gate <- function(a, b) { capture.output(g <- diff_conteos_json(a, b)); g }
ids <- as.character(1:157)
A <- version_json("gate_a", ids, rep(5L, 157))
g <- gate(A, version_json("gate_b", ids[2:157], rep(9L, 156)))
caso("gate: que falte un solo perfil ya publicado detiene", g$gate == "FAIL")
g <- gate(A, version_json("gate_b2", c(ids, "2001", "2002"), c(rep(6L, 157), 0L, 0L)))
caso("gate: el ingreso de dos personas no detiene", g$gate == "OK", paste(g$motivos, collapse = "; "))
g <- gate(A, version_json("gate_c", ids, c(4L, rep(5L, 156))))
caso("gate: perder un voto en los perfiles comunes detiene", g$gate == "FAIL")
g <- gate(A, version_json("gate_d", as.character(1001:1157), rep(9L, 157)))
caso("gate: un roster con otra numeracion detiene aunque los totales suban", g$gate == "FAIL")
g <- gate(A, version_json("gate_e", ids[1:154], rep(9L, 154)))
caso("gate: menos perfiles que escanos detiene", g$gate == "FAIL")
g <- gate(A, version_json("gate_f", c(ids[1:155], "2001"), c(rep(4L, 155), 9999L)))
caso("gate: el ingreso de una persona no tapa la perdida de las demas", g$gate == "FAIL")
# Un partido nuevo se avisa en el PR y no detiene; los independientes no se avisan (D68).
con_partido <- function(dir, id, partido) {
  f <- file.path(dir, "perfiles", paste0(id, ".json"))
  p <- jsonlite::fromJSON(f, simplifyVector = FALSE)
  p$perfil <- list(id = id, partido = list(id = partido), tendencia = NULL)
  writeLines(jsonlite::toJSON(p, auto_unbox = TRUE, null = "null"), f)
}
B <- version_json("gate_g", ids, rep(5L, 157))
for (i in ids) con_partido(B, i, "IND")
sin_aviso <- capture.output(diff_conteos_json(A, B))
con_partido(B, "7", "NUEVO")
aviso <- capture.output(g <- diff_conteos_json(A, B))
caso("gate: un partido sin tendencia asignada se avisa con su sigla y no detiene",
     g$gate == "OK" && any(grepl("sin tendencia asignada.*NUEVO \\(1\\)", aviso)))
caso("gate: los independientes no cuentan como partido por clasificar",
     !any(grepl("sin tendencia asignada", sin_aviso)))
# Lo publicado no desaparece aunque la suma suba (D70).
con_detalle <- function(dir, id, sesiones, votaciones, cesa = NULL, estimada = FALSE) {
  p <- list(perfil = list(id = id, partido = list(id = "IND"), en_ejercicio = is.null(cesa),
                          cesa_el = cesa, cesa_estimada = estimada),
            asistencia = list(sesiones = lapply(sesiones, function(s) list(sesion_id = s))),
            votaciones = list(n_votaciones = length(votaciones),
                              votos = lapply(votaciones, function(v)
                                list(votacion_id = v, proyecto = list(boletin = "1-1")))),
            proyectos = list(n_proyectos = 1L))
  writeLines(jsonlite::toJSON(p, auto_unbox = TRUE, null = "null"),
             file.path(dir, "perfiles", paste0(id, ".json")))
}
version_detalle <- function(dir, ...) {
  version_json(dir, ids, rep(3L, 157))
  for (i in ids) con_detalle(dir, i, ...)
  dir
}
D  <- version_detalle("gate_h", c("s1", "s2", "s3"), c("v1", "v2", "v3"))
g  <- gate(D, version_detalle("gate_i", c("s1", "s3"), c("v1", "v2", "v3", "v4")))
caso("gate: que desaparezca una sesion publicada detiene aunque suban los votos",
     g$gate == "FAIL" && any(grepl("faltan 1 sesiones ya publicadas: s2", g$motivos)),
     paste(g$motivos, collapse = "; "))
g  <- gate(D, version_detalle("gate_j", c("s1", "s2", "s3"), c("v1", "v3", "v4", "v5")))
caso("gate: que desaparezca una votacion publicada detiene aunque el total suba",
     g$gate == "FAIL" && any(grepl("faltan 1 votaciones ya publicadas: v2", g$motivos)),
     paste(g$motivos, collapse = "; "))
g  <- gate(D, version_detalle("gate_k", c("s1", "s2", "s3", "s4"), c("v1", "v2", "v3", "v4")))
caso("gate: sumar sesiones y votaciones no detiene", g$gate == "OK",
     paste(g$motivos, collapse = "; "))
C1 <- version_detalle("gate_l", "s1", "v1"); con_detalle(C1, "9", "s1", "v1", cesa = "2026-12-17")
C2 <- version_detalle("gate_m", "s1", "v1")
caso("gate: que un cese declarado desaparezca detiene", gate(C1, C2)$gate == "FAIL")
con_detalle(C1, "9", "s1", "v1", cesa = "2026-12-17", estimada = TRUE)
caso("gate: un cese estimado si puede corregirse", gate(C1, C2)$gate == "OK")
caso("gate: avisa cuando los que ejercen no son los escanos",
     any(grepl("157 personas en ejercicio; los escanos son 155", capture.output(diff_conteos_json(C2, C2)))))

# ---- Cambio de anno (P-115, D67) ----------------------------------------------
# El portal acumula: al empezar un anno se suma y no se pierde el anterior.
corte_nuevo <- function(corte) {
  conf <- sub("^CORTE_FECHA <- .*", sprintf("CORTE_FECHA <- \"%s\"", corte),
              readLines("10_utils/10_configuracion.R", encoding = "UTF-8"))
  writeLines(conf, "10_utils/10_configuracion.R", useBytes = TRUE)
  source("10_utils/10_configuracion.R")
  compacto_ant <- compacto; compacto <<- gsub("-", "", corte)
  for (nm in c("diputados", "periodo_legislativo"))
    file.copy(sprintf("20_insumos/camara/%s_%s.rds", compacto_ant, nm),
              sprintf("20_insumos/camara/%s_%s.rds", compacto, nm), overwrite = TRUE)
}
crudos <- function(anio) list.files("20_insumos/camara", sprintf("(nominal|votos_long|proyectos_long)_%d_", anio))
cerrado <- anio; nuevo_anio <- anio + 1L
voto  <- data.frame(votacion_id = c("1", "2"), boletin = c("1-07", NA), descripcion = "x", fecha = CORTE,
                    resultado = "Aprobado", tipo = "x", diputado_id = siguen[1:2], opcion_valor = "1")
autor <- data.frame(boletin = "1-07", diputado_id = siguen[1], orden = "0", nombre = "x",
                    fecha_ingreso = CORTE, admisible = "1")
captura(as.character(roster_xml(nuevos = character(0), cesan = 0L)), "diputados")
captura(nominal_real, sprintf("asistencia_nominal_%d_tope-inf", cerrado))
captura(voto, sprintf("votos_long_%d_tope-inf", cerrado))
captura(autor, sprintf("proyectos_long_%d_tope-inf", cerrado))
pasos_anuales <- c("33_extraer_asistencia.R", "34_extraer_votaciones.R", "35_extraer_proyectos.R")
# Listado vacio con HTTP 200: es lo que la API entrega en los primeros dias de enero.
simular_http(200L)
utils::assignInNamespace("content", function(x, ...) charToRaw("<Coleccion/>"), ns = "httr")

# La misma lista vacia en un anno que ya tiene datos es la fuente fallando (vista el
# 2026-12-24 en las mociones de 2026): se detiene y no guarda la captura.
corte_nuevo(sprintf("%d-12-27", cerrado)); invisible(correr("32_extraer_diputados.R"))
r <- vapply(pasos_anuales, function(p) as.character(correr(p)), character(1))
caso("anno con datos: una lista vacia con HTTP 200 detiene los tres pasos",
     all(grepl("entrego vacia la lista", r)), paste(r, collapse = " | "))
caso("anno con datos: la lista vacia no queda guardada como captura",
     !any(startsWith(crudos(cerrado), compacto)), paste(crudos(cerrado), collapse = ", "))

# Primer corte del anno, dentro de la gracia: el anno cerrado se vuelve a pedir.
corte_nuevo(sprintf("%d-01-03", nuevo_anio))
for (a in list(c("asistencia_nominal", "nominal_real"), c("votos_long", "voto"), c("proyectos_long", "autor")))
  captura(get(a[2]), sprintf("%s_%d_tope-inf", a[1], cerrado))
invisible(correr("32_extraer_diputados.R")); llamadas <- 0L
r <- vapply(pasos_anuales, function(p) as.character(correr(p)), character(1))
caso("anno nuevo: un listado todavia vacio no detiene ningun paso", all(r == ""), paste(r, collapse = " | "))
caso("anno nuevo: los datos del anno anterior siguen completos",
     nrow(intermedio("votos")) == 2L && nrow(intermedio("proyectos")) == 1L &&
       length(unique(intermedio("asistencia_nominal")$sesion_id)) == length(unique(nominal_real$sesion_id)))
caso("anno nuevo: se consulta una vez cada servicio del anno en curso", llamadas == 3L,
     sprintf("llamadas = %d", llamadas))
invisible(file.remove(sprintf("20_insumos/camara/%s_votos_long_%d_tope-inf.rds", compacto, cerrado)))
llamadas <- 0L; invisible(correr("34_extraer_votaciones.R"))
caso("anno nuevo: dentro de la gracia el anno cerrado se vuelve a pedir a la fuente", llamadas == 1L &&
       basename(ruta_cache_anual("votos_long", cerrado, Inf)) ==
         sprintf("%s_votos_long_%d_tope-inf.rds", compacto, cerrado), sprintf("llamadas = %d", llamadas))

# Primer corte pasada la gracia: su captura queda como definitiva.
corte_nuevo(sprintf("%d-02-07", nuevo_anio)); definitiva <- compacto
for (a in list(c("asistencia_nominal", "nominal_real"), c("votos_long", "voto"), c("proyectos_long", "autor")))
  captura(get(a[2]), sprintf("%s_%d_tope-inf", a[1], cerrado))
antes <- tools::md5sum(list.files("20_insumos/camara", paste0("^", definitiva), full.names = TRUE))
corte_nuevo(sprintf("%d-02-14", nuevo_anio))
captura(transform(voto, votacion_id = c("3", "4"), fecha = sprintf("%d-02-10", nuevo_anio)),
        sprintf("votos_long_%d_tope-inf", nuevo_anio))
options(camara.refrescar = FALSE); invisible(correr("32_extraer_diputados.R")); llamadas <- 0L
r <- vapply(pasos_anuales, function(p) as.character(correr(p)), character(1))
caso("anno cerrado: pasada la gracia se lee la captura definitiva y no se descarga de nuevo",
     all(r == "") && llamadas == 2L && !any(startsWith(crudos(cerrado), compacto)),
     sprintf("llamadas = %d; %s", llamadas, paste(r, collapse = " | ")))
caso("anno cerrado: los votos de los dos annos quedan juntos",
     identical(sort(intermedio("votos")$votacion_id), c("1", "2", "3", "4")))
options(camara.refrescar = TRUE); invisible(correr("34_extraer_votaciones.R")); options(camara.refrescar = NULL)
caso("anno cerrado: ni con camara.refrescar se reescribe la captura definitiva",
     identical(antes, tools::md5sum(names(antes))))
exige <- basename(capturas_crudas_de_paso("34"))
caso("guarda: exige la definitiva del anno cerrado y la del corte para el anno en curso",
     identical(exige, sprintf("%s_votos_long_%d_tope-inf.rds", c(definitiva, compacto), c(cerrado, nuevo_anio))),
     paste(exige, collapse = ", "))
caso("guarda: un corte del anno anterior no exige nada del anno nuevo",
     identical(basename(capturas_crudas_de_paso("34", corte = CORTE)),
               sprintf("%s_votos_long_%d_tope-inf.rds", gsub("-", "", CORTE), cerrado)))

# ---- .gitignore contra lo que el bot versiona --------------------------------
g_ign <- function(ruta) suppressWarnings(system2("git", c("-C", shQuote(raiz), "check-ignore", "-q", "--no-index", shQuote(ruta)),
                                                 stdout = FALSE, stderr = FALSE)) == 0L
debe_entrar <- c(file.path(rutas_versionables_crudo(), sprintf("%s_x.rds", compacto)),
                 "20_insumos/senado/20271220_tramitacion_pedidos.txt",
                 "40_salidas/json/indice_diputados.json", "40_salidas/json/perfiles/1.json",
                 "docs/data/perfiles/1.json")
no_debe <- c("40_salidas/intermedios/votos.rds", "40_salidas/otro/x.html",
             "20_insumos/exploracion/x.json", "20_insumos/otro.csv", ".Renviron")
caso("gitignore: nada de lo que versiona el bot esta ignorado",
     !any(vapply(debe_entrar, g_ign, logical(1))),
     paste(debe_entrar[vapply(debe_entrar, g_ign, logical(1))], collapse = ", "))
caso("gitignore: intermedios, exploracion y credenciales siguen ignorados",
     all(vapply(no_debe, g_ign, logical(1))),
     paste(no_debe[!vapply(no_debe, g_ign, logical(1))], collapse = ", "))

cat(sprintf("\n%d casos, %d fallas.\n", casos, fallas))
quit(save = "no", status = if (fallas > 0) 1L else 0L)
