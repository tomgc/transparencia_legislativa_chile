# =============================================================================
# P-66 acto A - G1: universo y denominadores al corte vigente (offline)
# -----------------------------------------------------------------------------
# Mide sobre las CAPTURAS CRUDAS del corte vigente en 20_insumos/camara/, nunca
# sobre 40_salidas/intermedios/: tocar los intermedios arriesga disparar la
# autorregeneracion de P-65, que escribiria en 40_salidas/ y cruzaria un 🔒.
# Cero red. Cero escrituras fuera de 20_insumos/exploracion/ (gitignorada).
#
# Cada cifra se emite con numerador, denominador y la ruta del artefacto.
# =============================================================================

source(here::here("10_utils", "10_locale.R"))
asegurar_locale_utf8("p66_g1_universo")

CRUDO <- here::here("20_insumos", "camara")
SALIDA <- here::here("20_insumos", "exploracion", "20260813")

# CORTE_FECHA leido de 10_utils/10_configuracion.R:57 y usado como prefijo.
CORTE <- "2026-08-12"
PREF  <- paste0(gsub("-", "", CORTE), "_")
ruta  <- function(sufijo) file.path(CRUDO, paste0(PREF, sufijo))

A_XML   <- ruta("detalle_proyectos_xml_2026_tope-inf.rds")
A_VOTOS <- ruta("votos_long_2026_tope-inf.rds")
A_PROY  <- ruta("proyectos_long_2026_tope-inf.rds")
A_DIP   <- ruta("diputados.rds")

capt  <- readRDS(A_XML)
votos <- readRDS(A_VOTOS)
proy  <- readRDS(A_PROY)
dip_x <- readRDS(A_DIP)

rel <- function(p) sub(paste0("^", here::here(), "/"), "", p)

filas <- list()
add <- function(medida, numerador, denominador, artefacto, nota = "") {
  filas[[length(filas) + 1L]] <<- data.frame(
    medida = medida, numerador = numerador, denominador = denominador,
    artefacto = rel(artefacto), nota = nota, stringsAsFactors = FALSE)
}

# ---- 1. Boletines totales del corte -----------------------------------------
universo <- capt$boletin
n_universo <- length(universo)
n_universo_distintos <- length(unique(universo))
stopifnot(n_universo == n_universo_distintos)
add("1. Boletines totales del corte", n_universo, n_universo, A_XML,
    "una fila por boletin; universo = union autorados + votados congelada por el 36")

# ---- 2. Materias -------------------------------------------------------------
# Se parsea el XML crudo, no el intermedio derivado.
n_materias <- vapply(seq_len(nrow(capt)), function(k) {
  r <- xml2::xml_root(xml2::read_xml(capt$xml[k]))
  length(xml2::xml_find_all(r, ".//Materias/Materia"))
}, integer(1))
con_materia <- sum(n_materias > 0)
sin_materia <- sum(n_materias == 0)
stopifnot(con_materia + sin_materia == n_universo)
add("2a. Boletines con >=1 materia", con_materia, n_universo, A_XML, "")
add("2b. Boletines sin ninguna materia", sin_materia, n_universo, A_XML,
    "hueco de la fuente, no fabricado")

# ---- 3. Cohorte anual por FechaIngreso --------------------------------------
fecha_ing <- vapply(seq_len(nrow(capt)), function(k) {
  r <- xml2::xml_root(xml2::read_xml(capt$xml[k]))
  t <- xml2::xml_text(xml2::xml_find_first(r, "./FechaIngreso"))
  if (is.na(t) || !nzchar(t)) NA_character_ else substr(t, 1, 4)
}, character(1))
cohorte <- table(fecha_ing, useNA = "ifany")
for (a in names(cohorte)) {
  et <- if (is.na(a)) "sin fecha" else a
  add(paste0("3. Cohorte FechaIngreso ", et), as.integer(cohorte[[a]]), n_universo, A_XML, "")
}

# ---- 4. Votaciones (D26: denominador tipo 'Proyecto de Ley') ----------------
vot_unicas <- unique(votos[, c("votacion_id", "tipo")])
stopifnot(nrow(vot_unicas) == length(unique(votos$votacion_id)))
n_vot_total <- nrow(vot_unicas)
n_vot_pdl   <- sum(vot_unicas$tipo == "Proyecto de Ley")
add("4a. Votaciones totales (votacion_id distinto)", n_vot_total, n_vot_total, A_VOTOS, "")
add("4b. Votaciones tipo 'Proyecto de Ley' (D26)", n_vot_pdl, n_vot_total, A_VOTOS,
    "denominador = votaciones totales del corte")

# ---- 5. Filas de voto --------------------------------------------------------
n_filas_voto <- nrow(votos)
n_filas_bol  <- sum(!is.na(votos$boletin) & nzchar(votos$boletin))
add("5a. Filas de voto totales", n_filas_voto, n_filas_voto, A_VOTOS, "")
add("5b. Filas de voto con boletin no vacio", n_filas_bol, n_filas_voto, A_VOTOS,
    "el boletin se extrae del texto de Descripcion (34:26-29)")

# ---- 6. Autoria --------------------------------------------------------------
bol_con_autor <- length(unique(proy$boletin))
filas_autor   <- nrow(proy)
add("6a. Boletines con >=1 autor", bol_con_autor, n_universo, A_PROY,
    "denominador = universo del corte")
add("6b. Filas autor-proyecto", filas_autor, filas_autor, A_PROY, "")

# ---- 7. Autores y padron vigente --------------------------------------------
doc_dip <- xml2::read_xml(dip_x); xml2::xml_ns_strip(doc_dip)
padron <- unique(xml2::xml_text(
  xml2::xml_find_all(doc_dip, "//DiputadoPeriodo/Diputado/Id")))
autores <- unique(proy$diputado_id)
autores_en_padron <- sum(autores %in% padron)
add("7a. Autores distintos", length(autores), length(autores), A_PROY, "")
add("7b. Autores en el padron vigente", autores_en_padron, length(autores), A_DIP,
    sprintf("padron = %d DiputadoPeriodo/Diputado/Id distintos", length(padron)))

tabla <- do.call(rbind, filas)

cat("\n=== G1 - UNIVERSO Y DENOMINADORES AL CORTE ", CORTE, " ===\n\n", sep = "")
print(tabla, row.names = FALSE)

# ---- Coincidencias con cifras heredadas (H2 y veredicto) --------------------
# El encargo obliga a declararlas: la coincidencia es un RESULTADO, no una
# confirmacion de que se heredo bien.
cat("\n=== Coincidencias con cifras heredadas (declaradas, no usadas como premisa) ===\n")
comparar <- function(etiqueta, medido, heredado, fuente) {
  cat(sprintf("%-46s medido=%-6s heredado=%-6s -> %s  [%s]\n", etiqueta, medido, heredado,
              if (identical(as.integer(medido), as.integer(heredado))) "COINCIDE" else "DIFIERE",
              fuente))
}
comparar("Boletines totales", n_universo, 427L, "H2 del encargo")
comparar("Boletines sin materia", sin_materia, 422L, "H2 del encargo")
comparar("Cohorte 2026", as.integer(cohorte[["2026"]]), 336L, "H2 del encargo")
comparar("Universo del veredicto eje tematico", n_universo, 381L, "R2 del encargo")

# ---- Persistir el universo para G2/G4 y el panel ----------------------------
saveRDS(list(
  corte = CORTE,
  boletines = universo,
  n_materias = n_materias,
  fecha_ingreso_anio = fecha_ing,
  votaciones_unicas = vot_unicas,
  tabla = tabla
), file.path(SALIDA, "p66_g1_universo.rds"))
cat("\nUniverso persistido en 20_insumos/exploracion/20260813/p66_g1_universo.rds\n")
