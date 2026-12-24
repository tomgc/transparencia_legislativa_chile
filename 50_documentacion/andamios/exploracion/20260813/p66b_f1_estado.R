# P-66 acto b - F1 Paso 0: estado real de los intermedios y de lo publicado.
# Solo lectura. readRDS() no dispara la autorregeneracion (vive en run_all()).
source(here::here("10_utils", "10_locale.R"))
asegurar_locale_utf8("p66b_f1_estado")

ROOT <- here::here()
INT  <- file.path(ROOT, "40_salidas", "intermedios")
CORTE <- "2026-08-12"

cat("=== corte declarado por cada intermedio ===\n")
nombres <- c("diputados", "asistencia_nominal", "asistencia_ambitos",
             "votos", "proyectos", "proyectos_detalle")
for (n in nombres) {
  r <- file.path(INT, paste0(n, ".rds"))
  if (!file.exists(r)) { cat(sprintf("  %-20s AUSENTE\n", n)); next }
  o <- readRDS(r); s <- attr(o, "sello")
  filas <- if (is.data.frame(o)) nrow(o) else NA_integer_
  cat(sprintf("  %-20s corte=%-12s filas=%-7s %s\n", n,
              if (is.null(s)) "SIN SELLO" else s$corte_fecha, filas,
              if (!is.null(s) && identical(s$corte_fecha, CORTE)) "alineado" else "DESALINEADO"))
}

cat("\n=== universo derivado desde los intermedios actuales ===\n")
proy <- readRDS(file.path(INT, "proyectos.rds"))
vot  <- readRDS(file.path(INT, "votos.rds"))
ba <- unique(proy$boletin); ba <- ba[!is.na(ba)]
bv <- unique(vot$boletin);  bv <- bv[!is.na(bv)]
cat("  autorados:", length(ba), "| votados:", length(bv),
    "| union:", length(unique(c(ba, bv))), "\n")

cat("\n=== universo derivado desde el CRUDO del corte vigente ===\n")
capt <- readRDS(file.path(ROOT, "20_insumos", "camara",
                          "20260812_detalle_proyectos_xml_2026_tope-inf.rds"))
cat("  boletines en la captura XML:", nrow(capt), "\n")

cat("\n=== lo publicado: 40_salidas/json vs docs/data ===\n")
pj <- sort(list.files(file.path(ROOT, "40_salidas", "json", "perfiles"), "[.]json$", full.names = TRUE))
pd <- sort(list.files(file.path(ROOT, "docs", "data", "perfiles"), "[.]json$", full.names = TRUE))
cat("  perfiles en 40_salidas/json/perfiles:", length(pj), "\n")
cat("  perfiles en docs/data/perfiles      :", length(pd), "\n")
if (length(pj) == length(pd)) {
  m1 <- unname(tools::md5sum(pj)); m2 <- unname(tools::md5sum(pd))
  cat("  md5 identicos entre ambos          :", sum(m1 == m2), "de", length(m1), "\n")
}
cat("  indice 40_salidas :", unname(tools::md5sum(file.path(ROOT, "40_salidas", "json", "indice_diputados.json"))), "\n")
cat("  indice docs/data  :", unname(tools::md5sum(file.path(ROOT, "docs", "data", "indice_diputados.json"))), "\n")

cat("\n=== capturas del corte vigente en 20_insumos/camara ===\n")
cam <- list.files(file.path(ROOT, "20_insumos", "camara"), "^20260812_.*[.]rds$")
cat("  ", length(cam), "capturas:", paste(cam, collapse = ", "), "\n")
