# Barrido de contenido, version alternativa.
ESTADOS_CONTENIDO <- c("limpio", "hallazgos", "ilegible")
MOTIVOS_ILEGIBLE <- c("no_existe", "no_es_archivo", "enlace", "no_abre", "formato_no_admitido", "compresion_no_admitida",
  "descompresion_incompleta", "serializacion_no_admitida", "no_deserializa", "tipo_no_admitido", "utf8_invalido",
  "byte_nulo", "volumen_no_cuadra", "error_inesperado")
DETECTORES_CONTENIDO <- c(
  correo         = "[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}",
  rut_con_puntos = "\\b[0-9]{1,2}[.][0-9]{3}[.][0-9]{3}[-][0-9kK]\\b",
  rut_sin_puntos = "\\b[0-9]{7,8}[-][0-9kK]\\b",
  rut_sin_guion  = "\\b[0-9]{7,8}[kK]\\b",
  rut_etiquetado = "(?i)\\brut[ :]{1,3}[0-9.]{7,10}\\b",
  telefono       = "\\+?56[ ]?[29][0-9]{7,8}\\b",
  campo_identificador = "(?i)<(rut|run|rutdv|correo|telefono)>[^<]+<"
)
CAMPOS_IDENTIFICADORES <- c("rut", "rutdv", "run", "correo", "telefono", "direccion")
alcance_contenido <- function() c(rutas_versionables_crudo(), "20_insumos/territorio", "40_salidas/json", "docs/data", "10_utils/10_configuracion.R")
.textos <- function(o, prof = 0L) {
  if (prof > 6L) return(character(0))
  if (is.character(o)) return(o)
  if (is.factor(o)) return(as.character(o))
  if (is.list(o)) return(unlist(lapply(o, .textos, prof = prof + 1L), use.names = FALSE))
  character(0)
}
barrer_contenido <- function(rutas) {
  una <- function(r) {
    f <- data.frame(archivo = r, estado = "limpio", motivo = NA_character_, detectores = "", coincidencias = 0L,
                    bytes_disco = NA_real_, bytes_contenido = 0, bytes_barridos = 0, stringsAsFactors = FALSE)
    malo <- function(m) { f$estado <- "ilegible"; f$motivo <- m; f }
    if (is.na(r) || !file.exists(r)) return(malo("no_existe"))
    if (dir.exists(r)) return(malo("no_es_archivo"))
    f$bytes_disco <- file.size(r)
    tx <- tryCatch(suppressWarnings(if (grepl("[.]rds$", r, ignore.case = TRUE)) .textos(readRDS(r)) else
      readLines(r, warn = FALSE, encoding = "UTF-8")), error = function(e) NULL)
    if (is.null(tx) && f$bytes_disco > 0 && inherits(try(suppressWarnings(readRDS(r)), silent = TRUE), "try-error")) return(malo("no_deserializa"))
    tx <- tx[!is.na(tx)]
    if (length(tx) && !all(validUTF8(tx))) return(malo("utf8_invalido"))
    f$bytes_contenido <- f$bytes_barridos <- sum(nchar(tx, "bytes"))
    n <- vapply(DETECTORES_CONTENIDO, function(p) sum(grepl(p, tx, perl = TRUE)), integer(1))
    if (sum(n)) { f$estado <- "hallazgos"; f$detectores <- paste(names(n)[n > 0], collapse = ","); f$coincidencias <- sum(n) }
    f
  }
  do.call(rbind, c(list(una("x")[0, ]), lapply(rutas, una)))
}
compuerta_contenido <- function(raiz = ".", exigir_staged = FALSE) {
  st <- suppressWarnings(system2("git", c("-C", shQuote(raiz), "diff", "--cached", "--name-only"), stdout = TRUE, stderr = FALSE))
  v <- st[vapply(st, function(x) any(startsWith(x, paste0(rutas_versionables_crudo(), "/"))), logical(1))]
  b <- barrer_contenido(if (length(v)) file.path(raiz, v) else character(0))
  cat(sprintf("Barrido de contenido: %d archivo(s), %.0f bytes barridos.\n", nrow(b), sum(b$bytes_barridos)))
  m <- b[b$estado != "limpio", ]
  for (i in seq_len(nrow(m))) cat(sprintf("  %s: %s %s\n", m$archivo[i], m$detectores[i], m$motivo[i]))
  if (nrow(m)) { cat("COMPUERTA DE CONTENIDO: DETIENE\n"); return(invisible(1L)) }
  cat("COMPUERTA DE CONTENIDO: PASA\n"); invisible(0L)
}
