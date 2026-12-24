# =============================================================================
# P-66 acto A - G0: sello de 20_insumos/camara/
# -----------------------------------------------------------------------------
# Calcula en R el sello del crudo: numero de archivos, bytes totales y md5
# agregado. El md5 agregado es el md5 del vector de md5 individuales ordenado
# por nombre de archivo, para que sea estable e independiente del orden de
# lectura del filesystem. Se recalcula identico al cierre del encargo.
# Solo lectura: no escribe nada en 20_insumos/camara/.
# =============================================================================

source(here::here("10_utils", "10_locale.R"))
asegurar_locale_utf8("p66_g0_sello")

sellar_crudo <- function(dir_crudo = here::here("20_insumos", "camara")) {
  archivos <- list.files(dir_crudo, all.files = TRUE, no.. = TRUE, full.names = TRUE)
  archivos <- sort(archivos)

  md5_ind <- tools::md5sum(archivos)
  bytes   <- file.info(archivos)$size

  # md5 agregado: md5 sobre la concatenacion "<md5>  <basename>\n" ordenada.
  lineas <- paste0(unname(md5_ind), "  ", basename(archivos))
  tmp <- tempfile()
  writeLines(lineas, tmp, useBytes = TRUE)
  md5_agregado <- unname(tools::md5sum(tmp))
  unlink(tmp)

  list(
    n_archivos   = length(archivos),
    bytes_total  = sum(bytes),
    md5_agregado = md5_agregado,
    detalle      = data.frame(
      archivo = basename(archivos),
      bytes   = bytes,
      md5     = unname(md5_ind),
      stringsAsFactors = FALSE
    )
  )
}

sello <- sellar_crudo()

cat("=== SELLO 20_insumos/camara/ ===\n")
cat("n_archivos  :", sello$n_archivos, "\n")
cat("bytes_total :", format(sello$bytes_total, big.mark = ".", decimal.mark = ","), "\n")
cat("md5_agregado:", sello$md5_agregado, "\n")

# Guarda el detalle para el recalculo de cierre.
saveRDS(
  sello,
  here::here("20_insumos", "exploracion", "20260813", "p66_g0_sello_apertura.rds")
)
cat("\nDetalle persistido en 20_insumos/exploracion/20260813/p66_g0_sello_apertura.rds\n")
