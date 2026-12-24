# =============================================================================
# 20260807_sondeo_eje_tematico_senado.R
# -----------------------------------------------------------------------------
# Proposito: medir la SIMETRIA DEL EJE TEMATICO entre camaras, del lado del
#            Senado. Responde el desglose a)-f) del encargo aplicado al Senado:
#            catalogo de materias, proyecto->materia, votacion->proyecto,
#            proyecto->tramitacion, proyecto->autoria, y BOLETIN COMO LLAVE COMUN.
# Naturaleza: diagnostico de SOLO LECTURA. No forma parte del pipeline.
# Salidas:   una respuesta cruda por llamada en 20_insumos/exploracion/20260807/
#            con prefijo "tem_" + _manifiesto_llamadas_tematico_senado.csv
# Cortesia:  Sys.sleep(0.4) entre llamadas; toda respuesta se cachea y NO se
#            re-descarga si el archivo ya existe.
# Fuentes:   (1) https://web-back.senado.cl/api/            backend JSON del Senado
#            (2) https://tramitacion.senado.cl/wspublico/   servicios XML de tramitacion
# =============================================================================

ROOT <- here::here()
source(file.path(ROOT, "10_utils", "10_utils.R"))
instalar_si_falta(c("httr", "jsonlite", "xml2", "fs"))
library(httr); library(jsonlite)

DIR_CACHE <- file.path(ROOT, "20_insumos", "exploracion", "20260807")
fs::dir_create(DIR_CACHE)
RUTA_MAN <- file.path(DIR_CACHE, "_manifiesto_llamadas_tematico_senado.csv")
UA_NAV <- "Mozilla/5.0 (transparencia_legislativa_chile; R; datos publicos)"
BASE <- "https://web-back.senado.cl/api/"
WSP  <- "https://tramitacion.senado.cl/wspublico/"

registrar <- function(fila) {
  fila <- as.data.frame(lapply(fila, as.character), stringsAsFactors = FALSE)
  if (file.exists(RUTA_MAN)) {
    prev <- utils::read.csv(RUTA_MAN, stringsAsFactors = FALSE, colClasses = "character")
    utils::write.csv(rbind(prev, fila), RUTA_MAN, row.names = FALSE)
  } else utils::write.csv(fila, RUTA_MAN, row.names = FALSE)
}

# GET generico: guarda SIEMPRE el cuerpo crudo, tambien en 404 (un 404 es
# informacion: "probado-y-no-existe", no un fallo a esconder).
sondear <- function(url, archivo, accept = "application/json", timeout_s = 60L) {
  ruta <- file.path(DIR_CACHE, archivo)
  if (file.exists(ruta)) {
    txt <- readChar(ruta, file.info(ruta)$size, useBytes = TRUE); Encoding(txt) <- "UTF-8"
    return(list(ok = TRUE, url = url, status = "cache", archivo = ruta,
                body = txt, bytes = file.info(ruta)$size, cache = TRUE))
  }
  Sys.sleep(0.4)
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
leer <- function(a) jsonlite::fromJSON(file.path(DIR_CACHE, a), simplifyVector = TRUE)

# =============================================================================
# FASE A — descubrimiento de rutas tematicas (backend del Senado y wspublico)
# =============================================================================
fase_A <- function() {
  cand_api <- c("bills", "projects", "proyectos-de-ley", "tramitacion", "tramites",
                "boletin", "subjects", "topics", "temas", "asuntos", "matters",
                "motions", "documents", "intervenciones", "oficios", "agenda",
                "cuenta", "votes/detail", "sessions/votes", "parlamentarios/votaciones",
                "sessions/cuenta", "search", "buscador", "seil")
  for (cd in cand_api) {
    nom <- gsub("[^A-Za-z0-9]", "_", cd)
    r <- sondear(paste0(BASE, cd), sprintf("tem_senado_probe_%s.json", nom))
    cat(sprintf("  api/%-28s status=%s bytes=%s\n", cd, r$status, r$bytes %||% "?"))
  }
  cand_wsp <- c("", "tramitacion.php", "index.php", "comisiones.php",
                "sesiones.php", "votaciones.php", "materias.php")
  for (cd in cand_wsp) {
    nom <- if (cd == "") "raiz" else gsub("[^A-Za-z0-9]", "_", cd)
    r <- sondear(paste0(WSP, cd), sprintf("tem_wsp_probe_%s.xml", nom), accept = "*/*")
    cat(sprintf("  wspublico/%-22s status=%s bytes=%s\n", cd, r$status, r$bytes %||% "?"))
  }
}

# =============================================================================
# FASE B — boletines REALES del lado de la Camara (universo local)
# =============================================================================
boletines_reales <- function() {
  pr <- readRDS(file.path(ROOT, "40_salidas", "intermedios", "proyectos.rds"))
  vo <- readRDS(file.path(ROOT, "40_salidas", "intermedios", "votos.rds"))
  b_aut <- sort(unique(pr$boletin[!is.na(pr$boletin)]))
  b_vot <- sort(unique(vo$boletin[!is.na(vo$boletin)]))
  b_all <- sort(unique(c(b_aut, b_vot)))
  cat("boletines autorados (proyectos.rds) =", length(b_aut),
      "| votados (votos.rds) =", length(b_vot),
      "| union =", length(b_all), "\n")
  list(aut = b_aut, vot = b_vot, all = b_all)
}

# =============================================================================
# FASE C — CENSO: los 381 boletines REALES de la Camara contra el Senado
# El numero de boletin va SIN sufijo en tramitacion.php (comprobado: con sufijo
# devuelve "No existe el numero de boletin solicitado") y CON sufijo en
# web-back.senado.cl/api/votes?boletin=.
# =============================================================================
fase_C_censo_tramitacion <- function(bols) {
  for (i in seq_along(bols)) {
    b <- bols[i]; sin <- sub("-.*$", "", b)
    sondear(paste0(WSP, "tramitacion.php?boletin=", sin),
            sprintf("tem_wsp_tram_%s.xml", sin), accept = "*/*")
    if (i %% 25 == 0) cat("  tramitacion.php:", i, "de", length(bols), "\n")
  }
}
fase_C_censo_votes <- function(bols) {
  for (i in seq_along(bols)) {
    b <- bols[i]
    sondear(sprintf("%svotes?boletin=%s", BASE, b),
            sprintf("tem_senado_votes_bol_%s.json", gsub("-", "_", b)))
    if (i %% 25 == 0) cat("  api/votes?boletin=:", i, "de", length(bols), "\n")
  }
}

# =============================================================================
# FASE D — parseo del censo de dossiers de tramitacion.php
# Devuelve un data.frame con una fila por boletin pedido.
# =============================================================================
norm <- function(x) { x <- toupper(trimws(as.character(x)))
  x <- iconv(x, to = "ASCII//TRANSLIT"); x <- gsub("[^A-Z0-9 ]", " ", x); trimws(gsub("\\s+", " ", x)) }

parsear_censo <- function(bols) {
  filas <- list(); mat <- list(); aut <- list(); tra <- list()
  for (b in bols) {
    sin <- sub("-.*$", "", b)
    ruta <- file.path(DIR_CACHE, sprintf("tem_wsp_tram_%s.xml", sin))
    if (!file.exists(ruta)) next
    txt <- readChar(ruta, file.info(ruta)$size, useBytes = TRUE); Encoding(txt) <- "UTF-8"
    if (grepl("^\\s*<div", txt)) {                       # respuesta de error del servicio
      filas[[b]] <- data.frame(boletin = b, resuelto = FALSE, stringsAsFactors = FALSE); next
    }
    d <- tryCatch(xml2::read_xml(ruta), error = function(e) NULL)
    if (is.null(d)) { filas[[b]] <- data.frame(boletin = b, resuelto = FALSE); next }
    p <- xml2::xml_find_first(d, "//proyecto")
    if (inherits(p, "xml_missing")) { filas[[b]] <- data.frame(boletin = b, resuelto = FALSE); next }
    g <- function(x) { v <- xml2::xml_text(xml2::xml_find_first(p, x)); if (is.na(v)) NA_character_ else trimws(v) }
    ms <- trimws(xml2::xml_text(xml2::xml_find_all(p, "./materias/materia/DESCRIPCION")))
    as_ <- trimws(xml2::xml_text(xml2::xml_find_all(p, "./autores/autor/PARLAMENTARIO")))
    tn <- xml2::xml_find_all(p, "./tramitacion/tramite")
    tf <- trimws(xml2::xml_text(xml2::xml_find_all(p, "./tramitacion/tramite/FECHA")))
    if (length(ms))  mat[[b]] <- data.frame(boletin = b, materia = ms, stringsAsFactors = FALSE)
    if (length(as_)) aut[[b]] <- data.frame(boletin = b, autor = as_, stringsAsFactors = FALSE)
    if (length(tn))  tra[[b]] <- data.frame(boletin = b,
      fecha = tf, etapa = trimws(xml2::xml_text(xml2::xml_find_all(p, "./tramitacion/tramite/ETAPDESCRIPCION"))),
      camara = trimws(xml2::xml_text(xml2::xml_find_all(p, "./tramitacion/tramite/CAMARATRAMITE"))),
      stringsAsFactors = FALSE)
    filas[[b]] <- data.frame(boletin = b, resuelto = TRUE,
      boletin_dev = g("./descripcion/boletin"), titulo = g("./descripcion/titulo"),
      fecha_ingreso = g("./descripcion/fecha_ingreso"), iniciativa = g("./descripcion/iniciativa"),
      camara_origen = g("./descripcion/camara_origen"), etapa = g("./descripcion/etapa"),
      estado = g("./descripcion/estado"), leynro = g("./descripcion/leynro"),
      n_materias = length(ms), n_autores = length(as_), n_tramites = length(tn),
      n_tramites_con_fecha = sum(!is.na(tf) & tf != ""),
      n_votaciones = length(xml2::xml_find_all(p, "./votaciones/*")),
      n_urgencias = length(xml2::xml_find_all(p, "./urgencias/urgencia")),
      n_oficios = length(xml2::xml_find_all(p, "./oficios/oficio")),
      stringsAsFactors = FALSE)
  }
  list(proy = dplyr::bind_rows(filas), mat = dplyr::bind_rows(mat),
       aut = dplyr::bind_rows(aut), tra = dplyr::bind_rows(tra))
}
