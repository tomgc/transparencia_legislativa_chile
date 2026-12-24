# =============================================================================
# 50_auditar_corte_publicado.R - Auditoria independiente del corte publicado
# -----------------------------------------------------------------------------
# Recalcula lo que publica docs/data/ sin usar ninguna funcion del pipeline, para no
# heredar sus puntos ciegos (CLAUDE.md, invariante 1). Nace de la revision de la
# sesion 26. No escribe nada.
#
#   Bloque 1, sin red: votos, mociones y tasa de presencia por persona contra la
#   captura cruda del corte, y personas con actividad que el portal no muestra.
#   Bloque 2, con --red: una muestra de votaciones y sesiones, y la lista completa de
#   integrantes, contra la API en vivo.
#
# Uso, desde la raiz:
#   Rscript 50_documentacion/andamios/50_auditar_corte_publicado.R
#   Rscript 50_documentacion/andamios/50_auditar_corte_publicado.R --red
# Sale con estado 1 si algo difiere. En el bloque 2 una diferencia puede ser un cambio
# de la fuente posterior al corte: se mira antes de darla por error.
# =============================================================================

suppressPackageStartupMessages({ library(dplyr); library(xml2); library(jsonlite) })

INICIO_PERIODO <- "2026-03-11"
ANIO_INICIO    <- 2026L
API            <- "https://opendata.camara.cl/camaradiputados/WServices/"
CON_RED        <- "--red" %in% commandArgs(trailingOnly = TRUE)
OPCIONES       <- c("0" = "en_contra", "1" = "a_favor", "2" = "abstencion",
                    "3" = "dispensado", "4" = "no_vota")

difieren <- 0L
linea <- function(que, comparados, distintos, detalle = character(0)) {
  difieren <<- difieren + distintos
  cat(sprintf("%-10s %s: %d comparados, %d distintos%s\n", if (distintos == 0) "[ok]" else "[DIFIERE]",
              que, comparados, distintos,
              if (length(detalle) > 0) paste0(" (", paste(utils::head(detalle, 8), collapse = ", "), ")") else ""))
}
campo <- function(lista, nombre) vapply(lista, function(z)
  if (is.null(z[[nombre]])) NA_character_ else as.character(z[[nombre]]), character(1))

# ---- Lo publicado -------------------------------------------------------------
indice <- fromJSON(here::here("docs", "data", "indice_diputados.json"))
fichas <- lapply(indice$id, function(i)
  fromJSON(here::here("docs", "data", "perfiles", paste0(i, ".json")), simplifyVector = FALSE))
names(fichas) <- indice$id
corte <- sub('^CORTE_FECHA <- "([0-9-]+)".*$', "\\1",
             grep("^CORTE_FECHA <- ", readLines(here::here("10_utils", "10_configuracion.R")), value = TRUE))
cat(sprintf("Corte %s, %d fichas.\n\n", corte, nrow(indice)))

# ---- Captura cruda del corte --------------------------------------------------
# El anno del corte sale de su captura. Un anno cerrado, de la primera hecha desde el
# 30 de enero siguiente; si no hay, de la del corte (D67).
crudo <- function(nombre) {
  anios <- seq(ANIO_INICIO, as.integer(substr(corte, 1, 4)))
  bind_rows(lapply(anios, function(a) {
    archivos <- list.files(here::here("20_insumos", "camara"), full.names = TRUE,
                           pattern = sprintf("^[0-9]{8}_%s_%d_tope-inf[.]rds$", nombre, a))
    fecha <- substr(basename(archivos), 1, 8)
    sirve <- fecha == gsub("-", "", corte)
    if (a < max(anios)) {
      definitiva <- sort(fecha[fecha >= paste0(a + 1L, "0130") & fecha <= gsub("-", "", corte)])
      if (length(definitiva) > 0) sirve <- fecha == definitiva[1]
    }
    if (sum(sirve) != 1) stop(sprintf("No hay una captura unica de %s %d para el corte %s.", nombre, a, corte))
    readRDS(archivos[sirve])
  }))
}
votos <- crudo("votos_long"); asistencia <- crudo("asistencia_nominal"); mociones <- crudo("proyectos_long")

# ---- Bloque 1: contra la captura ------------------------------------------------
cat("Contra la captura cruda\n")
contar <- function(ids) as.integer(table(factor(ids, levels = indice$id)))
n <- contar(votos$diputado_id)
linea("votos por persona", nrow(indice), sum(n != indice$n_votaciones), indice$id[n != indice$n_votaciones])
repetidos <- sum(duplicated(votos[c("votacion_id", "diputado_id")]))
linea("votos duplicados", nrow(votos), repetidos)
n <- contar(distinct(mociones, boletin, diputado_id)$diputado_id)
linea("mociones por persona", nrow(indice), sum(n != indice$n_proyectos), indice$id[n != indice$n_proyectos])

periodo  <- filter(asistencia, substr(fecha, 1, 10) >= INICIO_PERIODO)
sesiones <- distinct(periodo, sesion_id, fecha = substr(fecha, 1, 10))
tasa <- vapply(seq_len(nrow(indice)), function(k) {
  p <- indice[k, ]
  s <- sesiones
  if (!is.na(p$asume_el)) s <- s[s$fecha >= p$asume_el, ]
  if (!is.na(p$cesa_el))  s <- s[s$fecha <= p$cesa_el, ]
  sum(periodo$diputado_id == p$id & periodo$tipo_valor == "1" & periodo$sesion_id %in% s$sesion_id) / nrow(s)
}, numeric(1))
mal <- which(!mapply(function(a, b) isTRUE(all.equal(a, b)), tasa, indice$tasa_presencia))
linea("tasa de presencia sobre el tiempo de ejercicio", nrow(indice), length(mal), indice$id[mal])

activos <- unique(c(votos$diputado_id[substr(votos$fecha, 1, 10) >= INICIO_PERIODO], periodo$diputado_id))
fuera <- setdiff(activos, indice$id)
linea("personas con actividad en el periodo y sin ficha", length(activos), length(fuera), fuera)

# ---- Bloque 2: contra la API en vivo --------------------------------------------
if (CON_RED) {
  cat("\nContra la API en vivo\n")
  pedir <- function(ruta) {
    r <- httr::GET(paste0(API, ruta), httr::timeout(60))
    if (httr::status_code(r) != 200) stop(sprintf("HTTP %d en %s", httr::status_code(r), ruta))
    x <- read_xml(httr::content(r, "raw")); xml_ns_strip(x); x
  }
  id_de <- function(nodos) xml_text(xml_find_first(nodos, "./Diputado/Id"))
  publicados <- function(bloque, lista, llave, valor) bind_rows(lapply(indice$id, function(i) {
    w <- fichas[[i]][[bloque]][[lista]]
    if (length(w) > 0) data.frame(id = i, llave = campo(w, llave), valor = campo(w, valor))
  }))
  # Compara una muestra: el servicio entrega id y valor por persona. `ausente` es el
  # valor que publica el portal cuando la fuente no trae a la persona.
  muestra <- function(que, tabla, tamano, leer, ausente = NA_character_) {
    r <- bind_rows(lapply(sample(unique(tabla$llave), tamano), function(k) {
      api <- leer(k)
      full_join(api[api$id %in% indice$id, ], tabla[tabla$llave == k, c("id", "valor")], by = "id") |>
        mutate(k = k, api = coalesce(api, ausente))
    }))
    d <- r[is.na(r$api) | is.na(r$valor) | r$api != r$valor, ]
    linea(que, nrow(r), nrow(d), paste(d$id, d$k, sep = " en "))
  }
  muestra("votos (12 votaciones al azar)", publicados("votaciones", "votos", "votacion_id", "sentido"), 12,
          function(k) {
            n <- xml_find_all(pedir(paste0("WSLegislativo.asmx/retornarVotacionDetalle?prmVotacionId=", k)), "//Voto")
            data.frame(id = id_de(n), api = unname(OPCIONES[xml_attr(xml_find_first(n, "./OpcionVoto"), "Valor")]))
          })
  # A quien no ejercia ese dia la fuente puede listarlo igual; su ficha no la trae (D65).
  muestra("asistencia (4 sesiones al azar)", publicados("asistencia", "sesiones", "sesion_id", "asistencia"), 4,
          function(k) {
            n <- xml_find_all(pedir(paste0("WSSala.asmx/retornarSesionAsistencia?prmSesionId=", k)), "//Asistencia")
            dia <- substr(asistencia$fecha[match(k, asistencia$sesion_id)], 1, 10)
            no_ejercia <- indice$id[(!is.na(indice$asume_el) & indice$asume_el > dia) |
                                      (!is.na(indice$cesa_el) & indice$cesa_el < dia)]
            n <- n[!is.na(id_de(n)) & !id_de(n) %in% no_ejercia]
            t <- xml_attr(xml_find_first(n, "./TipoAsistencia"), "Valor")
            data.frame(id = id_de(n), api = ifelse(is.na(t), "sin_registro", ifelse(t == "1", "asiste", "no_asiste")))
          }, ausente = "sin_registro")
  n <- xml_find_all(pedir("WSDiputado.asmx/retornarDiputadosPeriodoActual"), "//DiputadoPeriodo")
  api <- data.frame(id = id_de(n), distrito = xml_text(xml_find_first(n, "./Distrito/Numero")),
                    partido = vapply(n, function(z) {
                      m <- xml_find_all(z, ".//Militancia")
                      f <- as.Date(substr(xml_text(xml_find_first(m, "./FechaInicio")), 1, 10))
                      xml_text(xml_find_first(m[which.max(f)], "./Partido/Id"))
                    }, character(1)))
  j <- left_join(api, indice, by = "id", suffix = c("_api", ""))
  d <- j$id[is.na(j$nombre) | j$distrito_api != j$distrito | j$partido_api != j$partido]
  linea("integrantes, partido y distrito", nrow(api), length(d), d)
}

cat(sprintf("\n%s\n", if (difieren == 0) "Sin diferencias." else sprintf("%d diferencias.", difieren)))
quit(save = "no", status = if (difieren > 0) 1L else 0L)
