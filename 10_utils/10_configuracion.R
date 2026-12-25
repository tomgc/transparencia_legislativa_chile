# =============================================================================
# 10_configuracion.R - Configuracion del proyecto
# -----------------------------------------------------------------------------
# Proyecto de datos PUBLICOS (Rama A, POLITICA 8.2): raiz unificada. Las
# carpetas de datos viven en el repo y se resuelven con here::here().
# Aqui viven TODAS las rutas, constantes y parametros del proyecto; ningun
# script aguas abajo hardcodea rutas ni numeros magicos (POLITICA 5.3.10, 5.4).
# =============================================================================

# ---- Guarda de locale UTF-8 (P-59, POLITICA 5.2bis) -------------------------
# Va ARRIBA DE TODO y antes de cualquier escritura: un proceso lanzado desde un
# shell sin locale (cron, CI, shell no interactivo) escribe el texto acentuado
# escapado, sin emitir error. El helper se copia identico desde
# herramientas_dev/plantillas/ y NUNCA se edita por proyecto.
# Por que aqui y no en 10_utils.R: ese archivo declara cero dependencias de
# paquetes y se carga ANTES de que instalar_si_falta() corra, asi que resolver
# la ruta del helper con here:: o rprojroot:: alli lo volveria dependiente del
# paquete que todavia no esta garantizado (medido en la compuerta G6 de P-59:
# ambas variantes fallan con solo la biblioteca base visible). Este archivo ya
# resuelve rutas con here::here(), y todo camino que lo carga instalo `here`
# antes. Los otros tres puntos de arranque estan en 10_utils/10_diff_conteos.R,
# 00_escanear_proyecto.R y 50_documentacion/andamios/medir_fuente_territorio.R.
source(here::here("10_utils", "10_locale.R"))
asegurar_locale_utf8("10_configuracion")

# ---- Rutas de datos (raiz unificada) ----------------------------------------
ruta_insumos <- function(...) here::here("20_insumos", ...)
ruta_salidas <- function(...) here::here("40_salidas", ...)

# ---- Fuente de datos: API de la Camara de Diputadas y Diputados -------------
# opendata.camara.cl. Servicios SOAP/REST que devuelven XML. La firma real de
# cada operacion se documento en Fase 1.B:
#   50_documentacion/activa/exploracion_api_camara.md
# IMPORTANTE: la API responde SOLO por HTTPS; el esquema HTTP hace timeout.
CAMARA_WS_BASE <- "https://opendata.camara.cl/camaradiputados/WServices/"
options(camara.base_url = CAMARA_WS_BASE)

# ---- Corte temporal explicito (clave de cache) ------------------------------
# CORTE_FECHA es la fecha "as-of" del refresh: la clave de cache (con_cache) la
# usa EN VEZ DE Sys.Date(), para que un snapshot descargado un dia de un CORTE
# dado de cache-hit en cualquier dia posterior con el MISMO corte -> reproducible,
# sin re-descarga ni drift (el corpus de la API crece dia a dia). Es el parametro
# REAL que fija "de que momento son los datos"; codificarlo en la clave sigue el
# mismo principio que el tope (la clave codifica todo lo que altera el contenido).
#
# Formato AAAA-MM-DD, character. SIN default silencioso: si no esta fijada (no
# definida o vacia), el pipeline se detiene al inicio con mensaje claro
# (00_run_all.R / con_cache), nunca a mitad de corrida. Se cambia MANUALMENTE en
# cada refresh semanal (ver 50_documentacion/activa/50_procedimiento_actualizacion.md).
CORTE_FECHA <- "2026-12-24"

# ---- Annos que cubre el portal (P-115, D67) ----------------------------------
# Los servicios de sesiones, votaciones y mociones se piden por anno. El portal
# ACUMULA: cubre desde ANIO_INICIO_COBERTURA hasta el anno del corte, de modo que al
# cambiar el anno se suman datos y no se pierde ninguno. ANIO_PROCESO es el anno en
# curso y se deriva del corte: hasta P-115 era una constante escrita a mano (2026L)
# y el refresh habria seguido corriendo en 2027, en verde y sin un solo dato nuevo.
ANIO_INICIO_COBERTURA <- 2026L
ANIO_PROCESO    <- suppressWarnings(as.integer(substr(trimws(as.character(CORTE_FECHA)), 1, 4)))
# Con un corte invalido no se falla aqui: lo hace corte_para_clave() con su mensaje.
ANIOS_COBERTURA <- if (is.na(ANIO_PROCESO)) ANIO_INICIO_COBERTURA else
  seq(ANIO_INICIO_COBERTURA, max(ANIO_PROCESO, ANIO_INICIO_COBERTURA))

# Un anno cerrado se vuelve a descargar mientras la fuente todavia puede completarlo
# (la asistencia y los votos de las ultimas sesiones llegan con atraso). La primera
# captura hecha pasados estos dias del 31 de diciembre queda como definitiva y todos
# los cortes siguientes la leen, sin volver a pedir miles de consultas.
DIAS_GRACIA_ANIO_CERRADO <- 30L

# ---- Topes de extraccion --------------------------------------------------
# VALORES DE PRODUCCION: anno COMPLETO (todos los detalles del anno de proceso).
# Los topes existen para acotar la corrida de validacion de arquitectura; en
# produccion se ponen en Inf para no truncar cobertura. Decision metodologica
# declarada como constante (POLITICA 5.3.10).
# NOTA: la clave del cache (con_cache) codifica el tope (sufijo_tope, sesion 3)
# Y el corte temporal (CORTE_FECHA, sesion 4): cambiar cualquiera genera una
# clave distinta, sin reutilizacion silenciosa.
MAX_SESIONES_DETALLE   <- Inf   # asistencia por sesion (todas las celebradas)
MAX_VOTACIONES_DETALLE <- Inf   # detalle de voto nominal por votacion (todas)
MAX_PROYECTOS_DETALLE  <- Inf   # detalle de autores por mocion (todas, origen Camara)

# Pausa cortesia entre llamadas de detalle a la API (segundos).
PAUSA_API_SEG <- 0.12

# Si TRUE, re-descarga aunque exista el snapshot crudo en 20_insumos/camara/.
# Si FALSE (default), reutiliza el snapshot del dia -> idempotencia y cortesia
# con la API (POLITICA 5.2.3). Se puede sobreescribir por corrida:
#   options(camara.refrescar = TRUE)
REFRESCAR_API <- getOption("camara.refrescar", FALSE)

# ---- Compuertas del refresh (P-113) -----------------------------------------
# Escanos de la Camara de Diputadas y Diputados: piso de perfiles publicables.
ESCANOS_CAMARA <- 155L
# Ids del roster que pueden faltar en el insumo territorial antes de concluir que
# la fuente cambio de numeracion (2026-11-16: 155 de 155) y no que hubo
# reemplazos (2026-12-21: 2 de 157).
MAX_DIPUTADOS_NUEVOS <- 10L
# Consultas seguidas sin respuesta util tras las que el paso 37 deja de insistir
# contra el SIL y hereda la ultima captura valida.
MAX_FALLAS_SEGUIDAS_SIL <- 5L

# ---- Dominios canonicos observados en la API (Fase 1.B) ---------------------
# Se declaran para validar contra ellos en la extraccion (POLITICA 5.3.8) y
# para traducir el atributo Valor a etiqueta estable. Si aparece un Valor
# fuera de estos dominios, la extraccion debe alertar (no fallar en silencio).
DOMINIO_ASISTENCIA <- c(
  "0" = "no_asiste",
  "1" = "asiste"
)
DOMINIO_VOTO <- c(
  "0" = "en_contra",
  "1" = "a_favor",
  "2" = "abstencion",
  "3" = "dispensado",  # descubierto en Fase 1.C (concuerda con TotalDispensado)
  "4" = "no_vota"
)
# Resultado de una votacion en el detalle de un proyecto (retornarProyectoLey), P-116. Solo
# vale para ese servicio: en retornarVotacionDetalle, la rechazada 89288 trae 0 y no 2.
DOMINIO_RESULTADO_DETALLE <- c(
  "1" = "Aprobado",
  "2" = "Rechazado"    # la glosa de la fuente dice "Unanime"
)
DOMINIO_CAMARA_ORIGEN <- c(
  "1" = "camara_diputados",
  "2" = "senado"
)

# ---- Mapeo partido -> tendencia --------------------------------------------
# DECISION METODOLOGICA DEL TITULAR, NO DEL ASISTENTE.
# El eje de tendencia NO viene en la API: es una columna derivada. La
# clasificacion de cada partido la fijo el titular en la sesion 2 (2026-07-06)
# con una TAXONOMIA DE 5 NIVELES:
#   izquierda / centroizquierda / centro / centroderecha / derecha.
# Llaves = Id de partido de la API (character), los 18 con militancia vigente en
# el roster del periodo 2026-2030. IND (Independientes) queda deliberadamente en
# NA_character_: no es un partido y sus militantes no son clasificables por este
# eje. El asistente NO altera estos valores por criterio propio (invariante 🔒).
# PCCH: fundado durante el periodo; lo clasifico el titular el 2026-12-24 (D68).
MAPA_PARTIDO_TENDENCIA <- c(
  "PREP" = "derecha",          # Partido Republicano                  (28 diputados)
  "IND"  = NA_character_,       # Independientes: sin militancia, no clasificable (25)
  "FA"   = "izquierda",        # Frente Amplio                        (16)
  "PDG"  = "centro",           # Partido de la Gente                  (14)
  "UDI"  = "derecha",          # Union Democrata Independiente        (13)
  "RN"   = "centroderecha",    # Renovacion Nacional                  (11)
  "PS"   = "centroizquierda",  # Partido Socialista                   (10)
  "PC"   = "izquierda",        # Partido Comunista                     (8)
  "PNL"  = "derecha",          # Partido Nacional Libertario           (8)
  "DC"   = "centro",           # Partido Democrata Cristiano           (7)
  "PPD"  = "centroizquierda",  # Partido Por la Democracia             (4)
  "PSC"  = "derecha",          # Partido Social Cristiano              (3)
  "PCCH" = "derecha",          # Partido Cristiano de Chile            (2)
  "EVOP" = "centroderecha",    # Evolucion Politica                    (2)
  "PL"   = "centroizquierda",  # Partido Liberal de Chile              (2)
  "DEM"  = "centro",           # Partido Democratas Chile              (1)
  "FRVS" = "izquierda",        # Federacion Regionalista Verde Social  (1)
  "PAH"  = "izquierda",        # Partido Accion Humanista              (1)
  "PR"   = "centroizquierda"   # Partido Radical de Chile              (1)
)

# Helper: traduce un Id de partido a su tendencia declarada (NA si no mapeado).
tendencia_de_partido <- function(partido_id) {
  partido_id <- as.character(partido_id)
  res <- unname(MAPA_PARTIDO_TENDENCIA[partido_id])
  res[is.na(match(partido_id, names(MAPA_PARTIDO_TENDENCIA)))] <- NA_character_
  res
}

# ---- Rutas de salida JSON (lo que consume el dashboard estatico) ------------
ruta_json          <- function(...) ruta_salidas("json", ...)
ruta_json_perfiles <- function(...) ruta_salidas("json", "perfiles", ...)
