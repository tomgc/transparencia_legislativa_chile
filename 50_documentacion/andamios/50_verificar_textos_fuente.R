# =============================================================================
# 50_verificar_textos_fuente.R - Arnes de dos textos que la fuente entrega mal (P-116)
# -----------------------------------------------------------------------------
# 1. El detalle de un proyecto dice "Unanime" en votaciones rechazadas: su codigo es 2.
#    Se prueba contra la captura versionada del 2026-11-09 y no solo con datos inventados,
#    porque lo que hay que sostener es que 2 sea rechazo.
# 2. Los nombres con comillas vienen escapados dos veces y se publicaban con el codigo
#    `&quot;` a la vista.
#
# Uso, desde la raiz: Rscript 50_documentacion/andamios/50_verificar_textos_fuente.R
# Sin red y sin escribir nada. Sale con estado 1 si un caso falla.
# =============================================================================

source("10_utils/10_locale.R"); asegurar_locale_utf8("arnes de textos de la fuente")
source("10_utils/10_utils.R"); source("10_utils/10_configuracion.R")

fallas <- 0L; casos <- 0L
caso <- function(nombre, condicion, detalle = "") {
  casos <<- casos + 1L
  ok <- isTRUE(condicion)
  if (!ok) fallas <<- fallas + 1L
  cat(sprintf("%-8s %s%s\n", if (ok) "[ok]" else "[FALLA]", nombre,
              if (!ok && nzchar(detalle)) paste0("\n         ", detalle) else ""))
}
leer <- function(xml) xml2::xml_ns_strip(xml2::read_xml(xml))
# El resultado y lo que se aviso en el camino.
resolver <- function(detalle, votos) {
  r <- NULL; aviso <- utils::capture.output(r <- resultado_de_votaciones(detalle, votos))
  list(r = r, avisa = any(grepl("WARN", aviso, fixed = TRUE)))
}

# ---- Casos armados -------------------------------------------------------------
D <- data.frame(votacion_id = c("10", "11", "12", "13"), resultado_valor = c("1", "2", "2", "1"))
V <- data.frame(votacion_id = c("10", "10", "11"), resultado = c("Aprobado", "Aprobado", "Rechazado"))
x <- resolver(D, V)
caso("el resultado va con el id de su votacion", identical(names(x$r), D$votacion_id))
caso("con voto nominal o sin el, 1 es aprobado y 2 rechazado",
     identical(unname(x$r), c("Aprobado", "Rechazado", "Rechazado", "Aprobado")) && !x$avisa)
x <- resolver(transform(D, resultado_valor = c("1", "0", "2", "1")), V)
caso("un codigo fuera de dominio se avisa, y manda el nominal", x$avisa && identical(unname(x$r[2]), "Rechazado"))
x <- resolver(transform(D, resultado_valor = c("1", "2", "0", NA)), V)
caso("un codigo fuera de dominio sin nominal queda sin dato", x$avisa && all(is.na(x$r[3:4])))
x <- resolver(D, transform(V, resultado = "Aprobado"))
caso("un codigo que el nominal desmiente se avisa y no se usa; el otro sigue sirviendo",
     x$avisa && identical(unname(x$r), c("Aprobado", "Aprobado", NA, "Aprobado")))
D5 <- data.frame(votacion_id = as.character(20:24), resultado_valor = "2")
V5 <- data.frame(votacion_id = as.character(20:23), resultado = c("Aprobado", "Rechazado", "Rechazado", "Rechazado"))
x <- resolver(D5, V5)
caso("una contradiccion suelta se avisa, manda el nominal y el codigo sigue sirviendo",
     x$avisa && identical(unname(x$r[c(1, 5)]), c("Aprobado", "Rechazado")))
x <- resolver(D5, V5[1:2, ])
caso("con la mitad desmentida el codigo ya no se usa", x$avisa && all(is.na(x$r[3:5])))

# ---- La captura versionada -----------------------------------------------------
crudo <- function(nombre) readRDS(file.path("20_insumos", "camara", paste0("20261109_", nombre, "_2026_tope-inf.rds")))
textos <- crudo("detalle_proyectos_xml")$xml
partes <- lapply(textos[!is.na(textos)], function(d) parsear_contenido_proyecto(leer(d)))
detalle <- do.call(rbind, lapply(partes, `[[`, "votaciones"))
votos <- unique(crudo("votos_long")[c("votacion_id", "resultado")])
numero <- function(campo) as.integer(detalle[[campo]])
con_nominal <- detalle$votacion_id %in% votos$votacion_id
mayoria <- numero("total_si") > numero("total_no") + numero("total_abstencion")
rechazo <- detalle$resultado_valor == "2"
x <- resolver(detalle, votos[0, ])
nominal <- votos$resultado[match(detalle$votacion_id, votos$votacion_id)]
caso(sprintf("captura: el codigo coincide con el resultado nominal en %d votaciones", sum(con_nominal)),
     sum(con_nominal & rechazo) > 100L && identical(unname(x$r[con_nominal]), nominal[con_nominal]))
caso(sprintf("captura: ninguna de las %d de codigo 2 tuvo mayoria con quorum simple", sum(rechazo)),
     sum(rechazo) > 100L && !any(rechazo & mayoria & detalle$quorum_glosa == "Qu\u00f3rum Simple"))
caso(sprintf("captura: todas las %d de codigo 1 tuvieron mayoria", sum(!rechazo)), all(mayoria[!rechazo]))
caso("captura: la glosa de la fuente sigue equivocada (si no, este arnes ya no hace falta)",
     all(detalle$resultado_glosa[rechazo] == "Un\u00e1nime"))
caso("captura: sin avisos con los datos de verdad", !resolver(detalle, votos)$avisa)

# ---- Comillas escapadas dos veces ----------------------------------------------
nombre <- function(texto) parsear_contenido_proyecto(leer(paste0("<ProyectoLey><Nombre>", texto, "</Nombre></ProyectoLey>")))$nombre
caso("un nombre escapado dos veces queda con sus comillas",
     identical(nombre("Aprueba el &amp;quot;Acuerdo&amp;quot; de 2024"), "Aprueba el \"Acuerdo\" de 2024"))
caso("uno escapado una vez no cambia", identical(nombre("Aprueba el &quot;Acuerdo&quot;"), "Aprueba el \"Acuerdo\""))
caso("un ampersand corriente no cambia", identical(nombre("Salud &amp; vida"), "Salud & vida"))
caso("un nombre vacio sigue siendo NA", is.na(nombre(" ")))
nombres <- unlist(lapply(partes, `[[`, "nombre"))
caso(sprintf("captura: ninguno de los %d nombres trae una entidad a la vista", length(nombres)),
     length(nombres) > 500L && !any(grepl("&#?[A-Za-z0-9]+;", nombres)))

# ---- El paso 39 lo usa -----------------------------------------------------------
# Se lee el codigo y no el texto: un comentario no cuenta. Se buscan los campos `resultado = `
# de cada lista que arma el paso.
campos <- character(0)
recorrer <- function(e) {
  if (!is.call(e) && !is.expression(e)) return(invisible())
  if (is.call(e) && identical(e[[1]], quote(list)) && "resultado" %in% names(e))
    campos <<- c(campos, paste(deparse(e[["resultado"]]), collapse = ""))
  for (parte in as.list(e)) if (!missing(parte)) recorrer(parte)
}
recorrer(parse("30_procesamiento/39_consolidar_json.R", encoding = "UTF-8"))
caso("el paso 39 publica ese resultado por votacion",
     sum(grepl("RESULTADO_DE[vv$votacion_id[k]]", campos, fixed = TRUE)) == 1L, paste(campos, collapse = " | "))
caso("ningun campo del paso 39 publica la glosa", !any(grepl("resultado_glosa", campos, fixed = TRUE)))

cat(sprintf("\n%d casos, %d fallas.\n", casos, fallas))
quit(save = "no", status = if (fallas > 0L) 1L else 0L)
