# =============================================================================
# reproductor_barrido_operaciones_no_usadas_camara.R
# -----------------------------------------------------------------------------
# Re-deriva, SIN RED, todas las cifras del barrido de operaciones NO USADAS de la
# API de la Camara (WSDiputado, WSComision, WSLegislativo/periodos-legislaturas y
# el servicio legado wscamaradiputados.asmx), parseando el cache crudo de este
# mismo directorio.
#
# Ejecutar desde la raiz del repositorio:
#   Rscript 20_insumos/exploracion/20260807/reproductor_barrido_operaciones_no_usadas_camara.R
#
# Requiere: xml2, dplyr. Solo lectura. No toca el pipeline.
# =============================================================================

ROOT <- getwd()
if (!dir.exists(file.path(ROOT, "20_insumos", "exploracion", "20260807")))
  stop("Ejecutar desde la raiz del repositorio transparencia_legislativa_chile.", call. = FALSE)
CACHE <- file.path(ROOT, "20_insumos", "exploracion", "20260807")
INT   <- file.path(ROOT, "40_salidas", "intermedios")
suppressWarnings(suppressMessages({library(xml2); library(dplyr)}))

lee <- function(f) { d <- xml2::read_xml(file.path(CACHE, f)); xml2::xml_ns_strip(d); d }
llave <- function(x) { x <- trimws(as.character(x)); x[x == ""] <- NA_character_; x }
tit <- function(x) cat("\n========== ", x, " ==========\n", sep = "")

dp <- readRDS(file.path(INT, "diputados.rds"))
an <- readRDS(file.path(INT, "asistencia_nominal.rds"))
vo <- readRDS(file.path(INT, "votos.rds"))

tit("0. Denominadores locales (intermedios sellados, corte 2026-07-27)")
cat("diputados.rds filas:", nrow(dp), "| ids unicos:", length(unique(dp$diputado_id)), "\n")
cat("asistencia_nominal.rds filas:", nrow(an), "| sesiones distintas:", length(unique(an$sesion_id)),
    "| sesiones en_periodo_vigente:", length(unique(an$sesion_id[an$en_periodo_vigente])), "\n")
cat("votos.rds filas:", nrow(vo), "| votaciones distintas:", length(unique(vo$votacion_id)),
    "| votaciones sin boletin:", sum(is.na(tapply(vo$boletin, vo$votacion_id, function(x) x[1]))), "\n")

# ---------------------------------------------------------------- WSDiputado --
tit("1. WSDiputado")
d <- lee("camara_WSDiputado_retornarDiputados.xml")
im <- llave(xml2::xml_text(xml2::xml_find_all(d, "/DiputadosColeccion/Diputado/Id")))
cat("retornarDiputados: n Diputado =", length(im), "| ids unicos =", length(unique(im)), "\n")
cat("  del padron vigente (", nrow(dp), ") presentes:", sum(dp$diputado_id %in% im), "\n")
cat("  con FechaNacimiento:", length(xml2::xml_find_all(d, "/DiputadosColeccion/Diputado/FechaNacimiento")),
    "| con Sexo:", length(xml2::xml_find_all(d, "/DiputadosColeccion/Diputado/Sexo")),
    "| nodos Militancia:", length(xml2::xml_find_all(d, "//Militancias/Militancia")), "\n")
rut <- xml2::xml_text(xml2::xml_find_all(d, "/DiputadosColeccion/Diputado/RUT"))
cat("  RUT no vacio:", sum(nzchar(trimws(rut))), "de", length(rut), "\n")

for (p in c("11", "10", "9")) {
  f <- sprintf("camara_WSDiputado_retornarDiputadosXPeriodo_%s.xml", p)
  if (!file.exists(file.path(CACHE, f))) next
  dd <- lee(f); ids <- llave(xml2::xml_text(xml2::xml_find_all(dd, "//Diputado/Id")))
  cat(sprintf("retornarDiputadosXPeriodo(%s): n DiputadoPeriodo = %d | del padron vigente presentes: %d\n",
              p, length(xml2::xml_find_all(dd, "//DiputadoPeriodo")), sum(dp$diputado_id %in% ids)))
}
for (f in list.files(CACHE, "^camara_WSDiputado_retornarDiputado_[0-9]+\\.xml$")) {
  dd <- lee(f)
  cat(sprintf("retornarDiputado %s: Id=%s | hijos=%d | Militancias=%d | RUT vacio=%s\n", f,
              xml2::xml_text(xml2::xml_find_first(dd, "/Diputado/Id")),
              length(xml2::xml_children(dd)),
              length(xml2::xml_find_all(dd, "//Militancias/Militancia")),
              !nzchar(trimws(xml2::xml_text(xml2::xml_find_first(dd, "/Diputado/RUT"))))))
}

# ---------------------------------------------------------------- WSComision --
tit("2. WSComision")
cv <- lee("camara_WSComision_retornarComisionesVigentes.xml")
cat("retornarComisionesVigentes: n Comision =", length(xml2::xml_find_all(cv, "//Comision")),
    "| ids =", paste(xml2::xml_text(xml2::xml_find_all(cv, "//Comision/Id")), collapse = ","), "\n")
for (p in c("11", "10")) {
  f <- sprintf("camara_WSComision_retornarComisionesXPeriodo_%s.xml", p)
  if (!file.exists(file.path(CACHE, f))) next
  dd <- lee(f); tipo <- xml2::xml_text(xml2::xml_find_all(dd, "//Comision/Tipo"))
  cat(sprintf("retornarComisionesXPeriodo(%s): n Comision = %d | tipos: %s\n", p,
              length(xml2::xml_find_all(dd, "//Comision")),
              paste(names(table(tipo)), table(tipo), sep = "=", collapse = " | ")))
}
cat("md5 identico entre Vigentes y XPeriodo(11):",
    identical(unname(tools::md5sum(file.path(CACHE, "camara_WSComision_retornarComisionesVigentes.xml"))),
              unname(tools::md5sum(file.path(CACHE, "camara_WSComision_retornarComisionesXPeriodo_11.xml")))), "\n")

d10 <- lee("camara_WSComision_retornarComisionesXPeriodo_10.xml")
pres <- llave(xml2::xml_text(xml2::xml_find_all(d10, "//Comision/Presidente/Id")))
cat("periodo 10: comisiones con nodo Presidente/Id =", length(pres),
    "| presidentes distintos =", length(unique(pres)),
    "| empalman con padron vigente:", sum(unique(pres) %in% dp$diputado_id), "\n")

for (f in list.files(CACHE, "^camara_WSComision_retornarComision_[0-9]+\\.xml$")) {
  dd <- lee(f)
  cat(sprintf("retornarComision %s: Integrantes=%d | IntegrantesHistorico=%d | PresidentesHistorico=%d\n", f,
              length(xml2::xml_find_all(dd, "/Comision/Integrantes/DiputadoIntegrante")),
              length(xml2::xml_find_all(dd, "/Comision/IntegrantesHistorico/DiputadoIntegrante")),
              length(xml2::xml_find_all(dd, "/Comision/PresidentesHistorico/DiputadoIntegrante"))))
}

tit("2b. retornarSesionesXComisionYAnno: cobertura temporal y asistencia nominal de comision")
res <- list()
for (f in list.files(CACHE, "^camara_WSComision_retornarSesionesXComisionYAnno_.*\\.xml$")) {
  dd <- lee(f)
  s   <- xml2::xml_find_all(dd, "//SesionComision")
  fe  <- substr(xml2::xml_text(xml2::xml_find_all(dd, "//SesionComision/FechaInicio")), 1, 10)
  dip <- llave(xml2::xml_text(xml2::xml_find_all(dd, "//SesionComision/Asistencia/Asistencia/Diputado/Id")))
  res[[f]] <- data.frame(archivo = f, n_sesiones = length(s), n_filas_asistencia = length(dip),
    n_diputados = length(unique(dip)), empalman_padron = sum(unique(dip) %in% dp$diputado_id),
    ultima_fecha = if (length(fe)) max(fe) else NA_character_,
    posteriores_2026_03_11 = sum(fe >= "2026-03-11"),
    n_justificaciones = length(xml2::xml_find_all(dd, "//Asistencia/Justificacion")),
    stringsAsFactors = FALSE)
}
tabc <- dplyr::bind_rows(res); print(tabc, row.names = FALSE)
cat("\nTOTAL sesiones de comision cacheadas:", sum(tabc$n_sesiones),
    "| filas de asistencia nominal de comision:", sum(tabc$n_filas_asistencia),
    "| sesiones posteriores a la instalacion del periodo 11 (2026-03-11):",
    sum(tabc$posteriores_2026_03_11), "\n")

cat("\ncatalogo de Justificacion observado en sesiones de comision (Valor / Nombre / Rebajas):\n")
ju <- do.call(rbind, lapply(list.files(CACHE, "^camara_WSComision_retornarSesionesXComisionYAnno_.*\\.xml$"),
  function(f) { dd <- lee(f); j <- xml2::xml_find_all(dd, "//Asistencia/Justificacion")
    if (!length(j)) return(NULL)
    data.frame(valor = xml2::xml_attr(j, "Valor"),
               nombre = xml2::xml_text(xml2::xml_find_first(j, "./Nombre")),
               rebaja_asistencia = xml2::xml_text(xml2::xml_find_first(j, "./RebajaAsistencia")),
               rebaja_quorum = xml2::xml_text(xml2::xml_find_first(j, "./RebajaQuorum")),
               stringsAsFactors = FALSE) }))
print(unique(ju[order(as.integer(ju$valor)), ]), row.names = FALSE)

# ------------------------------------------------- WSLegislativo: periodos ----
tit("3. WSLegislativo (periodos y legislaturas) vs servicio legado")
md <- lee("p58_periodos_legislativos.xml"); lg <- lee("camara_legado_getPeriodosLegislativos.xml")
imd <- xml2::xml_text(xml2::xml_find_all(md, "//PeriodoLegislativo/Id"))
ilg <- xml2::xml_text(xml2::xml_find_all(lg, "//PeriodoLegislativo/ID"))
cat("retornarPeriodosLegislativos: n =", length(imd), "| ids:", paste(sort(as.integer(imd)), collapse = ","), "\n")
cat("legado getPeriodosLegislativos: n =", length(ilg), "| ids:", paste(sort(as.integer(ilg)), collapse = ","), "\n")
cat("en el moderno y NO en el legado:", paste(sort(as.integer(setdiff(imd, ilg))), collapse = ","), "\n")
lmd <- lee("p58_legislaturas.xml"); llg <- lee("camara_legado_getLegislaturas.xml")
cat("retornarLegislaturas n =", length(xml2::xml_find_all(lmd, "//Legislatura")),
    "| legado getLegislaturas n =", length(xml2::xml_find_all(llg, "//Legislatura")),
    "| mismos ids:", identical(sort(xml2::xml_text(xml2::xml_find_all(lmd, "//Legislatura/Id"))),
                               sort(xml2::xml_text(xml2::xml_find_all(llg, "//Legislatura/ID")))), "\n")
tm <- xml2::xml_find_all(lmd, "//Legislatura/Tipo"); tl <- xml2::xml_find_all(llg, "//Legislatura/Tipo")
cat("Tipo moderno:", paste(names(table(paste0(xml2::xml_attr(tm, "Valor"), "=", xml2::xml_text(tm)))),
                           table(paste0(xml2::xml_attr(tm, "Valor"), "=", xml2::xml_text(tm))), sep = ":", collapse = " | "), "\n")
cat("Tipo legado :", paste(names(table(paste0(xml2::xml_attr(tl, "Codigo"), "=", xml2::xml_text(tl)))),
                           table(paste0(xml2::xml_attr(tl, "Codigo"), "=", xml2::xml_text(tl))), sep = ":", collapse = " | "), "\n")

# ------------------------------------------------------------------ legado ----
tit("4. Servicio legado wscamaradiputados.asmx")
dl <- lee("camara_legado_getDiputados.xml"); dv <- lee("camara_legado_getDiputados_Vigentes.xml")
il <- llave(xml2::xml_text(xml2::xml_find_all(dl, "/Diputados/Diputado/DIPID")))
iv <- llave(xml2::xml_text(xml2::xml_find_all(dv, "/Diputados/Diputado/DIPID")))
cat("getDiputados n =", length(il), "| getDiputados_Vigentes n =", length(iv), "\n")
cat("getDiputados_Vigentes == diputados.rds (conjunto ordenado):", identical(sort(iv), sort(dp$diputado_id)),
    "| interseccion:", sum(iv %in% dp$diputado_id), "de", nrow(dp), "\n")
cat("en retornarDiputados y NO en getDiputados:", paste(setdiff(im, il), collapse = ","), "\n")
cat("Militancias_Periodos con hijos en getDiputados_Vigentes:",
    sum(vapply(xml2::xml_find_all(dv, "//Militancias_Periodos"),
               function(n) length(xml2::xml_children(n)) > 0, logical(1))), "de", length(iv), "\n")
pa <- lee("camara_legado_getPeriodoLegislativoActual.xml")
cat("getPeriodoLegislativoActual: hijos =", length(xml2::xml_children(pa)),
    "| xsi:nil =", xml2::xml_attr(pa, "nil"), "\n")
dpp <- lee("camara_legado_getDiputados_Periodo_11.xml")
cat("getDiputados_Periodo(11): n Diputado =", length(xml2::xml_find_all(dpp, "//Diputado")), "\n")

tit("4b. Sesiones: legado getSesiones(58) vs WSSala retornarSesionesXLegislatura(58) vs asistencia_nominal.rds")
gs <- lee("camara_legado_getSesiones_58.xml"); ws <- lee("p58_sesiones_x_legislatura_58.xml")
a <- llave(xml2::xml_text(xml2::xml_find_all(ws, "//Sesion/Id")))
b <- llave(xml2::xml_text(xml2::xml_find_all(gs, "//Sesion/ID")))
cat("WSSala n =", length(a), "| legado n =", length(b), "| conjuntos identicos:", identical(sort(a), sort(b)), "\n")
s <- xml2::xml_find_all(gs, "//Sesion")
tab <- data.frame(id = xml2::xml_text(xml2::xml_find_first(s, "./ID")),
                  fecha = substr(xml2::xml_text(xml2::xml_find_first(s, "./Fecha")), 1, 10),
                  estado = xml2::xml_text(xml2::xml_find_first(s, "./Estado")), stringsAsFactors = FALSE)
tab$en_asistencia <- tab$id %in% unique(an$sesion_id)
print(table(tab$estado, tab$en_asistencia, dnn = c("Estado", "en asistencia_nominal.rds")))
cat("las que faltan:\n"); print(tab[!tab$en_asistencia, ], row.names = FALSE)

tit("4c. getVotacion_Detalle: recupera o no el boletin ausente")
arch <- list.files(CACHE, "^camara_legado_getVotacion_Detalle_[0-9]+\\.xml$")
vv <- vo |> distinct(votacion_id, boletin)
r <- do.call(rbind, lapply(arch, function(f) {
  id <- gsub("^camara_legado_getVotacion_Detalle_|\\.xml$", "", f); dd <- lee(f)
  data.frame(votacion_id = id, hijos = length(xml2::xml_children(dd)),
    boletin_legado = { x <- trimws(xml2::xml_text(xml2::xml_find_first(dd, "/Votacion/Boletin")))
                       if (length(x) == 0 || is.na(x) || x == "") NA_character_ else x },
    tramite = { x <- trimws(xml2::xml_text(xml2::xml_find_first(dd, "/Votacion/Tramite")))
                if (length(x) == 0 || is.na(x) || x == "") NA_character_ else x },
    stringsAsFactors = FALSE) }))
r <- dplyr::left_join(r, vv, by = "votacion_id")
r$grupo <- ifelse(is.na(r$boletin), "SIN boletin en votos.rds", "CON boletin en votos.rds")
print(r |> count(grupo, respuesta_vacia = hijos == 0, recupera_boletin = !is.na(boletin_legado),
                 trae_tramite = !is.na(tramite)), row.names = FALSE)
cat("coincidencia boletin legado == boletin votos.rds (solo grupo CON):",
    sum(r$boletin_legado == r$boletin, na.rm = TRUE), "de", sum(!is.na(r$boletin)), "\n")

tit("5. Campos: legado getVotacion_Detalle vs moderno retornarVotacionDetalle (votacion 89303)")
hl <- xml2::xml_name(xml2::xml_children(lee("camara_legado_getVotacion_Detalle_89303.xml")))
hm <- xml2::xml_name(xml2::xml_children(lee("camara_WSLegislativo_retornarVotacionDetalle_89303.xml")))
cat("legado (", length(hl), "):", paste(hl, collapse = ","), "\n")
cat("moderno(", length(hm), "):", paste(hm, collapse = ","), "\n")
cat("SOLO en el legado:", paste(setdiff(hl, hm), collapse = ","), "\n")
cat("SOLO en el moderno:", paste(setdiff(hm, hl), collapse = ","), "\n")
cat("votos nominales: legado =", length(xml2::xml_find_all(lee("camara_legado_getVotacion_Detalle_89303.xml"), "//Voto")),
    "| moderno =", length(xml2::xml_find_all(lee("camara_WSLegislativo_retornarVotacionDetalle_89303.xml"), "//Voto")), "\n")

tit("6. Operaciones que devolvieron vacio o error")
cat("getSesionBoletinXML(4777) bytes:",
    file.info(file.path(CACHE, "camara_legado_getSesionBoletinXML_4777.raw.txt"))$size,
    "| (4736) bytes:",
    file.info(file.path(CACHE, "camara_legado_getSesionBoletinXML_4736.raw.txt"))$size, "\n")
cat("retornarProyectosLeyxNumeroLey sin parametro: HTTP 500 (no quedo cache; ver informe)\n")
