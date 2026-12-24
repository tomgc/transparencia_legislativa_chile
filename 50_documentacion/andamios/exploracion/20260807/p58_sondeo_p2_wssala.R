# =============================================================================
# p58_sondeo_p2_wssala.R
# -----------------------------------------------------------------------------
# Reproductor del sondeo de la sesion 16 (encargo 50, ramas A y B del agente P2):
#   (A) veredicto sobre P2: semantica de RebajaAsistencia / RebajaQuorum.
#   (B) operaciones de WSSala.asmx que el pipeline NO usa.
#
# SOLO LECTURA sobre el proyecto. Escribe unicamente en este mismo directorio.
# Cortesia con la fuente: Sys.sleep(0.3) entre llamadas y guardas file.exists()
# para no re-descargar lo ya cacheado. Ejecutar desde la raiz del repositorio:
#   Rscript 20_insumos/exploracion/20260807/p58_sondeo_p2_wssala.R
# =============================================================================

ROOT  <- rprojroot::find_root(rprojroot::has_file(".here"))
source(file.path(ROOT, "10_utils", "10_utils.R"))
source(file.path(ROOT, "10_utils", "10_configuracion.R"))
suppressMessages(library(dplyr))

CACHE <- file.path(ROOT, "20_insumos", "exploracion", "20260807")
fs::dir_create(CACHE)
BASE  <- "https://opendata.camara.cl/camaradiputados/WServices/"
UA    <- httr::user_agent("transparencia_legislativa_chile (R; datos publicos Camara)")

bajar <- function(url, destino) {
  if (file.exists(file.path(CACHE, destino))) {
    cat(sprintf("(cache) %s\n", destino)); return(invisible(TRUE))
  }
  r <- tryCatch(httr::GET(url, httr::timeout(90), UA), error = function(e) e)
  Sys.sleep(0.3)
  if (inherits(r, "error")) { cat(sprintf("FALLO %s: %s\n", url, conditionMessage(r))); return(invisible(FALSE)) }
  writeBin(httr::content(r, "raw"), file.path(CACHE, destino))
  cat(sprintf("OK http=%s bytes=%d %s -> %s\n", httr::status_code(r),
              length(httr::content(r, "raw")), url, destino)); invisible(TRUE)
}
bajar_op <- function(op, params = list(), destino) {
  if (file.exists(file.path(CACHE, destino))) {
    cat(sprintf("(cache) %s\n", destino)); return(invisible(TRUE))
  }
  r <- tryCatch(httr::GET(paste0(BASE, op), query = params, httr::timeout(90), UA),
                error = function(e) e)
  Sys.sleep(0.3)
  pstr <- if (length(params)) paste(sprintf("%s=%s", names(params), unlist(params)), collapse = "&") else "(sin parametros)"
  if (inherits(r, "error")) { cat(sprintf("FALLO %s ? %s: %s\n", op, pstr, conditionMessage(r))); return(invisible(FALSE)) }
  writeBin(httr::content(r, "raw"), file.path(CACHE, destino))
  cat(sprintf("OK http=%s bytes=%d %s ? %s -> %s\n", httr::status_code(r),
              length(httr::content(r, "raw")), op, pstr, destino)); invisible(TRUE)
}
leer <- function(destino) { d <- xml2::read_xml(file.path(CACHE, destino)); xml2::xml_ns_strip(d); d }

# ---- 1. Descriptores de los cuatro servicios --------------------------------
for (s in c("WSSala", "WSComunes", "WSLegislativo", "WSDiputado")) {
  bajar(paste0(BASE, s, ".asmx"),      sprintf("p58_%s_listado.html", tolower(s)))
  bajar(paste0(BASE, s, ".asmx?WSDL"), sprintf("p58_%s.wsdl.xml",     tolower(s)))
}

# ---- 2. Catalogos sin parametros (candidatos a documentar tipos) ------------
bajar_op("WSLegislativo.asmx/retornarTramitesConstitucionales", list(), "p58_tramites_constitucionales.xml")
bajar_op("WSLegislativo.asmx/retornarTramitesReglamentarios",   list(), "p58_tramites_reglamentarios.xml")
bajar_op("WSLegislativo.asmx/retornarLegislaturas",             list(), "p58_legislaturas.xml")
bajar_op("WSLegislativo.asmx/retornarLegislaturaActual",        list(), "p58_legislatura_actual.xml")
bajar_op("WSLegislativo.asmx/retornarPeriodosLegislativos",     list(), "p58_periodos_legislativos.xml")

# ---- 3. Sesiones: por anno (EN USO) y por legislatura (NO USADA) -------------
bajar_op("WSSala.asmx/retornarSesionesXAnno", list(prmAnno = ANIO_PROCESO),
         sprintf("p58_sesiones_x_anno_%d.xml", ANIO_PROCESO))
# ids de legislatura REALES, tomados de retornarLegislaturas / retornarLegislaturaActual
id_leg_actual <- como_llave(texto_nodo(xml2::xml_root(leer("p58_legislatura_actual.xml")), "./Id"))
dl <- leer("p58_legislaturas.xml")
ids_leg <- como_llave(vapply(xml2::xml_find_all(dl, "//Legislatura"),
                             function(x) texto_nodo(x, "./Id"), character(1)))
id_leg_previa <- ids_leg[which(ids_leg == id_leg_actual) - 1L]
for (li in c(id_leg_actual, id_leg_previa))
  bajar_op("WSSala.asmx/retornarSesionesXLegislatura", list(prmLegislaturaId = li),
           sprintf("p58_sesiones_x_legislatura_%s.xml", li))

# ---- 4. Asistencia cruda: sesiones REALES con cobertura maxima de codigos ----
# Los sesion_id salen del intermedio del pipeline; NINGUNO se fabrica.
nom <- leer_sellado(ruta_salidas("intermedios", "asistencia_nominal.rds"))$objeto
j   <- nom |> filter(!is.na(justificacion_codigo))
por_ses <- lapply(split(j$justificacion_codigo, j$sesion_id), function(x) sort(unique(x)))
elegidas <- character(0); pend <- sort(unique(j$justificacion_codigo))
while (length(pend) > 0 && length(elegidas) < 5) {
  gan  <- vapply(por_ses, function(cs) length(intersect(cs, pend)), integer(1))
  if (max(gan) == 0) break
  best <- names(gan)[which.max(gan)]
  elegidas <- c(elegidas, best); pend <- setdiff(pend, por_ses[[best]]); por_ses[[best]] <- character(0)
}
for (sid in elegidas)
  bajar_op("WSSala.asmx/retornarSesionAsistencia", list(prmSesionId = sid),
           sprintf("p58_sesion_asistencia_%s.xml", sid))

# Cobertura: una sesion CITADA (no celebrada) y una sesion de la legislatura previa.
d26 <- leer(sprintf("p58_sesiones_x_anno_%d.xml", ANIO_PROCESO))
s26 <- xml2::xml_find_all(d26, "//Sesion")
est <- vapply(s26, function(x) texto_nodo(x, "./Estado"), character(1))
ids26 <- como_llave(vapply(s26, function(x) texto_nodo(x, "./Id"), character(1)))
id_citada <- ids26[est == "Citada"][1]
if (!is.na(id_citada))
  bajar_op("WSSala.asmx/retornarSesionAsistencia", list(prmSesionId = id_citada),
           sprintf("p58_sesion_asistencia_citada_%s.xml", id_citada))
dprev <- leer(sprintf("p58_sesiones_x_legislatura_%s.xml", id_leg_previa))
sprev <- xml2::xml_find_all(dprev, "//Sesion")
id_prev <- como_llave(texto_nodo(sprev[[1]], "./Id"))
bajar_op("WSSala.asmx/retornarSesionAsistencia", list(prmSesionId = id_prev),
         sprintf("p58_sesion_asistencia_2025_%s.xml", id_prev))

# ---- 5. Recuentos que sostienen el veredicto de P2 ---------------------------
cat("\n===== P2: dominio conjunto de las dos rebajas =====\n")
fs6 <- setdiff(sort(list.files(CACHE, pattern = "^p58_sesion_asistencia.*[.]xml$")),
               sprintf("p58_sesion_asistencia_citada_%s.xml", id_citada))
cr <- bind_rows(lapply(fs6, function(f) {
  d <- leer(f); a <- xml2::xml_find_all(d, "//Asistencia")
  tibble(archivo = f,
         cod = como_llave(vapply(a, function(x) attr_nodo(x, "./Justificacion", "Valor"), character(1))),
         glosa = vapply(a, function(x) texto_nodo(x, "./Justificacion/Nombre"), character(1)),
         ra = vapply(a, function(x) texto_nodo(x, "./Justificacion/RebajaAsistencia"), character(1)),
         rq = vapply(a, function(x) texto_nodo(x, "./Justificacion/RebajaQuorum"), character(1)))
}))
crj <- cr |> filter(!is.na(cod))
cat(sprintf("filas de asistencia bajadas: %d en %d respuestas celebradas; con Justificacion: %d\n",
            nrow(cr), length(fs6), nrow(crj)))
print(as.data.frame(crj |> count(cod, glosa, ra, rq, name = "n") |> arrange(as.integer(cod))), right = FALSE)
cat(sprintf("combinaciones (cod,ra,rq) distintas=%d ; codigos distintos=%d ; cod determina ambas rebajas: %s\n",
            nrow(distinct(crj, cod, ra, rq)), n_distinct(crj$cod),
            nrow(distinct(crj, cod, ra, rq)) == n_distinct(crj$cod)))

cat("\n===== WSDL: documentacion y enumeraciones (0 = la fuente no documenta) =====\n")
for (s in c("wssala", "wslegislativo", "wsdiputado")) {
  d <- leer(sprintf("p58_%s.wsdl.xml", s))
  cat(sprintf("%-14s documentation=%d simpleType=%d enumeration=%d operaciones=%d\n", s,
      length(xml2::xml_find_all(d, "//*[local-name()='documentation']")),
      length(xml2::xml_find_all(d, "//*[local-name()='simpleType']")),
      length(xml2::xml_find_all(d, "//*[local-name()='enumeration']")),
      length(unique(xml2::xml_attr(
        xml2::xml_find_all(d, "//*[local-name()='portType']/*[local-name()='operation']"), "name")))))
}

cat("\n===== B: retornarSesionesXLegislatura vs el universo del pipeline =====\n")
amb <- leer_sellado(ruta_salidas("intermedios", "asistencia_ambitos.rds"))
corte <- amb$sello$corte_fecha
d_act <- leer(sprintf("p58_sesiones_x_legislatura_%s.xml", id_leg_actual))
sa <- xml2::xml_find_all(d_act, "//Sesion")
t_act <- tibble(id = como_llave(vapply(sa, function(x) texto_nodo(x, "./Id"), character(1))),
                fecha = substr(vapply(sa, function(x) texto_nodo(x, "./FechaInicio"), character(1)), 1, 10),
                estado = vapply(sa, function(x) texto_nodo(x, "./Estado"), character(1)))
pv_api <- sort(t_act$id[t_act$estado == "Celebrada" & t_act$fecha <= corte])
pv_pip <- sort(unique(nom$sesion_id[nom$en_periodo_vigente]))
cat(sprintf("periodo_vigente del pipeline: %d sesiones ; legislatura %s celebradas<=%s: %d ; conjuntos identicos: %s\n",
            length(pv_pip), id_leg_actual, corte, length(pv_api), identical(pv_pip, pv_api)))
