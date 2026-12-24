# =============================================================================
# 32_extraer_diputados.R
# -----------------------------------------------------------------------------
# Proposito: Extraer el roster de diputados del periodo vigente desde
#            opendata.camara.cl y construir la tabla base (una fila por
#            diputado): id, nombre, sexo, partido vigente, tendencia derivada,
#            distrito y region.
#            Territorio: insumo estatico auditado (decision D5) y, desde P-113,
#            el nodo Distrito que la API empezo a entregar entre el 2026-11-09
#            y el 2026-12-23. El insumo manda; la API cubre a quien asume por
#            reemplazo y el insumo todavia no conoce. Si los dos difieren, el
#            paso se detiene.
# Insumos:   API Camara (WSDiputado.asmx/retornarDiputadosPeriodoActual).
#            Cache crudo: 20_insumos/camara/AAAAMMDD_diputados.rds
#            20_insumos/territorio/20260724_crosswalk_distrito_diputado.csv
#            20_insumos/territorio/catalogo_distrito_region.csv
# Salidas:   40_salidas/intermedios/diputados.rds (tibble, id como character).
# Autor:     Tomás González (encargo autonomo, sesion 1; territorio sesion 10)
# Creado:    2026-07-06
# =============================================================================

# ---- Cargar utilidades y configuracion ----
source(file.path(rprojroot::find_root(rprojroot::has_file(".here")),
                 "10_utils", "10_utils.R"))
instalar_si_falta(c("httr", "xml2", "dplyr", "here", "fs"))
library(dplyr)

ROOT <- obtener_raiz_proyecto()
source(file.path(ROOT, "10_utils", "10_configuracion.R"))

# ---- Insumo territorial estatico (decision D5) ------------------------------
# El territorio NO se consulta a la fuente en cada refresh: la ficha de BCN es
# HTML sin contrato de datos y un cambio de plantilla romperia el pipeline
# semanal en silencio. Se lee de dos CSV versionados y auditados:
#   - crosswalk diputado_id -> distrito, generado UNA VEZ por el andamio
#     50_documentacion/andamios/medir_fuente_territorio.R (fase gen), que NO es
#     etapa de este pipeline y se corre a mano cuando cambia el roster;
#   - catalogo distrito -> region, dato de referencia estable contra la ley
#     electoral (28 distritos), que solo cambia si cambia la norma.
# Veredicto de la medicion que sustenta la fuente y la llave:
#   50_documentacion/andamios/logs/20260724_medicion_fuente_territorio.md
ARCHIVO_CROSSWALK <- "20260724_crosswalk_distrito_diputado.csv"
ARCHIVO_CATALOGO  <- "catalogo_distrito_region.csv"

# Lee un CSV del insumo territorial. Marca las columnas de texto como UTF-8:
# bajo un locale C, read.csv devuelve los bytes correctos pero sin marcar, y
# entonces el enc2utf8() del 39 los reinterpretaria y romperia los nombres de
# region con tilde o ñ. Marcarlo aqui es no-op bajo un locale UTF-8.
leer_csv_territorio <- function(archivo, clases) {
  ruta <- ruta_insumos("territorio", archivo)
  if (!file.exists(ruta))
    stop(sprintf(paste0("32_diputados: falta el insumo territorial '%s'. ",
                        "Regeneralo con la fase 'gen' de ",
                        "50_documentacion/andamios/medir_fuente_territorio.R."),
                 ruta), call. = FALSE)
  d <- utils::read.csv(ruta, comment.char = "#", colClasses = clases,
                       stringsAsFactors = FALSE)
  for (col in names(d)[vapply(d, is.character, logical(1))])
    Encoding(d[[col]]) <- "UTF-8"
  d
}

# ---- Nombre para mostrar (P-113) ---------------------------------------------
# Entre el 2026-11-09 y el 2026-12-23 la fuente paso a entregar 153 de 157 nombres
# en mayusculas, con segundos nombres y sin parte de las tildes ("Felix", "Jose").
# Un nombre en mayusculas se reemplaza por el que la misma fuente daba a ese id en
# la captura previa mas reciente, siempre que el apellido paterno coincida. Quien
# no tiene uno previo (asumio despues) conserva el suyo, con mayuscula inicial. El
# literal de la fuente queda en la captura cruda.
en_mayusculas <- function(x) !is.na(x) & x == toupper(x) & x != tolower(x)
sin_tildes    <- function(x) chartr("ÁÉÍÓÚÜÑáéíóúüñ", "AEIOUUNaeiouun", x)

capitalizar <- function(x) {
  x <- gsub("(^|[ '-])(\\p{L})", "\\1\\U\\2", tolower(x), perl = TRUE)
  gsub(" (De|La|Las|Los|Y)(?= )", " \\L\\1", x, perl = TRUE)
}

# Capturas de roster anteriores al corte, de la mas nueva a la mas vieja.
rosters_previos <- function(desde = "00000000") {
  dir_cam  <- ruta_insumos(CRUDO_CAMARA)
  archivos <- sort(list.files(dir_cam, pattern = "^[0-9]{8}_diputados[.]rds$"), decreasing = TRUE)
  cortes   <- substr(archivos, 1, 8)
  usar     <- cortes < corte_para_clave() & cortes >= gsub("-", "", desde)
  stats::setNames(file.path(dir_cam, archivos[usar]),
                  sub("^(....)(..)(..)$", "\\1-\\2-\\3", cortes[usar]))
}

# Lectura vectorizada y solo de los nombres: con los anos se acumulan decenas de
# capturas y parsear cada roster completo costaria mas que el paso entero.
nombres_de_captura <- function(xml_texto) {
  doc <- xml2::read_xml(xml_texto); xml2::xml_ns_strip(doc)
  dip <- xml2::xml_find_all(doc, "//DiputadoPeriodo/Diputado")
  col <- function(xp) trimws(coalesce(xml2::xml_text(xml2::xml_find_first(dip, xp)), ""))
  tibble(diputado_id    = como_llave(col("./Id")),
         paterno_previo = col("./ApellidoPaterno"),
         nombre_previo  = trimws(gsub(" +", " ", paste(col("./Nombre"), col("./Nombre2"),
                                                       paterno_previo, col("./ApellidoMaterno")))))
}

nombres_previos <- function() {
  previos <- tibble(diputado_id = character(0), nombre_previo = character(0),
                    paterno_previo = character(0))
  for (a in rosters_previos()) {
    p <- nombres_de_captura(readRDS(a)) |>
      filter(!en_mayusculas(nombre_previo), !diputado_id %in% previos$diputado_id)
    previos <- bind_rows(previos, p)
  }
  previos
}

nombre_para_mostrar <- function(roster) {
  gritan <- en_mayusculas(roster$nombre)
  if (!any(gritan)) return(roster$nombre)
  roster <- left_join(roster, nombres_previos(), by = "diputado_id")
  mismo  <- !is.na(roster$nombre_previo) &
    tolower(sin_tildes(roster$apellido_paterno)) == tolower(sin_tildes(roster$paterno_previo))
  log_msg(sprintf(paste0("La fuente entrego %d de %d nombres en mayusculas: %d toman el de una ",
                         "captura previa y %d se capitalizan (%s)."),
                  sum(gritan), nrow(roster), sum(gritan & mismo), sum(gritan & !mismo),
                  paste(utils::head(roster$diputado_id[gritan & !mismo], 10), collapse = ", ")),
          "WARN", "32_diputados")
  ifelse(gritan, ifelse(mismo, roster$nombre_previo, capitalizar(roster$nombre)), roster$nombre)
}

# ---- Extraer roster ----------------------------------------------------------
extraer_diputados <- function() {
  parsear_roster(con_cache("diputados", function() {
    d <- descargar_xml_camara("WSDiputado.asmx/retornarDiputadosPeriodoActual")
    as.character(d)  # se cachea como texto XML crudo
  }, origen = "32_diputados"))
}

parsear_roster <- function(xml_texto) {
  doc <- xml2::read_xml(xml_texto); xml2::xml_ns_strip(doc)

  dps <- xml2::xml_find_all(doc, "//DiputadoPeriodo")
  filas <- lapply(dps, function(dp) {
    dip <- xml2::xml_find_first(dp, "./Diputado")
    nombres <- c(texto_nodo(dip, "./Nombre"), texto_nodo(dip, "./Nombre2"))
    apellidos <- c(texto_nodo(dip, "./ApellidoPaterno"), texto_nodo(dip, "./ApellidoMaterno"))
    nombre_completo <- paste(na.omit(c(nombres, apellidos)), collapse = " ")

    # Militancia vigente: la de mayor FechaInicio (POLITICA de la exploracion).
    mils <- xml2::xml_find_all(dp, ".//Militancia")
    partido_id <- NA_character_; partido_nombre <- NA_character_; partido_alias <- NA_character_
    if (length(mils) > 0) {
      fi <- as.Date(substr(vapply(mils, function(m)
        texto_nodo(m, "./FechaInicio") %||% NA_character_, character(1)), 1, 10))
      sel <- which.max(fi)
      if (length(sel) == 1) {
        partido_id     <- como_llave(texto_nodo(mils[[sel]], ".//Partido/Id"))
        partido_nombre <- texto_nodo(mils[[sel]], ".//Partido/Nombre")
        partido_alias  <- texto_nodo(mils[[sel]], ".//Partido/Alias")
      }
    }

    # Fin del ejercicio y comienzos de militancia: los usa el 33 para acotar la
    # asistencia a los dias en que la persona ejercio (ventana_ejercicio()).
    fecha_iso <- function(xp) substr(texto_nodo(dp, xp), 1, 10)
    inicios <- if (length(mils) > 0) as.character(stats::na.omit(fi)) else character(0)

    tibble(
      diputado_id      = como_llave(texto_nodo(dip, "./Id")),
      nombre           = nombre_completo,
      apellido_paterno = texto_nodo(dip, "./ApellidoPaterno"),
      sexo             = texto_nodo(dip, "./Sexo"),
      fecha_nacimiento = substr(texto_nodo(dip, "./FechaNacimiento") %||% NA_character_, 1, 10),
      partido_id       = partido_id,
      partido_nombre   = partido_nombre,
      partido_alias    = partido_alias,
      distrito_api     = suppressWarnings(as.integer(texto_nodo(dp, "./Distrito/Numero"))),
      fuente_fecha_inicio  = fecha_iso("./FechaInicio"),
      fuente_fecha_termino = fecha_iso("./FechaTermino"),
      inicios_militancia   = list(inicios)
    )
  })
  roster <- bind_rows(filas)
  # Fin del ejercicio. La fuente lo entrega en DiputadoPeriodo/FechaInicio y deja
  # FechaTermino vacio (2030-03-10 en 155 de 155 en las 11 capturas previas a
  # P-113). Se resuelve por captura y no por roster: si un dia puebla FechaTermino,
  # las capturas viejas siguen leyendose como eran.
  con_termino <- any(!is.na(roster$fuente_fecha_termino))
  if (con_termino)
    log_msg("La fuente puebla DiputadoPeriodo/FechaTermino: el fin del ejercicio se lee de ahi.",
            "WARN", "32_diputados")
  roster |>
    mutate(fin_declarado = if (con_termino) fuente_fecha_termino else fuente_fecha_inicio) |>
    select(-fuente_fecha_inicio, -fuente_fecha_termino)
}

# ---- Historial: quien ceso no sale del portal (P-113, D66) -------------------
# La API publica el roster VIGENTE: tarde o temprano deja de listar a quien ceso, y
# con el se irian su ficha, sus votos y su asistencia. Toda persona que figuro en
# alguna captura versionada de este periodo se conserva, con los datos de la ultima
# captura en que aparecio. No hay un archivo aparte que mantener: el historial SON
# las capturas crudas, que no se editan ni se borran.
agregar_salientes <- function(vigentes, inicio_periodo) {
  for (corte_previo in names(previos <- rosters_previos(inicio_periodo))) {
    xml_previo <- readRDS(previos[[corte_previo]])
    faltan <- setdiff(nombres_de_captura(xml_previo)$diputado_id, vigentes$diputado_id)
    if (length(faltan) == 0) next
    vigentes <- bind_rows(vigentes, parsear_roster(xml_previo) |>
      filter(diputado_id %in% faltan) |>
      mutate(en_fuente = FALSE, visto_en_corte = corte_previo))
  }
  salientes <- vigentes[!vigentes$en_fuente, ]
  if (nrow(salientes) > 0)
    log_msg(sprintf("Historial: %d persona(s) que la fuente ya no lista se conservan: %s.",
                    nrow(salientes),
                    paste(sprintf("%s (ultimo corte %s)", salientes$diputado_id,
                                  salientes$visto_en_corte), collapse = ", ")),
            "WARN", "32_diputados")
  vigentes
}

periodo   <- obtener_periodo_vigente("32_diputados")
diputados <- extraer_diputados() |>
  mutate(en_fuente = TRUE, visto_en_corte = trimws(CORTE_FECHA))
log_msg(sprintf("DiputadoPeriodo recibidos: %d", nrow(diputados)), origen = "32_diputados")

# ---- Territorio: join contra el insumo estatico ------------------------------
# diputado_id es character a ambos lados (🔒 invariante de llave); distrito es
# integer 1-28 y es la llave del catalogo de region.
crosswalk <- leer_csv_territorio(
  ARCHIVO_CROSSWALK,
  c(diputado_id = "character", distrito = "integer", bcn_persona_id = "character",
    capturado_el = "character", fuente = "character"))
catalogo <- leer_csv_territorio(
  ARCHIVO_CATALOGO, c(distrito = "integer", region = "character"))

if (!is.character(crosswalk$diputado_id))
  stop("32_diputados: crosswalk con diputado_id no character (invariante de llave).")
if (anyDuplicated(crosswalk$diputado_id) > 0)
  stop("32_diputados: el crosswalk trae diputado_id duplicados.")
if (anyDuplicated(catalogo$distrito) > 0)
  stop("32_diputados: el catalogo distrito->region trae distritos duplicados.")

# Compuerta de identificadores (corrida del 2026-11-16): ese dia la API entrego
# 155 diputados con ids de otro espacio de numeracion. El insumo conoce a casi
# todo el roster, asi que muchos ids desconocidos a la vez no son reemplazos: son
# otra numeracion. Sin esta compuerta, el distrito de la API los dejaria pasar.
# Conocido es quien esta en el insumo o en la captura anterior: contra el insumo solo,
# que es de julio de 2026, los reemplazos de todo el periodo se irian acumulando hasta
# detener una corrida sana.
anterior <- utils::head(rosters_previos(periodo$inicio), 1)
conocidos <- c(crosswalk$diputado_id,
               if (length(anterior) == 1) nombres_de_captura(readRDS(anterior))$diputado_id)
nuevos <- setdiff(diputados$diputado_id, conocidos)
if (length(nuevos) > MAX_DIPUTADOS_NUEVOS)
  stop(sprintf(paste0("32_diputados: %d de %d ids del roster no estan en el insumo ",
                      "territorial ni en la captura anterior (maximo aceptado: %d). La fuente cambio la numeracion o ",
                      "comenzo otro periodo; no se publica con ids que no se reconocen. ",
                      "Primeros: %s."),
               length(nuevos), nrow(diputados), MAX_DIPUTADOS_NUEVOS,
               paste(utils::head(nuevos, 10), collapse = ", ")), call. = FALSE)

# Recien con los ids reconocidos se suman los salientes: hacerlo antes mezclaria dos
# numeraciones y duplicaria a la Camara completa.
diputados <- agregar_salientes(diputados, periodo$inicio)
diputados$nombre <- nombre_para_mostrar(diputados)
diputados <- diputados |>
  select(-apellido_paterno) |>
  left_join(crosswalk |> select(diputado_id, distrito_insumo = distrito),
            by = "diputado_id")

en_conflicto <- which(!is.na(diputados$distrito_insumo) & !is.na(diputados$distrito_api) &
                        diputados$distrito_insumo != diputados$distrito_api)
if (length(en_conflicto) > 0)
  stop(sprintf(paste0("32_diputados: el distrito del insumo y el de la API difieren en: %s. ",
                      "No se elige entre las dos fuentes en silencio."),
               paste(sprintf("%s (insumo %d, API %d)", diputados$diputado_id[en_conflicto],
                             diputados$distrito_insumo[en_conflicto],
                             diputados$distrito_api[en_conflicto]), collapse = "; ")),
       call. = FALSE)

desde_api <- diputados$diputado_id[is.na(diputados$distrito_insumo) &
                                     !is.na(diputados$distrito_api)]
if (length(desde_api) > 0)
  log_msg(sprintf("Distrito tomado de la API (ids que el insumo no cubre): %s.",
                  paste(desde_api, collapse = ", ")), "WARN", "32_diputados")

diputados <- diputados |>
  mutate(distrito = coalesce(distrito_insumo, distrito_api)) |>
  select(-distrito_insumo, -distrito_api) |>
  left_join(catalogo, by = "distrito")

# ---- Derivar tendencia (constante nombrada; NA si partido no mapeado) --------
diputados <- diputados |>
  mutate(tendencia = tendencia_de_partido(partido_id))

# ---- Validacion de integridad (POLITICA 5.3.8) ------------------------------
n <- nrow(diputados)
log_msg(sprintf("Diputados extraidos: %d", n), origen = "32_diputados")

if (n == 0) stop("32_diputados: roster vacio.")
if (any(is.na(diputados$diputado_id)))
  stop("32_diputados: hay diputado_id NA (llave critica).")
if (anyDuplicated(diputados$diputado_id) > 0)
  stop("32_diputados: hay diputado_id duplicados.")
if (!is.character(diputados$diputado_id))
  stop("32_diputados: diputado_id no es character (invariante de llave).")

# El territorio no puede quedar NA en silencio (C.8): si el roster incorpora un
# reemplazo que el crosswalk no conoce, el paso falla ruidosamente nombrando al
# culpable, y la correccion es regenerar el insumo, nunca fabricar el dato.
sin_distrito <- diputados$diputado_id[is.na(diputados$distrito)]
if (length(sin_distrito) > 0)
  stop(sprintf(paste0("32_diputados: %d diputado(s) sin distrito tras el join: %s. ",
                      "No los cubre el insumo '%s' ni la API trae su distrito. ",
                      "Regenera el insumo con la fase 'gen' del andamio ",
                      "medir_fuente_territorio.R y revisa el diff antes de commitear."),
               length(sin_distrito), paste(sin_distrito, collapse = ", "),
               ARCHIVO_CROSSWALK), call. = FALSE)

fuera_rango <- diputados$diputado_id[diputados$distrito < 1 | diputados$distrito > 28]
if (length(fuera_rango) > 0)
  stop(sprintf("32_diputados: distrito fuera del rango legal 1-28 en: %s.",
               paste(fuera_rango, collapse = ", ")), call. = FALSE)

sin_region <- diputados$diputado_id[is.na(diputados$region)]
if (length(sin_region) > 0)
  stop(sprintf(paste0("32_diputados: %d diputado(s) con distrito pero sin region: %s. ",
                      "El catalogo '%s' no cubre esos distritos."),
               length(sin_region), paste(sin_region, collapse = ", "),
               ARCHIVO_CATALOGO), call. = FALSE)

log_msg(sprintf("Territorio: %d/%d con distrito y region; %d distritos distintos.",
                sum(!is.na(diputados$distrito)), n,
                length(unique(diputados$distrito))), origen = "32_diputados")

sin_partido <- sum(is.na(diputados$partido_id))
if (sin_partido > 0)
  log_msg(sprintf("Aviso: %d diputados sin partido vigente.", sin_partido),
          "WARN", "32_diputados")

sin_tendencia <- sort(unique(diputados$partido_id[is.na(diputados$tendencia) &
                                                    !is.na(diputados$partido_id)]))
if (length(sin_tendencia) > 0)
  log_msg(sprintf("Partidos sin tendencia mapeada (NA): %s",
                  paste(sin_tendencia, collapse = ", ")), "WARN", "32_diputados")

# ---- Persistir ---------------------------------------------------------------
ruta_out <- ruta_salidas("intermedios", "diputados.rds")
# Sello de procedencia: hash del cache crudo del roster (fix sesion 8).
escribir_atomico(diputados, ruta_out, function(o, r) saveRDS(o, r),
                 hash_origen = hash_origen_de(ruta_cache("diputados")))
log_msg(sprintf("Escrito: %s (%d filas)", ruta_out, n), origen = "32_diputados")
