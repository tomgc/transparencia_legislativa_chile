# Reimprime una tabla de medicion en formato markdown, sin recorte por ancho.
# Uso: Rscript 20_insumos/exploracion/20260813/p66_tabla.R <rds> <nombre_elemento>
source(here::here("10_utils", "10_locale.R"))
asegurar_locale_utf8("p66_tabla")

args <- commandArgs(trailingOnly = TRUE)
obj  <- readRDS(args[1])
tab  <- if (length(args) >= 2) obj[[args[2]]] else obj

md <- function(d) {
  cols <- names(d)
  cat("|", paste(cols, collapse = " | "), "|\n")
  cat("|", paste(rep("---", length(cols)), collapse = " | "), "|\n")
  for (i in seq_len(nrow(d))) {
    cat("|", paste(vapply(cols, function(cn) as.character(d[[cn]][i]), character(1)),
                   collapse = " | "), "|\n")
  }
}
md(tab)
