# =============================================================================
# 10_diff_conteos.R
# -----------------------------------------------------------------------------
# Proposito: Comparar DOS versiones del output JSON (indice + perfiles) y
#            reportar diferencias en los conteos clave, como compuerta de
#            sanidad ANTES de publicar un refresh (ver
#            50_documentacion/activa/50_procedimiento_actualizacion.md, paso 4).
#            Utilidad de verificacion, NO un paso del pipeline (no va en
#            00_run_all). Reusable: se sourcea (define diff_conteos_json) o se
#            corre standalone con dos rutas.
# Uso (sourced):
#   source(here::here("10_utils", "10_diff_conteos.R"))
#   diff_conteos_json("40_salidas/_json_previo", "40_salidas/json")
# Uso (standalone):
#   Rscript 10_utils/10_diff_conteos.R <dir_json_A> <dir_json_B>
# Cada <dir_json_*> es un directorio de salida con perfiles/<id>.json (y,
# opcionalmente, indice_diputados.json).
# Autor:     Tomás González (encargo corte temporal, sesion 4)
# Creado:    2026-07-10
# =============================================================================

# ---- Cargar utilidades (para instalar_si_falta y %||%) ----------------------
source(file.path(rprojroot::find_root(rprojroot::has_file(".here")),
                 "10_utils", "10_utils.R"))
instalar_si_falta(c("jsonlite"))

# ---- Guarda de locale UTF-8 (P-59, POLITICA 5.2bis) -------------------------
# Punto de arranque PROPIO: este archivo NO carga 10_configuracion.R y el
# workflow lo invoca suelto (refresh-semanal.yml:88). Su salida de texto termina
# en resumen_diff.txt, que el workflow concatena en commit_msg.txt y usa como
# mensaje de commit y como cuerpo del PR: sin esta guarda, una corrida con
# LC_CTYPE=C podria escribir ese texto escapado en el historial del repositorio.
# La ruta se resuelve como ya lo hace este archivo, con rprojroot.
source(file.path(rprojroot::find_root(rprojroot::has_file(".here")),
                 "10_utils", "10_locale.R"))
asegurar_locale_utf8("10_diff_conteos")

# ---- Contar los conteos clave de un directorio de salida JSON ---------------
# Devuelve un vector nombrado (integer) con: total de perfiles, total de
# votaciones, total de mociones/proyectos, y el split de votos con/sin proyecto
# (trazabilidad voto->proyecto). Llaves de conteo estables (para el diff).
contar_conteos_json <- function(dir_json) {
  pdir <- file.path(dir_json, "perfiles")
  if (!dir.exists(pdir))
    stop(sprintf("10_diff_conteos: no existe el directorio de perfiles '%s'.", pdir),
         call. = FALSE)
  files <- list.files(pdir, pattern = "[.]json$", full.names = TRUE)
  # Una fila por perfil: el gate compara persona a persona (P-113) y los totales
  # salen de sumar la tabla.
  # Y ademas QUE sesiones y QUE votaciones hay publicadas (D70): una suma que sube
  # puede esconder que falten algunas.
  llaves <- function(lista, campo)
    as.character(unlist(lapply(lista, function(e) e[[campo]]), use.names = FALSE))
  sesiones <- character(0); votaciones <- character(0)
  por_perfil <- do.call(rbind, lapply(files, function(f) {
    p <- jsonlite::fromJSON(f, simplifyVector = FALSE)
    sesiones   <<- union(sesiones, llaves(p$asistencia$sesiones, "sesion_id"))
    votaciones <<- union(votaciones, llaves(p$votaciones$votos, "votacion_id"))
    con <- sum(!vapply(p$votaciones$votos, function(v) is.null(v$proyecto), logical(1)))
    data.frame(id = sub("[.]json$", "", basename(f)),
               votaciones = as.integer(p$votaciones$n_votaciones %||% 0L),
               mociones   = as.integer(p$proyectos$n_proyectos %||% 0L),
               votos_con_proyecto = as.integer(con),
               votos_sin_proyecto = length(p$votaciones$votos) - as.integer(con),
               # Partido que falta clasificar en MAPA_PARTIDO_TENDENCIA (D68). IND no
               # es un partido y va sin tendencia a proposito.
               sin_clasificar = if (is.null(p$perfil$tendencia) &&
                                    !identical(p$perfil$partido$id, "IND"))
                 p$perfil$partido$id %||% "sin militancia" else NA_character_,
               en_ejercicio = !identical(p$perfil$en_ejercicio, FALSE),
               # Solo los ceses que declaro la fuente; uno estimado si puede corregirse.
               cesa_el = if (isTRUE(p$perfil$cesa_estimada)) NA_character_ else
                 p$perfil$cesa_el %||% NA_character_,
               stringsAsFactors = FALSE)
  }))
  if (is.null(por_perfil))
    por_perfil <- data.frame(id = character(0), votaciones = integer(0), mociones = integer(0),
                             votos_con_proyecto = integer(0), votos_sin_proyecto = integer(0),
                             sin_clasificar = character(0), en_ejercicio = logical(0),
                             cesa_el = character(0))
  # ---- Entidad `proyecto` (P-66 acto b) --------------------------------------
  # Segundo directorio de salida. Se cuenta por CONTENIDO (>=1 tramite), no por
  # presencia del bloque: `tramitacion` viene siempre y contar su existencia daria
  # el total del universo en vez de la cobertura real. Es la misma trampa que el
  # acto A midio en el nodo `leynro` (presente en 427, con dato en 28).
  # NA_integer_ y no 0 cuando el directorio no existe: son dos estados distintos.
  # "no hay entidad proyecto en esta version" no es "hay 0 proyectos con
  # tramitacion", y colapsarlos haria que la primera corrida se leyera como una
  # caida catastrofica de la metrica.
  pdir <- file.path(dir_json, "proyectos")
  proy_con_tram <- NA_integer_
  tramitacion_al <- character(0)
  if (dir.exists(pdir)) {
    pfiles <- list.files(pdir, pattern = "[.]json$", full.names = TRUE)
    n <- 0L
    for (f in pfiles) {
      p <- jsonlite::fromJSON(f, simplifyVector = FALSE)
      # Sin %||%: ese helper del proyecto hace is.na(a) sobre el objeto entero y
      # no esta vectorizado, asi que con una lista de N tramites aborta la
      # corrida. La comprobacion explicita es equivalente y no depende de eso.
      tr <- p$tramitacion$tramites
      if (!is.null(tr) && length(tr) > 0) {
        n <- n + 1L
        al <- p$metadatos$tramitacion_al
        if (!is.null(al)) tramitacion_al <- c(tramitacion_al, al)
      }
    }
    proy_con_tram <- n
  }

  totales <- c(perfiles           = length(files),
               sesiones           = length(sesiones),
               votaciones         = sum(por_perfil$votaciones),
               mociones           = sum(por_perfil$mociones),
               votos_con_proyecto = sum(por_perfil$votos_con_proyecto),
               votos_sin_proyecto = sum(por_perfil$votos_sin_proyecto),
               proyectos_con_tramitacion = proy_con_tram)
  attr(totales, "por_perfil")     <- por_perfil
  attr(totales, "tramitacion_al") <- tramitacion_al
  attr(totales, "publicado")      <- list(sesiones = sesiones, votaciones = votaciones)
  totales
}

# Metricas acumulativas / de calidad que NUNCA deben CAER en un refresh sano (el
# corpus de la API solo crece): una caida indica perdida de datos o regresion
# del join voto->proyecto. votos_sin_proyecto se REPORTA pero no gatea (una caida
# ahi es mejora -> mas votos trazados a su proyecto, no perdida).
# P-113: se suman solo los perfiles que estan en las DOS versiones: el ingreso de
# otra persona no puede tapar una perdida real en las demas.
# La baja de UNA persona se reporta y no detiene: entre los cortes 2026-08-31 y
# 2026-09-14 una persona paso a tener una mocion menos, y era dato de la fuente.
METRICAS_GATE <- c("votaciones", "mociones", "votos_con_proyecto")

# Ningun perfil publicado sale del portal (decision del titular, 2026-12-23, D66):
# quien ceso se conserva como historial. Uno solo que falte detiene la publicacion.

# Ninguna sesion ni votacion publicada desaparece (D70). Medido en las capturas del
# 2026-07-06 al 2026-12-24: 0 sesiones y 0 votaciones retiradas por la fuente entre
# cortes consecutivos. La asistencia no gateaba: una respuesta incompleta de la API
# habria borrado sesiones del portal con el gate en verde. Tampoco desaparece un cese
# que la fuente ya declaro: seria devolver a esa persona al cargo.

# Metricas que gatean SOLO cuando hay con que comparar (P-66 acto b, D-g).
# `proyectos_con_tramitacion` nace con este encargo: en la primera corrida el
# lado A (previo) no tiene directorio de proyectos y su conteo es NA. Gatear ahi
# seria comparar contra nada. La condicion se resuelve EN CODIGO, mirando si
# ambos lados traen valor, y no confiando en que alguien recuerde desactivarla:
# en cuanto exista un segundo corte con la entidad publicada, gatea sola y sin
# tocar este archivo.
METRICAS_GATE_CONDICIONALES <- c("proyectos_con_tramitacion")

# Un conteo es comparable si los dos lados lo traen. NA en cualquiera de los dos
# significa "esta version no publica esa entidad", no "cayo a cero".
comparable <- function(a, b, m) {
  !is.null(a[[m]]) && !is.null(b[[m]]) && !is.na(a[[m]]) && !is.na(b[[m]])
}

# ---- Diff de conteos entre dos versiones (A = previo, B = nuevo) -------------
# Imprime una tabla a consola (comportamiento standalone sin cambios) y devuelve
# (invisible) una LISTA con los conteos de ambos lados, el diff, y un veredicto
# de GATE programatico (para la compuerta de CI):
#   gate = "OK"    -> se puede publicar
#   gate = "FAIL"  -> abortar; $motivos explica que cayo y de cuanto a cuanto
# El gate falla si perfiles_B < piso_perfiles (piso absoluto), si un perfil de A no
# esta en B, o si alguna METRICAS_GATE cayo en la suma de los perfiles presentes en
# las dos versiones. Un crecimiento es aceptable; una caida no.
diff_conteos_json <- function(dir_a, dir_b, piso_perfiles = 155L) {
  a <- contar_conteos_json(dir_a)
  b <- contar_conteos_json(dir_b)
  metricas <- names(a)
  cat(sprintf("Comparacion de conteos JSON\n  A (previo): %s\n  B (nuevo):  %s\n\n",
              dir_a, dir_b))
  cat(sprintf("%-22s %12s %12s %11s\n", "conteo", "A (previo)", "B (nuevo)", "diff (B-A)"))
  cat(strrep("-", 60), "\n", sep = "")
  hay_diff <- FALSE
  fmt <- function(x) if (is.na(x)) "        n/d" else sprintf("%11d", x)
  for (m in metricas) {
    if (!comparable(a, b, m)) {
      # No se imprime un diff inventado para algo que no se puede restar.
      cat(sprintf("%-26s %12s %12s %11s\n", m, fmt(a[[m]]), fmt(b[[m]]), "n/d"))
      next
    }
    d <- b[[m]] - a[[m]]
    if (d != 0L) hay_diff <- TRUE
    cat(sprintf("%-26s %12d %12d %+11d\n", m, a[[m]], b[[m]], d))
  }
  cat(strrep("-", 60), "\n", sep = "")
  cat(if (hay_diff)
        "HAY diferencias de conteo -> revisar antes de publicar (crecimiento moderado es esperable; caidas o saltos anomalos, no).\n"
      else
        "Sin diferencias de conteo (JSON equivalentes en totales clave).\n")

  # ---- Veredicto del GATE (para la compuerta de CI) ----
  motivos <- character()
  if (b[["perfiles"]] < piso_perfiles)
    motivos <- c(motivos, sprintf("perfiles %d < piso %d", b[["perfiles"]], piso_perfiles))
  pa <- attr(a, "por_perfil"); pb <- attr(b, "por_perfil")
  salen <- setdiff(pa$id, pb$id); entran <- setdiff(pb$id, pa$id)
  if (length(entran) > 0) cat(sprintf("Perfiles que entran: %s\n", paste(entran, collapse = ", ")))
  if (length(salen) > 0)
    motivos <- c(motivos, sprintf("faltan %d perfiles ya publicados: %s", length(salen),
                                  paste(utils::head(salen, 10), collapse = ", ")))
  for (que in c("sesiones", "votaciones")) {
    perdidas <- setdiff(attr(a, "publicado")[[que]], attr(b, "publicado")[[que]])
    if (length(perdidas) > 0)
      motivos <- c(motivos, sprintf("faltan %d %s ya publicadas: %s", length(perdidas), que,
                                    paste(utils::head(perdidas, 10), collapse = ", ")))
  }
  comunes <- merge(pa, pb, by = "id", suffixes = c("_a", "_b"))
  vuelven <- comunes$id[!is.na(comunes$cesa_el_a) & is.na(comunes$cesa_el_b)]
  if (length(vuelven) > 0)
    motivos <- c(motivos, sprintf("%d persona(s) que habian dejado el cargo figuran de nuevo en el: %s",
                                  length(vuelven), paste(vuelven, collapse = ", ")))
  if (sum(pb$en_ejercicio) != piso_perfiles)
    cat(sprintf("AVISO: %d personas en ejercicio; los escanos son %d.\n",
                sum(pb$en_ejercicio), piso_perfiles))
  for (m in METRICAS_GATE) {
    va <- comunes[[paste0(m, "_a")]]; vb <- comunes[[paste0(m, "_b")]]
    cae <- which(vb < va)
    if (length(cae) > 0)
      cat(sprintf("AVISO: %s baja en %d de %d perfiles comunes: %s\n", m, length(cae),
                  nrow(comunes),
                  paste(sprintf("%s (%+d)", utils::head(comunes$id[cae], 10),
                                utils::head((vb - va)[cae], 10)), collapse = ", ")))
    if (sum(vb) < sum(va))
      motivos <- c(motivos, sprintf("%s cayo en los %d perfiles comunes: %d -> %d (%+d)", m,
                                    nrow(comunes), sum(va), sum(vb), sum(vb) - sum(va)))
  }
  # Condicionales: gatean igual que las demas, pero solo cuando hay dos lados que
  # comparar. Si no lo hay, se dice por que no gateo -- el silencio pareceria
  # conformidad y aqui no la hay: simplemente no habia con que medir.
  no_gatearon <- character()
  for (m in METRICAS_GATE_CONDICIONALES) {
    if (!comparable(a, b, m)) {
      no_gatearon <- c(no_gatearon, m)
      next
    }
    if (b[[m]] < a[[m]])
      motivos <- c(motivos, sprintf("%s cayo: %d -> %d (%+d)", m, a[[m]], b[[m]], b[[m]] - a[[m]]))
  }
  # Edad de la tramitacion publicada: con el SIL caido se hereda la ultima captura
  # valida (paso 37) y quien revisa el PR tiene que verlo sin abrir un JSON.
  al <- attr(b, "tramitacion_al")
  if (length(al) > 0) {
    t_al <- table(al)
    cat(sprintf("Tramitacion publicada, por corte de captura: %s\n",
                paste(sprintf("%s (%d)", names(t_al), as.integer(t_al)), collapse = ", ")))
  }
  # Un partido nuevo se publica como «Sin clasificar» y solo el titular lo clasifica:
  # se avisa en el PR para que no pase inadvertido, como paso con PCCH desde septiembre.
  sc <- table(pb$sin_clasificar)
  if (length(sc) > 0)
    cat(sprintf("AVISO: partido sin tendencia asignada, decide el titular: %s\n",
                paste(sprintf("%s (%d)", names(sc), as.integer(sc)), collapse = ", ")))
  if (length(no_gatearon) > 0)
    cat(sprintf(paste0("NOTA: %s no gateo en esta corrida porque una de las dos versiones no ",
                       "publica esa entidad (conteo n/d). Gatea sola en cuanto existan dos ",
                       "cortes con ella.\n"), paste(no_gatearon, collapse = ", ")))
  gate <- if (length(motivos) > 0) "FAIL" else "OK"

  invisible(list(
    conteos = data.frame(conteo = metricas,
                         A = as.integer(a), B = as.integer(b),
                         diff = as.integer(b) - as.integer(a), row.names = NULL,
                         stringsAsFactors = FALSE),
    gate         = gate,
    motivos      = motivos,
    no_gatearon  = no_gatearon
  ))
}

# ---- Punto de entrada standalone --------------------------------------------
if (sys.nframe() == 0) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) != 2)
    stop("Uso: Rscript 10_utils/10_diff_conteos.R <dir_json_A> <dir_json_B>",
         call. = FALSE)
  diff_conteos_json(args[1], args[2])
}
