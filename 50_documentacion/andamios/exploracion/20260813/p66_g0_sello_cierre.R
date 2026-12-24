# =============================================================================
# P-66 acto A - sello de cierre de 20_insumos/camara/
# -----------------------------------------------------------------------------
# Recalcula el sello con el MISMO metodo que la apertura y lo compara archivo
# por archivo. El invariante 🔒 dice que 20_insumos/camara/ es crudo inmutable:
# esta es la prueba, no la promesa.
# =============================================================================

source(here::here("10_utils", "10_locale.R"))
asegurar_locale_utf8("p66_g0_sello_cierre")

DIR <- here::here("20_insumos", "exploracion", "20260813")

sellar_crudo <- function(dir_crudo = here::here("20_insumos", "camara")) {
  archivos <- sort(list.files(dir_crudo, all.files = TRUE, no.. = TRUE, full.names = TRUE))
  md5_ind <- tools::md5sum(archivos)
  bytes   <- file.info(archivos)$size
  lineas <- paste0(unname(md5_ind), "  ", basename(archivos))
  tmp <- tempfile(); writeLines(lineas, tmp, useBytes = TRUE)
  md5_agregado <- unname(tools::md5sum(tmp)); unlink(tmp)
  list(n_archivos = length(archivos), bytes_total = sum(bytes),
       md5_agregado = md5_agregado,
       detalle = data.frame(archivo = basename(archivos), bytes = bytes,
                            md5 = unname(md5_ind), stringsAsFactors = FALSE))
}

ap <- readRDS(file.path(DIR, "p66_g0_sello_apertura.rds"))
ci <- sellar_crudo()

cat("=== SELLO DE 20_insumos/camara/: APERTURA vs CIERRE ===\n\n")
cat(sprintf("%-14s %-36s %-36s %s\n", "valor", "apertura", "cierre", "veredicto"))
cmp <- function(et, a, b) cat(sprintf("%-14s %-36s %-36s %s\n", et, as.character(a),
                                      as.character(b),
                                      if (identical(a, b)) "IDENTICO" else "CAMBIO"))
cmp("n_archivos",   ap$n_archivos,   ci$n_archivos)
cmp("bytes_total",  ap$bytes_total,  ci$bytes_total)
cmp("md5_agregado", ap$md5_agregado, ci$md5_agregado)

# Comparacion archivo por archivo: el md5 agregado ya lo cubre, pero si cambiara
# hay que poder nombrar al culpable en vez de reportar solo que algo cambio.
iguales <- identical(ap$detalle, ci$detalle)
cat("\ndetalle archivo por archivo:", if (iguales) "IDENTICO" else "HAY DIFERENCIAS", "\n")
if (!iguales) {
  m <- merge(ap$detalle, ci$detalle, by = "archivo", all = TRUE,
             suffixes = c("_ap", "_ci"))
  malos <- m[is.na(m$md5_ap) | is.na(m$md5_ci) | m$md5_ap != m$md5_ci, ]
  print(malos)
} else {
  cat("md5 coincidentes:", nrow(ci$detalle), "de", nrow(ci$detalle), "\n")
}
saveRDS(ci, file.path(DIR, "p66_g0_sello_cierre.rds"))
