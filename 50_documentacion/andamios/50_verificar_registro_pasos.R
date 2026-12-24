# =============================================================================
# 50_verificar_registro_pasos.R - Arnes de la guarda del registro de pasos (P-93)
# -----------------------------------------------------------------------------
# verificar_registro_pasos() corre PRIMERO en run_all(): si se equivoca detiene el
# pipeline y con el, el refresh. Reemplaza a 50_verificar_localizador_p100.R, que
# probaba el recorrido del arbol de sintaxis que D71 elimino.
#
# Dos bloques: que las rutas de captura declaradas sean las que cada paso usa, y que
# la guarda se detenga ante cada forma de desincronizar el registro.
#
# Uso, desde la raiz: Rscript 50_documentacion/andamios/50_verificar_registro_pasos.R
# Sin red y sin escribir nada. Sale con estado 1 si un caso falla.
# =============================================================================

suppressPackageStartupMessages(library(dplyr))
source("00_run_all.R")

fallas <- 0L; casos <- 0L
caso <- function(nombre, condicion, detalle = "") {
  casos <<- casos + 1L
  ok <- isTRUE(condicion)
  if (!ok) fallas <<- fallas + 1L
  cat(sprintf("%-8s %s%s\n", if (ok) "[ok]" else "[FALLA]", nombre,
              if (!ok && nzchar(detalle)) paste0("\n         ", detalle) else ""))
}
# "" si la guarda pasa, o el mensaje de su stop().
guarda <- function(...) tryCatch({ verificar_registro_pasos(...); "" },
                                 error = function(e) conditionMessage(e))
sin_id <- function(pasos, id) Filter(function(p) p$id != id, pasos)

# ---- Rutas de captura --------------------------------------------------------
corte <- "2026-11-09"; en_camara <- function(...) file.path("20_insumos", "camara", ...)
relativa <- function(r) sub(paste0("^", ROOT, "/"), "", r)
esperadas <- list(
  "32" = en_camara("20261109_diputados.rds"),
  "33" = en_camara(c("20261109_periodo_legislativo.rds", "20261109_asistencia_nominal_2026_tope-inf.rds")),
  "34" = en_camara("20261109_votos_long_2026_tope-inf.rds"),
  "35" = en_camara("20261109_proyectos_long_2026_tope-inf.rds"),
  "36" = en_camara("20261109_detalle_proyectos_xml_2026_tope-inf.rds"),
  "37" = file.path("20_insumos", "senado", "20261109_tramitacion_sil_2026_tope-inf.rds"))
for (id in names(esperadas)) {
  r <- relativa(capturas_crudas_de_paso(as.integer(id), corte = corte))
  caso(sprintf("captura del paso %s: la ruta esperada, y existe en el corte %s", id, corte),
       identical(r, esperadas[[id]]) && all(file.exists(r)), paste(r, collapse = ", "))
}
r <- tryCatch({ capturas_crudas_de_paso(39L); "" }, error = conditionMessage)
caso("un paso sin captura declarada se detiene y se nombra", grepl("el paso 39 no declara", r), r)

# ---- Registro ----------------------------------------------------------------
caso("el registro real esta sincronizado", guarda(PASOS) == "", guarda(PASOS))
real <- names(CAPTURAS_POR_PASO)
for (id in c(32L, 35L, 37L)) {
  r <- guarda(PASOS, capturas = setdiff(real, as.character(id)))
  caso(sprintf("falta el paso %d en CAPTURAS_POR_PASO", id),
       grepl(sprintf("paso %d: NO registrado en CAPTURAS_POR_PASO", id), r) && grepl("1 incoherencia", r), r)
}
r <- guarda(PASOS, extraccion = sin_id(PASOS_EXTRACCION, 37L))
caso("falta un paso en PASOS_EXTRACCION", grepl("paso 37: NO registrado en PASOS_EXTRACCION", r), r)
r <- guarda(PASOS, intermedios = setdiff(INTERMEDIOS_PIPELINE, "tramitacion"))
caso("falta un intermedio en INTERMEDIOS_PIPELINE", grepl("paso 37: NO registrado en INTERMEDIOS_PIPELINE", r), r)
r <- guarda(c(PASOS, list(list(id = 38L, ruta = "x.R"))))
caso("un paso nuevo sin registrar no pasa inadvertido", grepl("paso 38: NO registrado", r), r)
r <- guarda(PASOS, capturas = c(real, "38"))
caso("una captura de un paso que no existe", grepl("paso 38: esta en CAPTURAS_POR_PASO pero no existe", r), r)
r <- guarda(PASOS, intermedios = c(INTERMEDIOS_PIPELINE, "huerfano"))
caso("un intermedio que ningun paso declara", grepl("intermedio 'huerfano'", r), r)
r <- guarda(PASOS, capturas = c(real, "39"))
caso("un paso exceptuado que igual declara captura", grepl("paso 39: declarado SIN intermedio", r), r)
r <- guarda(PASOS, excepciones = c(PASOS_SIN_INTERMEDIO, 50L))
caso("una excepcion de un paso que no existe", grepl("paso 50: figura en PASOS_SIN_INTERMEDIO", r), r)
r <- guarda(PASOS, capturas = c(real, "32"))
caso("una entrada repetida se denuncia (la segunda no la leeria nadie)", grepl("'32' esta repetida", r), r)
r <- guarda(PASOS, capturas = c(real, ""))
caso("una entrada sin nombre se denuncia", grepl("esta repetida o no es un id", r), r)
r <- guarda(PASOS, capturas = NULL)
caso("un registro de capturas vacio nombra a los seis pasos", grepl("6 incoherencia", r), r)

cat(sprintf("\n%d casos, %d fallas.\n", casos, fallas))
quit(save = "no", status = if (fallas > 0) 1L else 0L)
