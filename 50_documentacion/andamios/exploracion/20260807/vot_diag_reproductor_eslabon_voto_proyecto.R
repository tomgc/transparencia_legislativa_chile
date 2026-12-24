# =============================================================================
# vot_diag_reproductor_eslabon_voto_proyecto.R
# -----------------------------------------------------------------------------
# Reproduce el diagnostico del eslabon voto -> proyecto (auditoria de fuentes,
# 2026-08-07). SOLO LECTURA sobre el proyecto: no escribe nada fuera de
# 20_insumos/exploracion/20260807/.
#
# NOTA: 20_insumos/exploracion/ esta en .gitignore, asi que los XML crudos que
# este script deja NO viajan al repositorio publico. La reproducibilidad la da
# este script, no los bytes. Verificado el 2026-08-07: los 510 archivos
# vot_diag_*.xml no contienen ningun nodo RUT/RUTDV/Email/Fono/FechaNacimiento.
#
# Pregunta: el 31% de votaciones sin boletin, es un fallo del regex del 34 o
# son votaciones sobre instrumentos que no tienen boletin de proyecto de ley?
# =============================================================================

ROOT <- rprojroot::find_root(rprojroot::has_file(".here"))
source(file.path(ROOT, "10_utils", "10_utils.R"))
source(file.path(ROOT, "10_utils", "10_configuracion.R"))
library(dplyr)

CACHE <- file.path(ROOT, "20_insumos", "exploracion", "20260807")
BASE  <- "https://opendata.camara.cl/camaradiputados/WServices/"
fs::dir_create(CACHE)

# Cortesia con la API publica: 0.3 s entre llamadas, y cache-first (si el
# archivo ya existe no se vuelve a pedir).
get_crudo <- function(operacion, parametros, archivo) {
  destino <- file.path(CACHE, archivo)
  if (!file.exists(destino)) {
    r <- httr::GET(paste0(BASE, operacion), query = parametros, httr::timeout(90),
                   httr::user_agent("transparencia_legislativa_chile (R; auditoria fuentes)"))
    Sys.sleep(0.3)
    if (httr::status_code(r) != 200) return(NULL)
    writeBin(httr::content(r, "raw"), destino)
  }
  d <- tryCatch(xml2::read_xml(destino), error = function(e) NULL)
  if (!is.null(d)) xml2::xml_ns_strip(d)
  d
}

# ---- 1. El regex del 34, tal cual ------------------------------------------
RX <- "[0-9]{3,6}-[0-9]{1,2}"   # 30_procesamiento/34_extraer_votaciones.R:27

votos <- readRDS(file.path(ROOT, "40_salidas/intermedios/votos.rds"))
vt <- votos |> distinct(votacion_id, boletin, descripcion, fecha, resultado, tipo)

# Biyeccion tipo <-> boletin en el corte sellado
print(table(tipo = vt$tipo, tiene_boletin = !is.na(vt$boletin)))

# El regex no falla nunca donde hay algo que capturar
stopifnot(sum(regexpr(RX, vt$descripcion) > 0) == sum(vt$tipo == "Proyecto de Ley"))

# ---- 2. El listado anual crudo no trae vinculo a proyecto -------------------
doc <- get_crudo("WSLegislativo.asmx/retornarVotacionesXAnno", list(prmAnno = 2026L),
                 "vot_diag_votacionesXAnno_2026.xml")
print(sort(table(xml2::xml_name(xml2::xml_find_all(doc, "//*")))))
# -> 12 nombres de elemento, ninguno es un id de proyecto ni un boletin.

# ---- 3. El detalle tampoco (12 ids REALES sin boletin) ---------------------
ids_sin <- head(vt$votacion_id[is.na(vt$boletin)], 12)
elems <- unique(unlist(lapply(ids_sin, function(vid) {
  d <- get_crudo("WSLegislativo.asmx/retornarVotacionDetalle", list(prmVotacionId = vid),
                 sprintf("vot_diag_detalle_sinbol_%s.xml", vid))
  if (is.null(d)) NULL else xml2::xml_name(xml2::xml_find_all(d, "//*"))
})))
print(sort(elems))
# -> mismo set de elementos que una votacion CON boletin. Sin vinculo.

# ---- 4. Via inversa: retornarVotacionesXProyectoLey sobre boletines REALES --
pd  <- readRDS(file.path(ROOT, "40_salidas/intermedios/proyectos_detalle.rds"))
bol <- sort(unique(pd$boletin))                     # 381 boletines reales
inv <- lapply(bol, function(b) {
  d <- get_crudo("WSLegislativo.asmx/retornarVotacionesXProyectoLey",
                 list(prmNumeroBoletin = b),
                 sprintf("vot_diag_vxpl_%s.xml", gsub("-", "_", b)))
  if (is.null(d)) return(NULL)
  # OJO: el nodo se llama VotacionProyectoLey, NO Votacion.
  vs <- xml2::xml_find_all(d, "//Votaciones/VotacionProyectoLey")
  if (length(vs) == 0) return(NULL)
  tibble(boletin = b,
         votacion_id = como_llave(vapply(vs, function(v) texto_nodo(v, "./Id"), character(1))),
         fecha = substr(vapply(vs, function(v) texto_nodo(v, "./Fecha") %||% NA_character_,
                               character(1)), 1, 10),
         tipo  = vapply(vs, function(v) texto_nodo(v, "./Tipo") %||% NA_character_, character(1)))
}) |> bind_rows()

ids_inv <- unique(inv$votacion_id)
set_con <- vt$votacion_id[!is.na(vt$boletin)]   # 546
set_sin <- vt$votacion_id[is.na(vt$boletin)]    # 245

cat("devueltos por la via inversa:", length(ids_inv), "\n")
cat("de las 546 CON boletin, reconfirmadas:", sum(set_con %in% ids_inv), "de 546\n")
cat("de las 245 SIN boletin, recuperadas :", sum(set_sin %in% ids_inv), "de 245\n")
cat("todas las devueltas son tipo=Proyecto de Ley:",
    all(inv$tipo == "Proyecto de Ley"), "\n")

# Concordancia de la llave: el boletin autoritativo == el que saco el regex
comp <- inv |> select(boletin_inverso = boletin, votacion_id) |>
  inner_join(vt |> select(votacion_id, boletin_regex = boletin), by = "votacion_id")
cat("boletin inverso == boletin del regex:",
    sum(comp$boletin_inverso == comp$boletin_regex), "de", nrow(comp), "\n")

# ---- 5. retornarProyectoLey trae el MISMO nodo <Votaciones> ----------------
# (el pipeline ya llama esta operacion en 36_extraer_detalle_proyectos.R y
#  descarta el nodo: parsear_contenido_proyecto() solo lee Nombre,
#  TipoIniciativa y Materias.)
bol_votados <- sort(unique(na.omit(vt$boletin)))    # 115
pl <- lapply(bol_votados, function(b) {
  d <- get_crudo("WSLegislativo.asmx/retornarProyectoLey", list(prmNumeroBoletin = b),
                 sprintf("vot_diag_proyectoley_%s.xml", gsub("-", "_", b)))
  if (is.null(d)) return(NULL)
  vs <- xml2::xml_find_all(d, "//Votaciones/VotacionProyectoLey")
  if (length(vs) == 0) return(NULL)
  tibble(boletin = b,
         votacion_id = como_llave(vapply(vs, function(v) texto_nodo(v, "./Id"), character(1))))
}) |> bind_rows()

cat("retornarProyectoLey vs retornarVotacionesXProyectoLey: diferencia simetrica =",
    length(setdiff(pl$votacion_id, ids_inv)) + length(setdiff(ids_inv, pl$votacion_id)), "\n")
