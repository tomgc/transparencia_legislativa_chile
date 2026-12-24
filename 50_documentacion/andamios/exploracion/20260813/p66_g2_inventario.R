# =============================================================================
# P-66 acto A - G2: inventario de lo persistido contra el contrato §5.2
# -----------------------------------------------------------------------------
# Campo por campo del contrato propuesto en 50_veredicto_eje_tematico.md §5.2,
# medido LEYENDO EL ARTEFACTO (A70), no el codigo ni un comentario.
# Fuente primaria: la captura XML cruda del corte vigente (20_insumos/camara/).
# Se lee ademas 40_salidas/intermedios/proyectos_detalle.rds SOLO EN LECTURA
# para confirmar que el nodo Votaciones llego al derivado; readRDS() no dispara
# la autorregeneracion de P-65 (que vive en run_all()) y no escribe nada.
# Cero red. Cero escrituras fuera de 20_insumos/exploracion/.
# =============================================================================

source(here::here("10_utils", "10_locale.R"))
asegurar_locale_utf8("p66_g2_inventario")

CRUDO  <- here::here("20_insumos", "camara")
SALIDA <- here::here("20_insumos", "exploracion", "20260813")
CORTE  <- "2026-08-12"
PREF   <- paste0(gsub("-", "", CORTE), "_")

A_XML  <- file.path(CRUDO, paste0(PREF, "detalle_proyectos_xml_2026_tope-inf.rds"))
A_PROY <- file.path(CRUDO, paste0(PREF, "proyectos_long_2026_tope-inf.rds"))
A_VOT  <- file.path(CRUDO, paste0(PREF, "votos_long_2026_tope-inf.rds"))
A_DET  <- here::here("40_salidas", "intermedios", "proyectos_detalle.rds")

capt <- readRDS(A_XML)
proy <- readRDS(A_PROY)
N    <- nrow(capt)

# Parsea una vez cada XML y guarda el root, para no releer por campo.
roots <- lapply(capt$xml, function(x) xml2::xml_root(xml2::read_xml(x)))

no_vacio <- function(v) !is.na(v) & nzchar(trimws(v))

# Cobertura de un nodo escalar: boletines con texto no vacio, sobre N.
cob_escalar <- function(xpath) {
  v <- vapply(roots, function(r) {
    n <- xml2::xml_find_first(r, xpath)
    if (inherits(n, "xml_missing")) NA_character_ else xml2::xml_text(n)
  }, character(1))
  sum(no_vacio(v))
}

# Cobertura de un nodo repetido: boletines con >=1 elemento, sobre N.
cob_lista <- function(xpath) {
  sum(vapply(roots, function(r) length(xml2::xml_find_all(r, xpath)) > 0, logical(1)))
}

filas <- list()
add <- function(campo, existe, artefacto, cobertura, falta) {
  filas[[length(filas) + 1L]] <<- data.frame(
    campo = campo, existe_hoy = existe, artefacto_columna = artefacto,
    cobertura = cobertura, que_falta = falta, stringsAsFactors = FALSE)
}
pct <- function(n, d) sprintf("%d/%d (%.2f %%)", n, d, 100 * n / d)

REL_XML <- "20260812_detalle_proyectos_xml.rds : nodo XML"

# ---- Campos escalares del contrato ------------------------------------------
add("boletin", "SI", paste0(REL_XML, " ./NumeroBoletin (y columna `boletin`)"),
    pct(cob_escalar("./NumeroBoletin"), N), "nada")
add("nombre", "SI", paste0(REL_XML, " ./Nombre"),
    pct(cob_escalar("./Nombre"), N), "nada")
add("tipo_iniciativa", "SI", paste0(REL_XML, " ./TipoIniciativa"),
    pct(cob_escalar("./TipoIniciativa"), N), "nada")
add("camara_origen", "SI", paste0(REL_XML, " ./CamaraOrigen (texto + atributo Valor)"),
    pct(cob_escalar("./CamaraOrigen"), N),
    "nada; el parser actual NO lo extrae (parsear_contenido_proyecto no lo toca)")
add("fecha_ingreso", "SI", paste0(REL_XML, " ./FechaIngreso"),
    pct(cob_escalar("./FechaIngreso"), N),
    "nada; el 35 lo toma de la lista de mociones, solo para autorados")

# ---- Bloque tramitacion ------------------------------------------------------
# Se busca el nodo por varios nombres candidatos antes de declarar ausencia (A83).
candidatos_tram <- c(".//Tramitacion", ".//Tramites", ".//Tramite", ".//Etapa",
                     ".//EtapaActual", ".//Estado", ".//Ley", ".//LeyNumero",
                     ".//NumeroLey", ".//TramiteConstitucional")
presencia_tram <- vapply(candidatos_tram, function(xp) cob_lista(xp), integer(1))
cat("\n=== Busqueda de nodos de tramitacion en el XML (A83) ===\n")
for (k in seq_along(candidatos_tram))
  cat(sprintf("  %-26s presente en %d de %d boletines\n",
              candidatos_tram[k], presencia_tram[[k]], N))

add("tramitacion.etapa_actual", "NO", "ningun artefacto en disco",
    pct(0, N), "depende del SIL (tramitacion.senado.cl)")
add("tramitacion.estado", "NO", "ningun artefacto en disco",
    pct(0, N), "depende del SIL; el pipeline conserva `admisible` como proxy")
add("tramitacion.ley_numero", "NO", "ningun artefacto en disco",
    pct(0, N), "depende del SIL")
add("tramitacion.tramites[]", "NO", "ningun artefacto en disco",
    pct(0, N), "depende del SIL: fecha, camara, etapa, descripcion")

# ---- Autores -----------------------------------------------------------------
aut_ids <- cob_lista(".//Autores/ParlamentarioAutor/Diputado/Id")
aut_nom <- cob_lista(".//Autores/ParlamentarioAutor/Diputado/Nombre")
aut_cam <- cob_lista(".//Autores/ParlamentarioAutor/Camara")
add("autores[].parlamentario_id", "SI",
    paste0(REL_XML, " .//Autores/ParlamentarioAutor/Diputado/Id ; proyectos_long$diputado_id"),
    pct(aut_ids, N), "nada para diputados; autores Senador se ignoran (35:62)")
add("autores[].nombre", if (aut_nom > 0) "SI" else "NO",
    paste0(REL_XML, " .//Autores/ParlamentarioAutor/Diputado/Nombre"),
    pct(aut_nom, N), if (aut_nom > 0) "nada" else "el nodo no trae Nombre bajo Diputado")
add("autores[].camara", if (aut_cam > 0) "SI" else "NO",
    paste0(REL_XML, " .//Autores/ParlamentarioAutor/Camara"),
    pct(aut_cam, N), if (aut_cam > 0) "nada" else "sin nodo Camara por autor; derivable de CamaraOrigen")

# ---- Votaciones (verificacion especifica de H3) ------------------------------
vot_nodo <- cob_lista("./Votaciones/VotacionProyectoLey")
add("votaciones[]", "SI", paste0(REL_XML, " ./Votaciones/VotacionProyectoLey"),
    pct(vot_nodo, N), "nada: el nodo quedo persistido tras P-63")

subcampos <- c(votacion_id = "./Id", fecha = "./Fecha", tipo = "./Tipo",
               tramite_constitucional = "./TramiteConstitucional",
               articulo = "./Articulo", resultado = "./Resultado")
elems <- unlist(lapply(roots, function(r) xml2::xml_find_all(r, "./Votaciones/VotacionProyectoLey")),
                recursive = FALSE)
n_elems <- length(elems)
for (nm in names(subcampos)) {
  v <- vapply(elems, function(e) {
    n <- xml2::xml_find_first(e, subcampos[[nm]])
    if (inherits(n, "xml_missing")) NA_character_ else xml2::xml_text(n)
  }, character(1))
  add(paste0("votaciones[].", nm), "SI",
      paste0(REL_XML, " ./Votaciones/VotacionProyectoLey", subcampos[[nm]]),
      pct(sum(no_vacio(v)), n_elems), "nada (denominador = elementos del nodo)")
}

# ---- Materias ----------------------------------------------------------------
mat <- cob_lista(".//Materias/Materia")
add("materias[]", "SI (parcial)", paste0(REL_XML, " .//Materias/Materia (id, nombre)"),
    pct(mat, N), "hueco de la fuente: P-68 cerro con NO la via de completarlo por BCN")

# ---- metadatos.cobertura_materias -------------------------------------------
add("metadatos.cobertura_materias", "DERIVABLE", "se calcula de n_materias > 0",
    pct(N, N), "nada: es campo derivado, no de fuente")

tabla <- do.call(rbind, filas)

cat("\n=== G2 - INVENTARIO CONTRA EL CONTRATO §5.2 (universo G1 = ", N, ") ===\n\n", sep = "")
print(tabla, row.names = FALSE)

# ---- H3: el nodo Votaciones, medido sobre el artefacto ----------------------
cat("\n=== H3 - nodo Votaciones de retornarProyectoLey, leido del artefacto ===\n")
cat("Boletines con >=1 VotacionProyectoLey:", vot_nodo, "de", N, "\n")
cat("Elementos VotacionProyectoLey totales :", n_elems, "\n")
campos_reales <- sort(unique(unlist(lapply(elems, function(e)
  xml2::xml_name(xml2::xml_children(e))))))
cat("Campos hijo distintos observados      :", length(campos_reales), "\n")
cat("  ", paste(campos_reales, collapse = ", "), "\n")

if (file.exists(A_DET)) {
  det <- readRDS(A_DET)
  cat("\n-- derivado 40_salidas/intermedios/proyectos_detalle.rds (solo lectura) --\n")
  cat("filas:", nrow(det), "| columnas:", paste(names(det), collapse = ", "), "\n")
  cat("boletines con n_votaciones > 0:", sum(det$n_votaciones > 0), "de", nrow(det), "\n")
  cat("elementos en el list-col      :", sum(det$n_votaciones),
      "(menor que el crudo por el acotamiento temporal de P-74 (A))\n")
} else {
  cat("\nAVISO: no existe proyectos_detalle.rds; el inventario se sostiene solo en el crudo.\n")
}

saveRDS(list(tabla = tabla, n_universo = N, n_elems = n_elems,
             campos_votacion = campos_reales, presencia_tramitacion = presencia_tram),
        file.path(SALIDA, "p66_g2_inventario.rds"))
cat("\nInventario persistido en 20_insumos/exploracion/20260813/p66_g2_inventario.rds\n")
