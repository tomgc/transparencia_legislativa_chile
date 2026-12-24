# P-66 acto b - F5: los perfiles publicados, antes vs despues.
# El encargo exige identidad byte a byte. `metadatos.generado` es Sys.time()
# (39_consolidar_json.R:365), asi que ningun par de corridas puede ser identico
# byte a byte: la comparacion honesta es byte a byte EXCLUYENDO ese campo, y
# ademas hay que decir cuantos difieren SOLO por el.
source(here::here("10_utils", "10_locale.R"))
asegurar_locale_utf8("p66b_f5_perfiles")

ROOT <- here::here()
ref <- commandArgs(trailingOnly = TRUE)[1]
if (is.na(ref)) ref <- "HEAD"

perfiles <- sort(list.files(file.path(ROOT, "40_salidas", "json", "perfiles"),
                            "[.]json$", full.names = TRUE))
rel <- sub(paste0("^", ROOT, "/"), "", perfiles)

# Contenido de la version de referencia, leido de git y no del disco.
leer_git <- function(ruta_rel) {
  out <- suppressWarnings(system2("git", c("-C", shQuote(ROOT), "show",
                                           shQuote(paste0(ref, ":", ruta_rel))),
                                  stdout = TRUE, stderr = FALSE))
  if (!is.null(attr(out, "status")) && attr(out, "status") != 0) return(NULL)
  out
}
sin_generado <- function(lineas) lineas[!grepl('"generado"', lineas, fixed = TRUE)]

idem_total <- 0L; idem_sin_gen <- 0L; distintos <- character(0); ausentes <- character(0)
for (k in seq_along(perfiles)) {
  a <- leer_git(rel[k])
  if (is.null(a)) { ausentes <- c(ausentes, rel[k]); next }
  b <- readLines(perfiles[k], warn = FALSE)
  if (identical(a, b)) { idem_total <- idem_total + 1L; idem_sin_gen <- idem_sin_gen + 1L; next }
  if (identical(sin_generado(a), sin_generado(b))) idem_sin_gen <- idem_sin_gen + 1L
  else distintos <- c(distintos, rel[k])
}

cat("=== PERFILES: disco vs", ref, "===\n")
cat("perfiles comparados            :", length(perfiles), "\n")
cat("identicos BYTE A BYTE          :", idem_total, "\n")
cat("identicos excluyendo 'generado':", idem_sin_gen, "\n")
cat("con diferencia REAL de dato    :", length(distintos), "\n")
cat("ausentes en", ref, "           :", length(ausentes), "\n")
if (length(distintos) > 0) {
  cat("\n--- primeros con diferencia real ---\n")
  for (r in utils::head(distintos, 3)) {
    a <- sin_generado(leer_git(r)); b <- sin_generado(readLines(file.path(ROOT, r), warn = FALSE))
    n <- max(length(a), length(b))
    a <- c(a, rep("", n - length(a))); b <- c(b, rep("", n - length(b)))
    d <- which(a != b)
    cat(" ", r, ": ", length(d), " lineas distintas\n", sep = "")
    for (i in utils::head(d, 6))
      cat(sprintf("    L%-5d %s\n           %s\n", i, substr(a[i], 1, 96), substr(b[i], 1, 96)))
  }
}

# El indice tambien.
ind <- file.path(ROOT, "40_salidas", "json", "indice_diputados.json")
a <- leer_git("40_salidas/json/indice_diputados.json")
b <- readLines(ind, warn = FALSE)
cat("\nindice_diputados.json identico :", identical(a, b), "\n")
