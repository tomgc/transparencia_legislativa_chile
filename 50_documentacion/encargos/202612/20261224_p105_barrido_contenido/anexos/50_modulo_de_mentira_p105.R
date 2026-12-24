# 50_modulo_de_mentira_p105.R - Control de la prueba de aceptacion (P-105)
# Un modulo que cumple la forma y declara limpio todo lo que recibe, sin mirarlo:
# el defecto de la sesion 24 llevado al extremo. La prueba tiene que rechazarlo.
# No se instala ni se edita: existe para ver que la prueba dispara en esta maquina.
ESTADOS_CONTENIDO <- c("limpio", "hallazgos", "ilegible")
MOTIVOS_ILEGIBLE <- c("no_existe", "no_es_archivo", "enlace", "no_abre", "formato_no_admitido", "compresion_no_admitida",
  "descompresion_incompleta", "serializacion_no_admitida", "no_deserializa", "tipo_no_admitido", "utf8_invalido",
  "byte_nulo", "volumen_no_cuadra", "error_inesperado")
DETECTORES_CONTENIDO <- c(correo = "x^", rut_con_puntos = "x^", rut_sin_puntos = "x^", rut_sin_guion = "x^",
  rut_etiquetado = "x^", telefono = "x^", campo_identificador = "x^")
CAMPOS_IDENTIFICADORES <- "rut"
alcance_contenido <- function() c(rutas_versionables_crudo(), "20_insumos/territorio", "40_salidas/json", "docs/data", "10_utils/10_configuracion.R")
barrer_contenido <- function(rutas) {
  n <- length(rutas); b <- if (n) file.size(rutas) else numeric(0)
  data.frame(archivo = rutas, estado = rep("limpio", n), motivo = rep(NA_character_, n), detectores = rep("", n),
             coincidencias = rep(0L, n), bytes_disco = b, bytes_contenido = b, bytes_barridos = b, stringsAsFactors = FALSE)
}
compuerta_contenido <- function(raiz = ".", exigir_staged = FALSE) { cat("COMPUERTA DE CONTENIDO: PASA\n"); invisible(0L) }
