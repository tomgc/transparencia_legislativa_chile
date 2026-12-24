# =============================================================================
# P-66 acto A - G3b: mapa de la estructura real de la respuesta del SIL
# -----------------------------------------------------------------------------
# CERO llamadas de red: opera sobre los XML que G3 ya persistio. Existe porque
# los nombres de nodo que el arte previo sugeria (ETAPA, leynro) no son los que
# la fuente entrega hoy, y censar con nombres equivocados devolveria 0 en toda
# la columna sin que ningun status lo delate (A82).
# =============================================================================

source(here::here("10_utils", "10_locale.R"))
asegurar_locale_utf8("p66_g3b_estructura")

DIR <- here::here("20_insumos", "exploracion", "20260813")
archivos <- list.files(DIR, pattern = "^p66_g3_pos_.*[.]xml$", full.names = TRUE)
cat("XML del control positivo disponibles:", length(archivos), "\n")

doc <- xml2::read_xml(archivos[1])
cat("\n=== archivo:", basename(archivos[1]), "===\n")

# Arbol completo de nombres de nodo con su ruta, hasta profundidad 4.
ruta_de <- function(nodo) {
  partes <- character(0)
  n <- nodo
  while (!inherits(n, "xml_missing") && !is.null(n) && xml2::xml_name(n) != "") {
    partes <- c(xml2::xml_name(n), partes)
    n <- tryCatch(xml2::xml_parent(n), error = function(e) NULL)
    if (is.null(n) || inherits(n, "xml_missing")) break
  }
  paste(partes, collapse = "/")
}

todos <- xml2::xml_find_all(doc, "//*")
rutas <- vapply(todos, ruta_de, character(1))
tab <- sort(table(rutas), decreasing = TRUE)
cat("\n--- rutas de nodo observadas (con cardinalidad) ---\n")
for (nm in names(tab)) cat(sprintf("  %-70s %d\n", nm, as.integer(tab[[nm]])))

cat("\n--- contenido del bloque descripcion (metadatos del proyecto) ---\n")
desc <- xml2::xml_find_first(doc, "//proyecto/descripcion")
if (!inherits(desc, "xml_missing")) {
  for (h in xml2::xml_children(desc))
    cat(sprintf("  %-24s = %s\n", xml2::xml_name(h),
                substr(xml2::xml_text(h), 1, 90)))
}

cat("\n--- primer tramite completo ---\n")
tr <- xml2::xml_find_first(doc, "//tramite")
if (!inherits(tr, "xml_missing")) {
  for (h in xml2::xml_children(tr))
    cat(sprintf("  %-24s = %s\n", xml2::xml_name(h), substr(xml2::xml_text(h), 1, 90)))
}

cat("\n--- barrido de los 5 XML positivos: nodos candidatos a etapa/estado/ley ---\n")
for (a in archivos) {
  d <- xml2::read_xml(a)
  cand <- c("descripcion/etapa", "descripcion/estado", "descripcion/leynro",
            "descripcion/ley", "descripcion/fecha_ingreso", "descripcion/iniciativa",
            "descripcion/camara_origen", "descripcion/titulo")
  vals <- vapply(cand, function(cn) {
    n <- xml2::xml_find_first(d, paste0("//proyecto/", sub("^descripcion/", "descripcion/", cn)))
    if (inherits(n, "xml_missing")) "<ausente>" else substr(xml2::xml_text(n), 1, 50)
  }, character(1))
  cat(" ", basename(a), "\n")
  for (k in seq_along(cand)) cat(sprintf("     %-28s %s\n", cand[k], vals[[k]]))
}
