# =============================================================================
# 50_verificar_grupos_p94.R - Arnes de los proyectos por comision (P-94, D73)
# -----------------------------------------------------------------------------
# El portal publica como voto cada tendencia los proyectos de cada grupo, y esas
# cifras se pueden citar. Un error aqui no se ve: el JSON sale igual de ordenado con
# las ausencias sumadas o con dos comisiones distintas contadas como una.
#
# Tres bloques, con datos inventados: la comision de un proyecto, el rotulo del
# grupo y los votos con la forma de lo que se publica. Cada caso existe porque hay
# una version equivocada del calculo que lo hace fallar.
#
# Uso, desde la raiz: Rscript 50_documentacion/andamios/50_verificar_grupos_p94.R
#   --modulo=<ruta.R>  prueba otra version del calculo (para ver fallar al arnes)
# Sin red y sin escribir nada. Sale con estado 1 si un caso falla.
# =============================================================================

source("10_utils/10_locale.R"); asegurar_locale_utf8("50_verificar_grupos_p94")
suppressPackageStartupMessages(library(dplyr))
pedido <- grep("^--modulo=", commandArgs(trailingOnly = TRUE), value = TRUE)
source(if (length(pedido)) sub("^--modulo=", "", pedido[1]) else "10_utils/10_grupos_boletin.R")

fallas <- 0L; casos <- 0L
# `condicion` se evalua aqui dentro: un error del modulo es una falla y no un corte.
caso <- function(nombre, condicion, detalle = NULL) {
  casos <<- casos + 1L
  ok <- tryCatch(isTRUE(condicion), error = function(e) FALSE)
  if (!ok) fallas <<- fallas + 1L
  visto <- if (ok) "" else tryCatch(paste(unlist(detalle), collapse = " | "), error = conditionMessage)
  cat(sprintf("%-8s %s%s\n", if (ok) "[ok]" else "[FALLA]", nombre,
              if (nzchar(visto)) paste0("\n         ", substr(visto, 1, 300)) else ""))
}

# ---- La comision de un proyecto ----------------------------------------------
tramites <- function(descripcion, camara = "C.Diputados", fecha = "2026-04-01")
  data.frame(fecha = fecha, camara = camara, descripcion = descripcion, stringsAsFactors = FALSE)
leida <- function(...) { r <- primera_comision(tramites(c(...))); if (is.null(r)) "NULL" else c(r$articulo, r$nombre, r$clave) }
textos <- list(
  "sin adornos, con el punto del final" = c("Cuenta de proyecto . Pasa a Comisión de Pesca.", "de", "Pesca", "pesca"),
  "articulo femenino" = c("Pasa a Comisión de la Mujer", "de la", "Mujer", "mujer"),
  "articulo contraido" = c("Pasa a Comisión del Deporte", "del", "Deporte", "deporte"),
  "sin articulo" = c("Pasa a Comisión Zonas Extremas y Antártica", "de", "Zonas Extremas y Antártica", "zonas"),
  "mayusculas, sin tilde y con «la»" = c("PASA A LA COMISION DE MINERÍA", "de", "MINERÍA", "minería"),
  "plural y unidas" = c("Pasa a Comisiones Unidas de Salud, y de Trabajo", "de", "Salud, y de Trabajo", "salud"),
  "la palabra repetida" = c("Pasa a Comisión Comisión de Cultura", "de", "Cultura", "cultura"),
  "espacios repetidos" = c("Pasa  a  Comisión de  Obras   Públicas", "de", "Obras Públicas", "obras"),
  "lo que sigue a un punto no es el nombre" = c("Pasa a Comisión de Familia. Se remite a la Corte Suprema", "de", "Familia", "familia"),
  "varias: «, y a la Comisión»" = c("Pasa a Comisión de Hacienda, y a la Comisión de Salud", "de", "Hacienda", "hacienda"),
  "varias: «y a Comisión»" = c("Pasa a Comisión de Hacienda y a Comisión de Salud", "de", "Hacienda", "hacienda"),
  "varias: «; y a las comisiones»" = c("Pasa a Comisión de Hacienda; y a las comisiones de Salud y Trabajo", "de", "Hacienda", "hacienda"),
  "varias: «, a la de»" = c("Pasa a Comisión de Hacienda, a la de Salud y a la de Trabajo", "de", "Hacienda", "hacienda"),
  "la coma y el punto y coma internos se conservan" = c("Pasa a Comisión de Economía; Pymes, Consumo y Turismo", "de", "Economía; Pymes, Consumo y Turismo", "economía"))
for (n in names(textos)) caso(paste("comision:", n), identical(leida(textos[[n]][1]), textos[[n]][2:4]), leida(textos[[n]][1]))
caso("comision: manda el primer envio de la tabla, no el mas antiguo", {
  r <- primera_comision(rbind(tramites("Pasa a Sala", "Senado"), tramites("Pasa a Comisión de Salud", "Senado", "2026-05-01"),
                              tramites("Pasa a Comisión de Pesca", fecha = "2020-01-01")))
  identical(c(r$clave, r$camara, r$fecha), c("salud", "Senado", "2026-05-01")) })
caso("comision: sin envio, sin tramites o sin nombre, ninguna",
     is.null(primera_comision(tramites(c("Ingreso de proyecto .", "Pasa a Sala")))) &&
       is.null(primera_comision(tramites("x")[0, ])) && is.null(primera_comision(NULL)) &&
       is.null(primera_comision(tramites("Pasa a Comisión. Cuenta."))))
caso("terminacion: es texto, conserva el cero y no se inventa sin guion",
     identical(codigo_de_boletin(c("16111-07", "981-25", "16111")), c("07", "25", NA)), codigo_de_boletin(c("16111-07", "981-25", "16111")))

# ---- El rotulo ----------------------------------------------------------------
partio <- function(nombre, veces, camara = "C.Diputados", articulo = "de", fecha = "2025-01-01")
  data.frame(camara = camara, fecha = fecha, articulo = articulo, nombre = rep(nombre, veces),
             clave = tolower(sub("[ ,;].*$", "", nombre)), stringsAsFactors = FALSE)
rotulo <- function(...) tryCatch({
  r <- rotulo_comision(rbind(...)); if (is.null(r)) "sin rotulo" else paste(r$nombre, r$camara, r$n, r$de, sep = "|")
}, error = conditionMessage)
rotulos <- list(
  list("la mayoria nombra", rotulo(partio("Pesca", 2), partio("Salud", 1)), "Comisión de Pesca|Cámara|2|3"),
  list("la mitad exacta no alcanza", rotulo(partio("Pesca", 2), partio("Salud", 1), partio("Cultura", 1)), "sin rotulo"),
  list("la mas frecuente sin mayoria no alcanza", rotulo(partio("Pesca", 3), partio("Salud", 2), partio("Cultura", 2)), "sin rotulo"),
  list("las epocas de un nombre son una comision", rotulo(partio("Salud Pública", 2), partio("Salud y Bienestar", 1), partio("Pesca", 2)), "Comisión de Salud Pública|Cámara|3|5"),
  list("la del Senado no se suma", rotulo(partio("Salud", 3), partio("Salud", 2, "Senado")), "Comisión de Salud|Cámara|3|5"),
  list("la del Senado no completa la mayoria", rotulo(partio("Salud", 2), partio("Salud", 1, "Senado"), partio("Pesca", 1)), "sin rotulo"),
  list("si es del Senado, lo dice", rotulo(partio("Salud", 2, "Senado"), partio("Salud", 1)), "Comisión de Salud|Senado|2|3"),
  list("el nombre sale de las filas de su camara", rotulo(partio("Salud Pública", 3), partio("Salud", 2, "Senado", fecha = "2026-01-01")), "Comisión de Salud Pública|Cámara|3|5"),
  list("signos y mayusculas no separan formas, y gana la de mas comas", rotulo(partio("Salud Deporte y Ocio", 2), partio("SALUD, Deporte y Ocio", 1), partio("Salud y Vida", 2)), "Comisión de SALUD, Deporte y Ocio|Cámara|5|5"),
  list("con las mismas comas, la escritura mas frecuente", rotulo(partio("Salud,Ocio", 1, fecha = "2026-01-01"), partio("Salud, Ocio", 2)), "Comisión de Salud, Ocio|Cámara|3|3"),
  list("entre formas empatadas, la mas reciente", rotulo(partio("Salud y Vida", 2, fecha = "2026-02-01"), partio("Salud, Ocio", 2)), "Comisión de Salud y Vida|Cámara|4|4"),
  list("el articulo se conserva", rotulo(partio("Mujer", 1, articulo = "de la")), "Comisión de la Mujer|Cámara|1|1"),
  list("sin proyectos con comision conocida", rotulo(partio("x", 1)[0, ]), "sin rotulo"))
for (r in rotulos) caso(paste("rotulo:", r[[1]]), identical(r[[2]], r[[3]]), r[[2]])

# ---- Los votos y la forma ------------------------------------------------------
eventos <- function(id, fecha, tipo = "General", quorum = "Quórum Simple") data.frame(
  votacion_id = id, fecha = paste0(fecha, "T12:00:00"), tipo_votacion_glosa = tipo, quorum_glosa = quorum,
  resultado_glosa = "Unánime", stringsAsFactors = FALSE)
ninguno <- eventos("0", "2026-01-01")[0, ]
proyectos <- tibble(
  boletin = c("9900-05", "15000-05", "15001-05", "15002-08"),
  nombre = c("Antiguo", "Votado dos veces", "Sin votar", "De otro grupo"),
  tipo_iniciativa = c("Moción", "Mensaje", "Moción", "Moción"),
  votaciones = list(
    # 301 es del dia de la instalacion; 300, de la vispera.
    rbind(eventos("301", "2026-03-11"), eventos("300", "2026-03-10")),
    # Una en general sin voto nominal (999) y tres que no son en general.
    rbind(eventos("1000", "2026-04-02", quorum = "Quórum Calificado"), eventos("303", "2026-04-02"),
          eventos("304", "2026-04-02", "Particular"), eventos("305", "2026-04-02", "Única"),
          eventos("306", "2026-04-02", "Admisibilidad"), eventos("999", "2026-04-02")),
    ninguno, ninguno))
tramitacion <- tibble(boletin = rev(proyectos$boletin), tramites = list(
  tramites("x")[0, ], tramites("Pasa a Comisión de Hacienda"), tramites("Pasa a Comisión de Salud", "Senado"),
  tramites("Pasa a Comisión de Hacienda")))
personas <- tibble(diputado_id = c("1", "2", "3", "4", "5", "6"),
                   tendencia = c("izquierda", "izquierda", "centro", "derecha", NA, "otra"))
nominal <- function(id, boletin, sentido, resultado = "Aprobado") tibble(
  votacion_id = id, boletin = boletin, resultado = resultado,
  diputado_id = c("1", "2", "3", "4", "5", "6", "77"), sentido = sentido)
todos <- function(s) rep(s, 7)
votos <- bind_rows(
  nominal("301", "9900-05", c("a_favor", "en_contra", "abstencion", "no_vota", "a_favor", "no_vota", "no_vota")),
  nominal("303", "15000-05", c("a_favor", "a_favor", "dispensado", "en_contra", "en_contra", "a_favor", "abstencion"), "Rechazado"),
  nominal("1000", "15000-05", c("no_vota", "a_favor", "a_favor", "a_favor", "no_vota", "no_vota", "no_vota")),
  bind_rows(lapply(c("300", "304", "305", "306"), function(i) nominal(i, "15000-05", todos("a_favor")))))
calcular <- function(p = proyectos, t = tramitacion, v = votos, d = personas) grupos_por_comision(p, t, v, d, "2026-03-11")
celdas <- function(x) paste(vapply(x$tendencias, function(t) paste0(t$a_favor, "/", t$emitidos), ""), collapse = " ")
json <- function(x) as.character(jsonlite::toJSON(x, auto_unbox = TRUE, null = "null", na = "null"))
g <- tryCatch(calcular(), error = function(e) { cat("calcular():", conditionMessage(e), "\n"); NULL })
a <- if (length(g)) g[[1]]; b <- if (length(g) > 1L) g[[2]]

caso("votos: entran las en general, del periodo y con voto nominal", identical(c(a$n_proyectos, a$n_votados, a$n_votaciones), c(3L, 2L, 3L)),
     c(a$n_proyectos, a$n_votados, a$n_votaciones))
caso("votos: a favor y emitidos de cada tendencia, sin ausencias", celdas(a) == "4/5 0/0 1/2 0/0 1/2", celdas(a))
caso("votos: los de quien no tiene tendencia, tiene otra o no esta en el padron se cuentan aparte", identical(a$votos_sin_tendencia, 4L), a$votos_sin_tendencia)
caso("votos: ningun voto emitido se pierde", {
  entran <- votos$votacion_id %in% c("301", "303", "1000") & votos$sentido %in% c("a_favor", "en_contra", "abstencion")
  sum(vapply(a$tendencias, `[[`, 1L, "emitidos")) + a$votos_sin_tendencia == sum(entran) })
caso("votos: un grupo sin votaciones trae ceros", b$n_votaciones == 0L && b$n_votados == 0L && celdas(b) == "0/0 0/0 0/0 0/0 0/0", celdas(b))
caso("votos: una votacion repetida en la fuente cuenta una vez", {
  p <- proyectos; p$votaciones[[1]] <- p$votaciones[[1]][c(1, 1, 2), ]; identical(json(calcular(p = p)), json(g)) })
caso("votos: sin ningun voto nominal, los proyectos siguen", {
  x <- calcular(v = votos[0, ]); identical(vapply(x, `[[`, 1L, "n_proyectos"), c(3L, 1L)) && all(vapply(x, `[[`, 1L, "n_votaciones") == 0L) })
sin_general <- function(n) { p <- proyectos; p$votaciones <- list(eventos(as.character(5000 + seq_len(n)), "2026-05-01", "En General"), ninguno, ninguno, ninguno)
  tryCatch({ calcular(p = p); "" }, error = conditionMessage) }
caso("guarda: 200 votaciones y ninguna en general detiene y nombra la glosa", grepl("'General'", sin_general(200), fixed = TRUE), sin_general(200))
caso("guarda: con 199 no se detiene", sin_general(199) == "", sin_general(199))
caso("guarda: las anteriores al periodo no cuentan", {
  p <- proyectos; p$votaciones <- list(eventos(as.character(5000 + 1:300), "2026-01-15", "Particular"), ninguno, ninguno, ninguno); is.list(calcular(p = p)) })

caso("forma: un grupo por terminacion, en orden", identical(vapply(g, `[[`, "", "codigo"), c("05", "08")))
caso("forma: las claves del grupo, en su orden", identical(names(a), c("codigo", "comision", "n_proyectos", "n_votados",
     "n_votaciones", "votos_sin_tendencia", "tendencias", "proyectos")) && identical(names(a), names(b)), names(a))
caso("forma: el rotulo cuenta los proyectos con comision, y sin ninguna es null",
     identical(paste(unlist(a$comision), collapse = "|"), "Comisión de Hacienda|Cámara|2|3") && is.null(b$comision) &&
       grepl('"codigo":"08","comision":null', json(g), fixed = TRUE), a$comision)
donde <- function(textos, camaras = "C.Diputados") {
  p <- tibble(boletin = sprintf("%d-05", seq_along(textos)), nombre = "x", tipo_iniciativa = "Moción", votaciones = list(ninguno))
  t <- tibble(boletin = p$boletin, tramites = Map(tramites, textos, camaras))
  x <- tryCatch(calcular(p = p, t = t[-length(textos), ])[[1]], error = function(e) NULL)
  rev(vapply(x$proyectos, function(q) if (is.null(q$comision)) "null" else paste(unlist(q$comision), collapse = "|"), "")) }
d <- donde(c("Pasa a Comisión de Salud Pública", "Pasa a Comisión de Salud", "Pasa a Comisión de Salud", "Pasa a Comisión de Salud", "Pasa a Comisión del Deporte",
             "Pasa a Comisión Especial Mixta de Presupuestos", "Ingreso de proyecto", "Pasa a Comisión de Salud"),
           c("C.Diputados", "C.Diputados", "C.Diputados", "C.Diputados", "Senado", "C.Diputados", "C.Diputados", "C.Diputados"))
caso("proyecto: otro nombre de la misma comision es la del grupo", identical(d[1:2], c("Comisión de Salud Pública|Cámara|TRUE", "Comisión de Salud|Cámara|TRUE")), d)
caso("proyecto: el articulo se conserva, y «Especial» no lleva preposicion",
     identical(d[5:6], c("Comisión del Deporte|Senado|FALSE", "Comisión Especial Mixta de Presupuestos|Cámara|FALSE")), d)
caso("proyecto: sin envio a comision o sin tramitacion, null", identical(d[7:8], c("null", "null")), d)
d <- donde(c("Pasa a Comisión de Salud", "Pasa a Comisión de Salud", "Pasa a Comisión de Salud", "x"), c("Senado", "C.Diputados", "C.Diputados", "Senado"))
caso("proyecto: la del Senado no es la del grupo si el rotulo es de la Camara", identical(d[1:2], c("Comisión de Salud|Senado|FALSE", "Comisión de Salud|Cámara|TRUE")), d)
d <- donde(c("Pasa a Comisión de Salud", "Pasa a Comisión de Pesca", "x"))
caso("proyecto: en un grupo sin rotulo, ninguna es la del grupo", identical(d[1:2], c("Comisión de Salud|Cámara|FALSE", "Comisión de Pesca|Cámara|FALSE")), d)
caso("forma: las cinco tendencias, en el orden fijo",
     all(vapply(g, function(x) identical(vapply(x$tendencias, `[[`, "", "tendencia"), TENDENCIAS_ORDEN), NA)) &&
       identical(TENDENCIAS_ORDEN, c("izquierda", "centroizquierda", "centro", "centroderecha", "derecha")))
caso("forma: proyectos por numero de boletin, de mayor a menor",
     identical(vapply(a$proyectos, `[[`, "", "boletin"), c("15001-05", "15000-05", "9900-05")), vapply(a$proyectos, `[[`, "", "boletin"))
caso("forma: las claves del proyecto y su iniciativa", identical(names(a$proyectos[[2]]), c("boletin", "nombre", "iniciativa", "comision", "votaciones")) &&
       a$proyectos[[2]]$iniciativa == "Mensaje" && a$proyectos[[2]]$nombre == "Votado dos veces")
caso("forma: votaciones por fecha y luego por id, como numero",
     identical(vapply(a$proyectos[[2]]$votaciones, `[[`, "", "votacion_id"), c("303", "1000")))
caso("forma: el detalle de una votacion, con el resultado de los votos y no la glosa", {
  v <- a$proyectos[[2]]$votaciones[[1]]
  identical(names(v), c("votacion_id", "fecha", "quorum", "resultado", "tendencias")) && v$fecha == "2026-04-02" &&
    v$quorum == "Quórum Simple" && v$resultado == "Rechazado" && celdas(v) == "2/2 0/0 0/0 0/0 0/1" }, a$proyectos[[2]]$votaciones[[1]])
caso("forma: sin votaciones, la lista es [] y no null", grepl('"boletin":"15001-05","nombre":"Sin votar","iniciativa":"Moción","comision":{"nombre":"Comisión de Hacienda","camara":"Cámara","del_grupo":true},"votaciones":[]', json(g), fixed = TRUE))
caso("forma: el orden de las tablas de entrada no cambia ni un byte",
     identical(json(calcular(proyectos[4:1, ], tramitacion[c(2, 4, 1, 3), ], votos[rev(seq_len(nrow(votos))), ], personas[6:1, ])), json(g)))

cat(sprintf("\ncasos: %d | fallas: %d\n", casos, fallas))
quit(save = "no", status = if (fallas > 0) 1L else 0L)
