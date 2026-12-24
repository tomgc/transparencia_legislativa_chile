# =============================================================================
# P-66 acto A - G1 (sonda estructural previa a la medicion)
# -----------------------------------------------------------------------------
# Describe la forma REAL de las capturas crudas del corte vigente antes de
# contar nada. No mide todavia: evita que la medicion asuma nombres de columna
# o de nodo que no existan. Solo lectura sobre 20_insumos/camara/.
# =============================================================================

source(here::here("10_utils", "10_locale.R"))
asegurar_locale_utf8("p66_g1_probe")

CRUDO <- here::here("20_insumos", "camara")
PREF  <- "20260812_"   # corte vigente, leido de 10_configuracion.R:57

ruta <- function(sufijo) file.path(CRUDO, paste0(PREF, sufijo))

describir <- function(nombre, obj) {
  cat("\n=== ", nombre, " ===\n", sep = "")
  cat("clase   :", paste(class(obj), collapse = ", "), "\n")
  if (is.data.frame(obj)) {
    cat("filas   :", nrow(obj), "\n")
    cat("columnas:", paste(names(obj), collapse = ", "), "\n")
    for (cn in names(obj)) {
      col <- obj[[cn]]
      if (is.list(col)) { cat("  -", cn, ": list-col\n"); next }
      cat("  -", cn, ":", class(col)[1], "| distintos:", length(unique(col)),
          "| NA:", sum(is.na(col)), "\n")
    }
  }
  a <- attributes(obj)
  extra <- setdiff(names(a), c("names", "row.names", "class"))
  if (length(extra)) {
    cat("atributos extra:", paste(extra, collapse = ", "), "\n")
    for (e in extra) cat("   ", e, "=", paste(utils::head(as.character(a[[e]]), 3), collapse = " / "), "\n")
  }
}

capt  <- readRDS(ruta("detalle_proyectos_xml_2026_tope-inf.rds"))
votos <- readRDS(ruta("votos_long_2026_tope-inf.rds"))
proy  <- readRDS(ruta("proyectos_long_2026_tope-inf.rds"))
dip   <- readRDS(ruta("diputados.rds"))

describir("captura XML (36)", capt)
describir("votos_long (34)", votos)
describir("proyectos_long (35)", proy)
describir("diputados (32)", dip)

cat("\n=== estados de la captura ===\n")
print(table(capt$estado, useNA = "ifany"))

cat("\n=== valores distintos de votos$tipo ===\n")
print(sort(table(votos$tipo, useNA = "ifany"), decreasing = TRUE))

cat("\n=== nodos hijo del root de un XML resuelto ===\n")
i_ok <- which(capt$estado == "resuelto")[1]
doc  <- xml2::read_xml(capt$xml[i_ok])
root <- xml2::xml_root(doc)
cat("boletin de muestra:", capt$boletin[i_ok], "\n")
cat("root:", xml2::xml_name(root), "\n")
hijos <- xml2::xml_children(root)
cat("hijos:", paste(xml2::xml_name(hijos), collapse = ", "), "\n")

cat("\n=== nodos hijo del root de un XML NO reconocido (si existe) ===\n")
i_no <- which(capt$estado != "resuelto")
if (length(i_no) == 0) {
  cat("no hay boletines en estado distinto de 'resuelto'\n")
} else {
  d2 <- xml2::read_xml(capt$xml[i_no[1]])
  cat("boletin:", capt$boletin[i_no[1]], "| estado:", capt$estado[i_no[1]], "\n")
  cat("hijos:", paste(xml2::xml_name(xml2::xml_children(xml2::xml_root(d2))), collapse = ", "), "\n")
}

cat("\n=== presencia de FechaIngreso en los XML resueltos ===\n")
tiene_fi <- vapply(which(capt$estado == "resuelto"), function(k) {
  r <- xml2::xml_root(xml2::read_xml(capt$xml[k]))
  length(xml2::xml_find_all(r, "./FechaIngreso")) > 0
}, logical(1))
cat("con nodo FechaIngreso:", sum(tiene_fi), "de", length(tiene_fi), "resueltos\n")
