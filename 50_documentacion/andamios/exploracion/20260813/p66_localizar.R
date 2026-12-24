# Localiza definiciones dentro de un fuente .R sin usar regex en la linea de
# comandos (el encargo lo prohibe). Uso: Rscript p66_localizar.R <archivo> <patron>
source(here::here("10_utils", "10_locale.R"))
asegurar_locale_utf8("p66_localizar")
args <- commandArgs(trailingOnly = TRUE)
l <- readLines(args[1])
i <- grep(args[2], l)
cat(paste0(i, ": ", l[i]), sep = "\n")
cat("\n")
