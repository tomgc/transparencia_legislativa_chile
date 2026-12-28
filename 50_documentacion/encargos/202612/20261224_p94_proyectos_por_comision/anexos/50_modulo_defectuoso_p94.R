# Control negativo de la prueba (P-94): una version plausible y equivocada. No es un
# punto de partida. Suma todas las votaciones, cuenta ausencias, compara nombres
# completos de comision y rotula sin exigir mayoria.
TENDENCIAS_ORDEN <- c("izquierda", "centroizquierda", "centro", "centroderecha", "derecha")
codigo_de_boletin <- function(boletin) as.character(as.integer(substring(boletin, 7L)))
primera_comision <- function(tramites) {
  i <- which(grepl("Comisi\u00f3n", tramites$descripcion))
  if (length(i) == 0L) return(NULL)
  nombre <- sub(".*Comisi\u00f3n de ", "", tramites$descripcion[i[1]])
  data.frame(camara = tramites$camara[i[1]], fecha = tramites$fecha[i[1]], articulo = "de", nombre = nombre, clave = nombre)
}
rotulo_comision <- function(filas) {
  if (is.null(filas) || nrow(filas) == 0L) return(NULL)
  cuenta <- sort(table(filas$nombre), decreasing = TRUE)
  list(nombre = paste("Comisi\u00f3n de", names(cuenta)[1]), camara = "C\u00e1mara", n = cuenta[[1]], de = nrow(filas))
}
grupos_por_comision <- function(proyectos_detalle, tramitacion, votos, diputados, desde) {
  votos <- merge(votos, diputados[c("diputado_id", "tendencia")], by = "diputado_id")
  contar <- function(x) lapply(TENDENCIAS_ORDEN, function(t) list(tendencia = t, a_favor = sum(x$sentido == "a_favor" & x$tendencia %in% t), emitidos = sum(x$tendencia %in% t)))
  codigos <- codigo_de_boletin(proyectos_detalle$boletin)
  lapply(unique(codigos), function(k) {
    suyos <- proyectos_detalle$boletin[codigos == k]; v <- votos[votos$boletin %in% suyos & substr(votos$votacion_id, 1, 1) != "", ]
    filas <- do.call(rbind, lapply(tramitacion$tramites[tramitacion$boletin %in% suyos], primera_comision))
    list(codigo = k, comision = rotulo_comision(filas), n_proyectos = length(suyos), n_votados = length(unique(v$boletin)), n_votaciones = length(unique(v$votacion_id)),
         votos_sin_tendencia = 0L, tendencias = contar(v), proyectos = lapply(suyos, function(b) list(boletin = b, votaciones = list())))
  })
}
