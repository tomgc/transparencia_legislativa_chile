# =============================================================================
# 10_grupos_boletin.R - Proyectos por comision (P-94, D73)
# -----------------------------------------------------------------------------
# Agrupa los proyectos por la terminacion de su boletin y, de cada grupo, mide dos
# cosas: en que comision partio la mayoria (el rotulo) y como voto cada tendencia
# sus votaciones en general. La terminacion NO es un tema oficial: ninguna fuente le
# da nombre, y por eso el rotulo es un hecho contado y no una glosa.
#
# Solo define nombres. Recibe tablas y devuelve listas: no toca el disco ni la red.
# Lo llama 30_procesamiento/39_consolidar_json.R, que ya cargo dplyr. Arnes:
# 50_documentacion/andamios/50_verificar_grupos_p94.R.
# =============================================================================

TENDENCIAS_ORDEN <- c("izquierda", "centroizquierda", "centro", "centroderecha", "derecha")

# La unica glosa de la fuente que mide el proyecto y no una parte de el.
.GLOSA_EN_GENERAL <- "General"
# Votaciones del periodo desde las que una fuente sin ninguna en general ya no es un
# periodo que recien empieza, sino una glosa que cambio.
.MIN_VOTACIONES_GUARDA <- 200L

# "18230-13" -> "13". Texto, para no perder el cero de "07". NA si no hay guion.
codigo_de_boletin <- function(boletin) {
  ifelse(grepl("-", boletin, fixed = TRUE), sub("^[^-]*-", "", boletin), NA_character_)
}

# ---- La comision de un proyecto ---------------------------------------------
.UNA_COMISION <- "comisi[o\u00f3\u00d3]n(es)?"
.ENVIO <- paste0("pasa a (las? )?", .UNA_COMISION, "\\b")

.sin_espacios_dobles <- function(x) trimws(gsub("[[:space:]]+", " ", x))

# Primer tramite que envia a comision, en el orden de la tabla. NULL si no hay, o si
# el envio no nombra a ninguna: contarlo inventaria una comision.
primera_comision <- function(tramites) {
  if (is.null(tramites) || nrow(tramites) == 0L) return(NULL)
  textos <- .sin_espacios_dobles(tramites$descripcion)
  i <- which(grepl(.ENVIO, textos, ignore.case = TRUE))[1]
  if (is.na(i)) return(NULL)

  x <- substring(textos[i], regexpr(.ENVIO, textos[i], ignore.case = TRUE))
  x <- sub("^pasa a ", "", x, ignore.case = TRUE)
  x <- sub("\\. .*$", "", x)
  x <- sub(paste0("^((las? )?(", .UNA_COMISION, "|unidas?)\\b ?)+"), "", x, ignore.case = TRUE)
  # Si el envio es a varias comisiones, cuenta la primera.
  x <- sub(paste0("( ?[,;] ?| )(y a las?|y a ", .UNA_COMISION, "|a la de)\\b.*$"), "", x,
           ignore.case = TRUE)

  union <- "^(del|de la|de)\\b ?"
  hay <- regmatches(x, regexpr(union, x, ignore.case = TRUE))
  nombre <- sub("[[:punct:][:space:]]+$", "", sub(union, "", x, ignore.case = TRUE))
  if (!nzchar(nombre)) return(NULL)
  data.frame(
    camara   = tramites$camara[i],
    fecha    = tramites$fecha[i],
    articulo = if (length(hay)) trimws(tolower(hay)) else "de",
    nombre   = nombre,
    clave    = sub("[ ,;].*$", "", tolower(nombre)),
    stringsAsFactors = FALSE
  )
}

.nombre_comision <- function(articulo, nombre) paste("Comisi\u00f3n", articulo, nombre)
.nombre_camara <- function(camara) if (identical(camara, "C.Diputados")) "C\u00e1mara" else "Senado"

# Donde partio un proyecto, para la ficha del grupo. `del_grupo` dice si es la comision del
# rotulo, con la misma regla que la cuenta: la camara y la primera palabra. NULL si la
# tramitacion disponible no lo dice, que no es lo mismo que haber partido en otra.
.partida <- function(comision, clave_del_grupo) {
  if (is.null(comision)) return(NULL)
  # "Comision Especial de ..." no lleva preposicion.
  nombre <- if (comision$clave == "especial") paste("Comisi\u00f3n", comision$nombre)
            else .nombre_comision(comision$articulo, comision$nombre)
  list(nombre = nombre, camara = .nombre_camara(comision$camara),
       del_grupo = identical(.clave_comision(comision), clave_del_grupo))
}

# ---- El rotulo de un grupo --------------------------------------------------
.clave_comision <- function(filas) paste(filas$camara, filas$clave, sep = "|")
# La comision con mas de la mitad de los proyectos de comision conocida, o NULL.
.comision_mayoritaria <- function(filas) {
  if (is.null(filas) || nrow(filas) == 0L) return(NULL)
  cuenta <- table(.clave_comision(filas))
  if (2L * max(cuenta) <= nrow(filas)) NULL else names(which.max(cuenta))
}

# Valores de `x`, del que va primero al ultimo: por `puntos` (si se dan, el maximo
# del valor), luego por frecuencia, luego por la fecha mas reciente y al final por
# orden de caracteres, para que dos corridas elijan siempre lo mismo.
.por_preferencia <- function(x, fecha, puntos = rep(0L, length(x))) {
  v <- unique(x)
  maximo <- function(z) vapply(v, function(k) max(z[x == k]), z[1], USE.NAMES = FALSE)
  ultima <- maximo(ifelse(is.na(fecha), "", fecha))
  v[order(-maximo(as.integer(puntos)), -tabulate(match(x, v)),
          -match(ultima, sort(unique(ultima), method = "radix")), v, method = "radix")]
}

# Una comision es el par camara y clave: la del Senado no se suma a la de la Camara,
# y las variantes de escritura y de epoca de un nombre si se suman. Solo hay rotulo
# con mas de la mitad de los proyectos de comision conocida.
rotulo_comision <- function(filas) {
  mayoritaria <- .comision_mayoritaria(filas)
  if (is.null(mayoritaria)) return(NULL)
  f <- filas[.clave_comision(filas) == mayoritaria, ]
  n <- nrow(f)

  # Una forma son las mismas palabras, sin mirar signos ni mayusculas.
  forma <- .sin_espacios_dobles(gsub("[^[:alnum:]]+", " ", tolower(f$nombre)))
  f <- f[forma == .por_preferencia(forma, f$fecha)[1], ]
  comas <- nchar(gsub("[^,;]", "", f$nombre))
  f <- f[f$nombre == .por_preferencia(f$nombre, f$fecha, comas)[1], ]
  list(
    nombre = .nombre_comision(.por_preferencia(f$articulo, f$fecha)[1], f$nombre[1]),
    camara = .nombre_camara(f$camara[1]),
    n      = n,
    de     = nrow(filas)
  )
}

# ---- Los votos --------------------------------------------------------------
# Cinco filas siempre, en el orden fijo. `votos` son solo votos emitidos.
.contar_tendencias <- function(votos) {
  lapply(TENDENCIAS_ORDEN, function(t) {
    suyos <- votos$sentido[votos$tendencia %in% t]
    list(tendencia = t, a_favor = sum(suyos == "a_favor"), emitidos = length(suyos))
  })
}

# Las votaciones en general del periodo con voto nominal, una fila por votacion y
# proyecto. Se detiene si la fuente dejo de llamarlas como las conocemos: publicar
# ceros seria falso.
.votaciones_en_general <- function(proyectos_detalle, votos, desde) {
  v <- bind_rows(lapply(seq_len(nrow(proyectos_detalle)), function(i) {
    x <- proyectos_detalle$votaciones[[i]]
    if (is.null(x) || nrow(x) == 0L) return(NULL)
    data.frame(boletin = proyectos_detalle$boletin[i], votacion_id = x$votacion_id,
               fecha = substr(x$fecha, 1, 10), quorum = x$quorum_glosa,
               tipo = x$tipo_votacion_glosa, stringsAsFactors = FALSE)
  }))
  if (nrow(v) == 0L) return(data.frame(boletin = character(0), votacion_id = character(0),
                                       fecha = character(0), quorum = character(0)))
  v <- v[which(v$fecha >= desde), ]
  en_general <- v$tipo %in% .GLOSA_EN_GENERAL
  n_periodo <- length(unique(v$votacion_id))
  if (n_periodo >= .MIN_VOTACIONES_GUARDA && !any(en_general))
    stop(sprintf(paste0("grupos_por_comision: ninguna de las %d votaciones desde %s trae la glosa ",
                        "'%s' en tipo_votacion_glosa. La fuente cambio: revisa como llama ahora a ",
                        "la votacion en general."), n_periodo, desde, .GLOSA_EN_GENERAL),
         call. = FALSE)
  v <- v[en_general & v$votacion_id %in% votos$votacion_id, ]
  v <- v[!duplicated(v[c("boletin", "votacion_id")]), ]
  # El id es texto: el largo primero lo ordena como numero.
  v[order(v$fecha, nchar(v$votacion_id), v$votacion_id, method = "radix"),
    c("boletin", "votacion_id", "fecha", "quorum")]
}

# ---- Los grupos -------------------------------------------------------------
# Lista de grupos ordenada por codigo, cada uno con sus proyectos. `desde` es la
# instalacion del periodo vigente ("AAAA-MM-DD").
grupos_por_comision <- function(proyectos_detalle, tramitacion, votos, diputados, desde) {
  en_general <- .votaciones_en_general(proyectos_detalle, votos, desde)

  # La tendencia es la del partido actual. Una fuera de las cinco se trata como
  # ausente: sus votos se cuentan aparte y no se pierden.
  votos <- votos[votos$votacion_id %in% en_general$votacion_id, ]
  resultado_de <- votos[!duplicated(votos$votacion_id), ]
  emitidos <- votos[votos$sentido %in% c("a_favor", "en_contra", "abstencion"), ]
  emitidos$tendencia <- diputados$tendencia[match(emitidos$diputado_id, diputados$diputado_id)]
  sin_tendencia <- !emitidos$tendencia %in% TENDENCIAS_ORDEN

  detalle_votacion <- function(id, fecha, quorum) list(
    votacion_id = id,
    fecha       = fecha,
    quorum      = quorum,
    resultado   = resultado_de$resultado[match(id, resultado_de$votacion_id)],
    tendencias  = .contar_tendencias(emitidos[emitidos$votacion_id == id, ])
  )

  partidas <- lapply(tramitacion$tramites, primera_comision)
  detalle_proyecto <- function(i, clave_del_grupo) {
    boletin <- proyectos_detalle$boletin[i]
    v <- en_general[en_general$boletin == boletin, ]
    suya <- match(boletin, tramitacion$boletin)
    list(
      boletin    = boletin,
      nombre     = proyectos_detalle$nombre[i],
      iniciativa = proyectos_detalle$tipo_iniciativa[i],
      comision   = if (!is.na(suya)) .partida(partidas[[suya]], clave_del_grupo),
      votaciones = lapply(seq_len(nrow(v)), function(k)
        detalle_votacion(v$votacion_id[k], v$fecha[k], v$quorum[k]))
    )
  }

  codigos <- codigo_de_boletin(proyectos_detalle$boletin)
  numero <- as.numeric(sub("-.*$", "", proyectos_detalle$boletin))

  lapply(sort(unique(codigos), method = "radix"), function(codigo) {
    filas <- which(codigos == codigo)
    filas <- filas[order(-numero[filas])]
    boletines <- proyectos_detalle$boletin[filas]
    v <- en_general[en_general$boletin %in% boletines, ]
    suyos <- emitidos$votacion_id %in% v$votacion_id
    partieron <- bind_rows(partidas[tramitacion$boletin %in% boletines])
    list(
      codigo              = codigo,
      comision            = rotulo_comision(partieron),
      n_proyectos         = length(boletines),
      n_votados           = length(unique(v$boletin)),
      n_votaciones        = length(unique(v$votacion_id)),
      votos_sin_tendencia = sum(suyos & sin_tendencia),
      tendencias          = .contar_tendencias(emitidos[suyos, ]),
      proyectos           = lapply(filas, detalle_proyecto, .comision_mayoritaria(partieron))
    )
  })
}
