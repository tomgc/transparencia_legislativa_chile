# =============================================================================
# 20260813_sondeo_p68.R
# -----------------------------------------------------------------------------
# REPRODUCTOR DEL SONDEO P-68 (encargo
# 50_documentacion/andamios/50_encargo_p68_sondeo_leychile_bcn.md).
#
# Pregunta: alguna de las dos fuentes de la BCN (LeyChile, datos.bcn.cl) entrega
# descriptores tematicos para los boletines que la API de la Camara deja con
# <Materias/> vacio, en cantidad suficiente para dar vuelta el veredicto de
# 50_documentacion/activa/50_veredicto_eje_tematico.md?
#
# NATURALEZA: medicion de solo lectura. NO toca 30_procesamiento/, 10_utils/,
# 00_run_all.R ni docs/. NO escribe un solo byte bajo 20_insumos/camara/ ni bajo
# 40_salidas/. Escribe SOLO en 20_insumos/exploracion/20260813/.
#
# POR QUE NO SE CARGA 10_utils.R. El encargo (§2) prohibe usar con_cache() y
# descargar_xml_camara(): el sondeo trae su propio cliente HTTP y su propia
# carpeta de destino, porque reutilizar el cliente del pipeline es como una
# captura de sondeo termina dentro del dato crudo del producto. No cargar el
# archivo que las define convierte esa prohibicion de regla de juicio en
# imposibilidad estructural: aqui esas funciones NO EXISTEN. Del pipeline se
# carga solo 10_configuracion.R, que no descarga nada y aporta CORTE_FECHA (mas
# la guarda de locale UTF-8 de P-59, que corre al cargarlo).
#
# Todo parseo de XML es codigo propio de este archivo, no parsear_contenido_
# proyecto(): una auditoria que reusa el parser del pipeline hereda sus puntos
# ciegos (invariante 1 de CLAUDE.md).
#
# Uso:  Rscript 20_insumos/exploracion/20260813/20260813_sondeo_p68.R <fase>
# Fases: g1   universo del sondeo, contado hoy, con fusible de red armado
#        g2   compuerta: responde datos.bcn.cl? (llamada de control)
#        g3   compuerta: responde LeyChile?      (llamada de control)
#        g4   compuerta: techo de LeyChile. Vinculo boletin -> norma, probado
#             primero sobre los 5 boletines CON materia, y solo despues censado
# =============================================================================

ROOT <- rprojroot::find_root(rprojroot::has_file(".here"))
DIR  <- file.path(ROOT, "20_insumos", "exploracion", "20260813")

FASES <- c("g1", "g2", "g3", "g4", "g4b", "g4c", "g5", "panel", "q", "q4", "q5")
fase  <- local({
  a <- commandArgs(trailingOnly = TRUE)
  if (length(a) == 0) "g1" else a[1]
})
if (!fase %in% FASES)
  stop(sprintf("fase '%s' no reconocida. Fases: %s", fase, paste(FASES, collapse = ", ")),
       call. = FALSE)

sep <- function(t) cat("\n", strrep("=", 78), "\n ", t, "\n", strrep("=", 78), "\n", sep = "")

# =============================================================================
# CLIENTE HTTP PROPIO DEL SONDEO Y MANIFIESTO
# -----------------------------------------------------------------------------
# Cliente propio, no el del pipeline (§2). Reglas que codifica, no que recuerda:
#   - UNA fila de manifiesto por llamada, escrita en el acto (append). Si el
#     proceso muere a mitad, la fila de la llamada que lo mato ya esta en disco:
#     el contador del reproductor y el manifiesto no pueden divergir (C4).
#   - Se persiste SOLO HTTP 200 con cuerpo no vacio. Todo lo demas va al
#     manifiesto con su codigo y sin archivo (C3). Cachear un error es como un
#     sondeo se convierte en fuente de datos falsos.
#   - Tope de red DECLARADO: el contador es acumulativo entre fases (el
#     manifiesto en disco lo semilla), porque el presupuesto es de la corrida
#     completa, no de la fase. Al llegar al tope se detiene solo y reporta
#     cuantas quedaron sin hacer; no se amplia por cuenta propia (§2).
# =============================================================================
TOPE_RED <- 500L
MANIF    <- file.path(DIR, "_manifiesto_p68.csv")
PAUSA    <- 0.3   # cortesia con servicio publico
UA <- httr::user_agent(
  "transparencia_legislativa_chile (R; sondeo P-68 de fuentes tematicas; solo lectura)")

MANIF_COLS <- c("n", "fase", "operacion", "url", "params", "http", "bytes",
                "content_type", "persistido", "archivo", "motivo")

# Llamadas ya registradas en corridas/fases anteriores: semilla del contador.
n_previas <- if (file.exists(MANIF)) nrow(utils::read.csv(MANIF, colClasses = "character")) else 0L
.n_llamadas <- 0L

manifiesto_fila <- function(fila) {
  nueva <- !file.exists(MANIF)
  utils::write.table(as.data.frame(fila[MANIF_COLS], stringsAsFactors = FALSE),
                     MANIF, sep = ",", row.names = FALSE, col.names = nueva,
                     append = !nueva, qmethod = "double", fileEncoding = "UTF-8")
}

# Una llamada = un GET registrado. Devuelve NULL si no hubo cuerpo utilizable.
llamar <- function(fase, operacion, url, params = list(), archivo = NULL,
                   cabeceras = NULL) {
  gastadas <- n_previas + .n_llamadas
  if (gastadas >= TOPE_RED) {
    cat(sprintf("\n*** TOPE DE RED ALCANZADO: %d de %d. Llamada '%s' NO ejecutada. ***\n",
                gastadas, TOPE_RED, operacion))
    return(structure(list(tope = TRUE), class = "tope_red"))
  }
  .n_llamadas <<- .n_llamadas + 1L
  n <- gastadas + 1L

  args <- list(url, query = params, httr::timeout(120), UA)
  if (!is.null(cabeceras)) args <- c(args, list(cabeceras))
  r <- tryCatch(do.call(httr::GET, args), error = function(e) e)

  if (inherits(r, "error")) {
    manifiesto_fila(list(n = n, fase = fase, operacion = operacion, url = url,
                         params = paste(names(params), unlist(params), sep = "=", collapse = "&"),
                         http = NA_character_, bytes = 0L, content_type = NA_character_,
                         persistido = FALSE, archivo = "",
                         motivo = paste("error de red:", conditionMessage(r))))
    cat(sprintf("  [ERROR RED] %-38s %s\n", operacion, conditionMessage(r)))
    return(NULL)
  }

  st <- httr::status_code(r)
  b  <- httr::content(r, as = "raw")
  ct <- tryCatch(as.character(httr::headers(r)[["content-type"]]), error = function(e) NA_character_)
  if (is.null(ct) || length(ct) == 0) ct <- NA_character_

  # La unica condicion de persistencia: 200 Y cuerpo no vacio.
  persistir <- (st == 200L) && (length(b) > 0L) && !is.null(archivo)
  motivo <- if (st != 200L) sprintf("HTTP %d: no se persiste (§2)", st)
            else if (length(b) == 0L) "HTTP 200 con cuerpo vacio: no se persiste (§2)"
            else if (is.null(archivo)) "sin archivo de destino declarado"
            else ""
  if (persistir) writeBin(b, file.path(DIR, archivo))

  manifiesto_fila(list(n = n, fase = fase, operacion = operacion, url = url,
                       params = paste(names(params), unlist(params), sep = "=", collapse = "&"),
                       http = as.character(st), bytes = length(b), content_type = ct,
                       persistido = persistir, archivo = if (persistir) archivo else "",
                       motivo = motivo))
  cat(sprintf("  [HTTP %s] %-38s %8d bytes | %s | persistido=%s\n",
              st, operacion, length(b), substr(ct, 1, 40), persistir))
  Sys.sleep(PAUSA)
  list(status = st, cuerpo = b, content_type = ct, archivo = if (persistir) archivo else NA)
}

# Describe la FORMA del cuerpo sin presuponerla: que dice ser, que parsea.
describir_cuerpo <- function(r, n_prefijo = 300L) {
  if (is.null(r) || inherits(r, "tope_red")) { cat("  (sin cuerpo)\n"); return(invisible(NULL)) }
  txt <- rawToChar(r$cuerpo); Encoding(txt) <- "UTF-8"
  como_xml  <- tryCatch({ d <- xml2::read_xml(r$cuerpo); xml2::xml_ns_strip(d); d }, error = function(e) NULL)
  como_json <- tryCatch(jsonlite::fromJSON(txt, simplifyVector = FALSE), error = function(e) NULL)
  cat(sprintf("  content-type declarado : %s\n", r$content_type))
  cat(sprintf("  bytes                  : %d\n", length(r$cuerpo)))
  cat(sprintf("  parsea como XML        : %s%s\n", !is.null(como_xml),
              if (!is.null(como_xml)) sprintf("  (raiz: %s)", xml2::xml_name(xml2::xml_root(como_xml))) else ""))
  cat(sprintf("  parsea como JSON       : %s%s\n", !is.null(como_json),
              if (!is.null(como_json)) sprintf("  (llaves: %s)",
                paste(names(como_json), collapse = ", ")) else ""))
  cat("  primeros bytes         : ", gsub("\n", " ", substr(txt, 1, n_prefijo), fixed = TRUE), "\n", sep = "")
  invisible(list(xml = como_xml, json = como_json, texto = txt))
}

# Una consulta SPARQL contra el endpoint que G2 dejo abierto. Devuelve las
# bindings como data.frame de texto (o data.frame() vacio si no hubo ninguna,
# o NULL si la consulta no resolvio: son tres estados distintos y se distinguen).
SPARQL_URL <- "https://datos.bcn.cl/sparql"

# Convierte un cuerpo de resultados SPARQL-JSON en data.frame de texto.
# data.frame() vacio = la consulta resolvio y devolvio 0 bindings; NULL = no
# resolvio o no tenia forma de resultado SPARQL. Son estados distintos.
bindings_a_df <- function(txt) {
  j <- tryCatch(jsonlite::fromJSON(txt, simplifyVector = FALSE), error = function(e) NULL)
  if (is.null(j) || is.null(j$results) || is.null(j$results$bindings)) return(NULL)
  b <- j$results$bindings
  if (length(b) == 0L) return(data.frame())
  vars <- unlist(j$head$vars)
  do.call(rbind, lapply(b, function(fila)
    as.data.frame(stats::setNames(lapply(vars, function(v)
      if (is.null(fila[[v]])) NA_character_ else fila[[v]]$value), vars),
      stringsAsFactors = FALSE)))
}

# Una consulta SPARQL. Si la respuesta 200 de esa misma consulta YA esta
# persistida en DIR, la reusa y NO gasta red: un arreglo de agregacion aguas
# abajo no debe costar llamadas nuevas al servicio publico. Reusar no agrega
# fila al manifiesto porque no hubo llamada, y asi C4 (filas == contador) sigue
# siendo cierto por construccion.
sparql <- function(fase, op, q, archivo, reusar = TRUE) {
  p <- file.path(DIR, archivo)
  if (reusar && file.exists(p)) {
    txt <- readChar(p, file.size(p), useBytes = TRUE); Encoding(txt) <- "UTF-8"
    cat(sprintf("  [REUSO ] %-38s %8d bytes | 0 llamadas\n", op, file.size(p)))
    return(bindings_a_df(txt))
  }
  r <- llamar(fase, op, SPARQL_URL,
              params = list(query = q, format = "application/sparql-results+json"),
              archivo = archivo,
              cabeceras = httr::add_headers(Accept = "application/sparql-results+json"))
  if (is.null(r) || inherits(r, "tope_red") || r$status != 200L) return(NULL)
  txt <- rawToChar(r$cuerpo); Encoding(txt) <- "UTF-8"
  z <- bindings_a_df(txt)
  if (is.null(z)) cat("  (respuesta 200 pero sin forma de resultado SPARQL)\n")
  z
}

cerrar_fase <- function(fase) {
  gastadas <- n_previas + .n_llamadas
  cat(sprintf("\nllamadas de esta fase: %d | acumuladas en la corrida: %d de %d | disponibles: %d\n",
              .n_llamadas, gastadas, TOPE_RED, TOPE_RED - gastadas))
  if (file.exists(MANIF))
    cat(sprintf("filas en el manifiesto: %d  (debe igualar %d)\n",
                nrow(utils::read.csv(MANIF, colClasses = "character")), gastadas))
}

# =============================================================================
# G1 - UNIVERSO, CONTADO HOY Y NO HEREDADO
# -----------------------------------------------------------------------------
# Corre con el fusible de red ARMADO y en un proceso que no carga 00_run_all.R.
# Si el fusible se dispara (exit 99), esta medicion estaba tocando la red y el
# resultado no sirve.
#
# Mide DOS universos, no uno, porque no coinciden:
#   (a) 40_salidas/intermedios/proyectos_detalle.rds -- lo que el encargo nombra;
#   (b) la captura cruda versionada del corte VIGENTE en 20_insumos/camara/ --
#       de donde la guarda regenerar_intermedios_si_desalineados() reconstruiria
#       (a) si se la dejara correr.
# Medir (b) en vez de regenerar (a) mantiene la prohibicion de escribir bajo
# 40_salidas/ y entrega igual el universo al corte vigente: son los mismos bytes
# que la regeneracion leeria.
# =============================================================================
if (fase == "g1") {

  source(file.path(ROOT, "50_documentacion", "andamios", "50_fusible_red.R"))
  instalar_fusible_red()
  source(file.path(ROOT, "10_utils", "10_configuracion.R"))

  cat(sprintf("\nfunciones de descarga del pipeline visibles en este proceso: %d\n",
              sum(vapply(c("con_cache", "descargar_xml_camara", "capturar_xml_detalle"),
                         exists, logical(1)))))

  # ---- (a) El intermedio que nombra el encargo ------------------------------
  sep("G1.a  40_salidas/intermedios/proyectos_detalle.rds")
  ruta_pd <- file.path(ROOT, "40_salidas", "intermedios", "proyectos_detalle.rds")
  pd      <- readRDS(ruta_pd)
  sello   <- attr(pd, "sello")

  cat(sprintf("CORTE_FECHA vigente (10_configuracion.R) : %s\n", CORTE_FECHA))
  cat(sprintf("sello del intermedio  corte_fecha        : %s\n", sello$corte_fecha))
  cat(sprintf("sello del intermedio  anio_proceso       : %s\n", sello$anio_proceso))
  cat(sprintf("sello del intermedio  escrito_en         : %s\n", sello$escrito_en))
  cat(sprintf("sello del intermedio  hash_origen        : %s = %s\n",
              names(sello$hash_origen), unname(sello$hash_origen)))
  alineado <- identical(trimws(as.character(sello$corte_fecha)), trimws(as.character(CORTE_FECHA)))
  cat(sprintf("ALINEADO con CORTE_FECHA                 : %s\n", alineado))

  cat(sprintf("\nboletines totales          : %d\n", nrow(pd)))
  cat(sprintf("con al menos una materia   : %d\n", sum(pd$n_materias > 0)))
  cat(sprintf("sin ninguna materia        : %d\n", sum(pd$n_materias == 0)))
  cat(sprintf("boletines unicos           : %d\n", length(unique(pd$boletin))))
  # Control: la columna n_materias contra el largo real del list-col.
  largo_real <- vapply(pd$materias, function(x) if (is.null(x)) 0L else nrow(x), integer(1))
  cat(sprintf("n_materias == nrow(materias): %d de %d\n",
              sum(largo_real == pd$n_materias), nrow(pd)))

  # ---- (b) La captura cruda del corte vigente -------------------------------
  sep("G1.b  captura cruda versionada del corte vigente (20_insumos/camara/, solo lectura)")
  clave     <- sprintf("%s_detalle_proyectos_xml_%s_tope-inf.rds",
                       gsub("-", "", CORTE_FECHA, fixed = TRUE), ANIO_PROCESO)
  ruta_cap  <- file.path(ROOT, "20_insumos", "camara", clave)
  cat(sprintf("captura                    : %s\n", clave))
  cat(sprintf("existe                     : %s\n", file.exists(ruta_cap)))
  if (!file.exists(ruta_cap))
    stop("G1.b: no existe la captura cruda del corte vigente. Este encargo no autoriza ",
         "descargas del pipeline: detener y reportar.", call. = FALSE)
  cat(sprintf("md5                        : %s\n", unname(tools::md5sum(ruta_cap))))

  cap <- readRDS(ruta_cap)
  cat(sprintf("filas                      : %d\n", nrow(cap)))
  cat("estados de captura         :\n"); print(table(cap$estado, useNA = "ifany"))

  # Parser propio: cuenta nodos, no reusa parsear_contenido_proyecto().
  leer_uno <- function(txt) {
    d <- xml2::read_xml(txt); xml2::xml_ns_strip(d)
    r <- xml2::xml_root(d)
    fi <- xml2::xml_text(xml2::xml_find_first(r, "./FechaIngreso"))
    list(boletin      = xml2::xml_text(xml2::xml_find_first(r, "./NumeroBoletin")),
         fecha_ingreso= fi,
         cohorte      = if (is.na(fi) || nchar(fi) < 4L) NA_integer_ else as.integer(substr(fi, 1, 4)),
         nodo_materias= length(xml2::xml_find_all(r, "./Materias")) > 0L,
         n_materias   = length(xml2::xml_find_all(r, "./Materias/Materia")),
         n_votaciones = length(xml2::xml_find_all(r, "./Votaciones/VotacionProyectoLey")),
         hijos        = paste(xml2::xml_name(xml2::xml_children(r)), collapse = ","))
  }
  res <- cap$estado == "resuelto"
  u   <- do.call(rbind, lapply(which(res), function(i) as.data.frame(leer_uno(cap$xml[[i]]),
                                                                    stringsAsFactors = FALSE)))

  cat(sprintf("\nUNIVERSO AL CORTE %s\n", CORTE_FECHA))
  cat(sprintf("boletines totales          : %d\n", nrow(u)))
  cat(sprintf("boletines unicos           : %d\n", length(unique(u$boletin))))
  cat(sprintf("nodo <Materias> presente   : %d de %d\n", sum(u$nodo_materias), nrow(u)))
  con <- sum(u$n_materias > 0); sin <- sum(u$n_materias == 0)
  cat(sprintf("CON al menos una materia   : %d (%.2f %%)\n", con, 100 * con / nrow(u)))
  cat(sprintf("SIN ninguna materia        : %d (%.2f %%)\n", sin, 100 * sin / nrow(u)))
  cat(sprintf("fecha de ingreso ausente   : %d\n", sum(is.na(u$cohorte))))

  cat("\nDISTRIBUCION POR COHORTE ANUAL (anno de FechaIngreso) DE LOS SIN MATERIA:\n")
  s <- u[u$n_materias == 0, ]
  tab <- as.data.frame(table(cohorte = s$cohorte), stringsAsFactors = FALSE)
  names(tab)[2] <- "sin_materia"
  tot <- as.data.frame(table(cohorte = u$cohorte), stringsAsFactors = FALSE)
  names(tot)[2] <- "total_cohorte"
  tab <- merge(tot, tab, by = "cohorte", all.x = TRUE)
  tab$sin_materia[is.na(tab$sin_materia)] <- 0L
  tab$con_materia <- tab$total_cohorte - tab$sin_materia
  tab$pct_con <- round(100 * tab$con_materia / tab$total_cohorte, 2)
  tab <- tab[order(as.integer(tab$cohorte)), c("cohorte", "total_cohorte", "con_materia",
                                               "sin_materia", "pct_con")]
  print(tab, row.names = FALSE)
  cat(sprintf("\nsuma de la columna sin_materia: %d (debe igualar %d)\n", sum(tab$sin_materia), sin))
  cat(sprintf("suma de la columna total      : %d (debe igualar %d)\n", sum(tab$total_cohorte), nrow(u)))

  # ---- Control cruzado (a) contra (b) --------------------------------------
  sep("G1.c  control cruzado: intermedio (a) contra captura (b)")
  comunes <- intersect(pd$boletin, u$boletin)
  m <- merge(data.frame(boletin = pd$boletin, n_a = pd$n_materias, stringsAsFactors = FALSE),
             data.frame(boletin = u$boletin,  n_b = u$n_materias,  stringsAsFactors = FALSE),
             by = "boletin")
  cat(sprintf("boletines en (a)           : %d\n", nrow(pd)))
  cat(sprintf("boletines en (b)           : %d\n", nrow(u)))
  cat(sprintf("en ambos                   : %d\n", length(comunes)))
  cat(sprintf("solo en (a)                : %d\n", length(setdiff(pd$boletin, u$boletin))))
  cat(sprintf("solo en (b) (universo nuevo): %d\n", length(setdiff(u$boletin, pd$boletin))))
  cat(sprintf("n_materias coincide en los comunes: %d de %d\n", sum(m$n_a == m$n_b), nrow(m)))
  cat("\nboletines CON materia en (b):\n")
  print(u[u$n_materias > 0, c("boletin", "cohorte", "n_materias", "n_votaciones")], row.names = FALSE)

  sep("G1 FIN - 0 llamadas de red (fusible armado y no disparado si este proceso sale con 0)")
}

# =============================================================================
# G2 - RESPONDE datos.bcn.cl?
# -----------------------------------------------------------------------------
# H2 del encargo NO es premisa: "datos.bcn.cl expone un endpoint SPARQL publico".
# Se prueba con una consulta minima con LIMIT 1 y se registra codigo HTTP y forma
# del cuerpo. Ninguna URL de esta lista se da por buena: son puntos de partida de
# busqueda, en orden, y se para en la primera que resuelva. Si ninguna resuelve,
# la rama queda CERRADA con evidencia y se sigue con G3: una rama cerrada por
# medicion es un resultado, no un fracaso.
# =============================================================================
if (fase == "g2") {
  source(file.path(ROOT, "10_utils", "10_configuracion.R"))
  sep("G2  datos.bcn.cl: hay endpoint SPARQL publico?")

  CONSULTA <- "SELECT * WHERE { ?s ?p ?o } LIMIT 1"
  cat("consulta de control:\n  ", CONSULTA, "\n\n", sep = "")

  candidatos <- list(
    list(op = "sparql_datos_bcn",     url = "https://datos.bcn.cl/sparql"),
    list(op = "sparql_datos_bcn_es",  url = "https://datos.bcn.cl/es/sparql"),
    list(op = "sparql_datos_bcn_endp", url = "https://datos.bcn.cl/sparql/endpoint")
  )

  abierto <- FALSE; ganador <- NULL
  for (k in seq_along(candidatos)) {
    cd <- candidatos[[k]]
    r <- llamar("g2", cd$op, cd$url,
                params = list(query = CONSULTA, format = "application/sparql-results+json"),
                archivo = sprintf("g2_%s.txt", cd$op),
                cabeceras = httr::add_headers(Accept = "application/sparql-results+json"))
    if (inherits(r, "tope_red")) break
    cat("\n  --- forma del cuerpo devuelto ---\n")
    d <- describir_cuerpo(r)
    if (!is.null(r) && r$status == 200L && length(r$cuerpo) > 0L) {
      # Un 200 con cuerpo NO basta: un endpoint que devuelve la pagina HTML del
      # buscador tambien es 200. Exige forma de resultado SPARQL.
      es_sparql <- (!is.null(d$json) && all(c("head", "results") %in% names(d$json))) ||
                   (!is.null(d$xml) && xml2::xml_name(xml2::xml_root(d$xml)) == "sparql")
      cat(sprintf("\n  tiene forma de resultado SPARQL: %s\n", es_sparql))
      if (es_sparql) {
        abierto <- TRUE; ganador <- cd
        if (!is.null(d$json)) {
          cat("  variables declaradas en head: ",
              paste(unlist(d$json$head$vars), collapse = ", "), "\n", sep = "")
          cat("  filas devueltas (LIMIT 1)   : ", length(d$json$results$bindings), "\n", sep = "")
        }
        break
      }
    }
  }

  sep(sprintf("G2 VEREDICTO: rama datos.bcn.cl %s", if (abierto) "ABIERTA" else "CERRADA"))
  if (abierto) cat(sprintf("endpoint que resolvio: %s\n", ganador$url))
  else cat("ninguno de los candidatos devolvio un resultado con forma SPARQL.\n",
           "La evidencia (codigo HTTP, content-type y bytes de cada intento) esta en el\n",
           "manifiesto; nada se persistio salvo los 200 con cuerpo no vacio.\n", sep = "")
  cerrar_fase("g2")
}

# =============================================================================
# G3 - RESPONDE LeyChile?
# -----------------------------------------------------------------------------
# H3 del encargo NO es premisa: "LeyChile expone XML de norma por identificador
# (obtxml)". Descarga de control por identificador, registrando codigo HTTP y el
# NOMBRE DE LA RAIZ del XML devuelto.
#
# Sobre el identificador: se declara como HIPOTESIS y lo verifica la propia
# respuesta. No se afirma "idNorma X es la norma Y" por memoria; se pide, y se
# lee del cuerpo que numero y titulo trae. Si la respuesta no identifica una
# norma, el identificador no era real y eso mismo es el hallazgo.
# =============================================================================
if (fase == "g3") {
  source(file.path(ROOT, "10_utils", "10_configuracion.R"))
  sep("G3  LeyChile: hay XML de norma por identificador?")

  ID_CONTROL <- "242302"   # hipotesis; la respuesta lo confirma o lo desmiente
  cat(sprintf("identificador de control (hipotesis, verificada por la respuesta): idNorma=%s\n\n",
              ID_CONTROL))

  candidatos <- list(
    list(op = "leychile_bcn_obtxml",  url = "https://www.bcn.cl/leychile/consulta/obtxml"),
    list(op = "leychile_obtxml",      url = "https://www.leychile.cl/Consulta/obtxml"),
    list(op = "leychile_navegar_xml", url = "https://www.bcn.cl/leychile/navegar")
  )

  abierto <- FALSE; ganador <- NULL
  for (k in seq_along(candidatos)) {
    cd <- candidatos[[k]]
    pr <- if (cd$op == "leychile_navegar_xml")
            list(idNorma = ID_CONTROL, f = "xml") else list(opt = "7", idNorma = ID_CONTROL)
    r <- llamar("g3", cd$op, cd$url, params = pr,
                archivo = sprintf("g3_%s_%s.xml", cd$op, ID_CONTROL))
    if (inherits(r, "tope_red")) break
    cat("\n  --- forma del cuerpo devuelto ---\n")
    d <- describir_cuerpo(r)
    if (!is.null(r) && r$status == 200L && length(r$cuerpo) > 0L && !is.null(d$xml)) {
      raiz <- xml2::xml_name(xml2::xml_root(d$xml))
      cat(sprintf("\n  NOMBRE DE LA RAIZ del XML: %s\n", raiz))
      cat("  hijos de la raiz: ",
          paste(xml2::xml_name(xml2::xml_children(xml2::xml_root(d$xml))), collapse = ", "), "\n", sep = "")
      # La respuesta debe identificar una norma; si no, el id no era real.
      ident <- xml2::xml_find_first(d$xml, "//Identificador")
      cat("  nodo <Identificador> presente: ", !is.na(ident), "\n", sep = "")
      if (!is.na(ident)) {
        cat("  atributos de <Identificador>: ",
            paste(names(xml2::xml_attrs(ident)), unname(xml2::xml_attrs(ident)),
                  sep = "=", collapse = " | "), "\n", sep = "")
        cat("  hijos de <Identificador>: ",
            paste(xml2::xml_name(xml2::xml_children(ident)), collapse = ", "), "\n", sep = "")
      }
      tit <- xml2::xml_find_first(d$xml, "//TituloNorma")
      cat("  <TituloNorma>: ", if (is.na(tit)) "(ausente)" else substr(xml2::xml_text(tit), 1, 120), "\n", sep = "")
      abierto <- TRUE; ganador <- cd
      break
    }
  }

  sep(sprintf("G3 VEREDICTO: rama LeyChile %s", if (abierto) "ABIERTA" else "CERRADA"))
  if (abierto) cat(sprintf("endpoint que resolvio: %s\n", ganador$url))
  else cat("ningun candidato devolvio XML de norma. Evidencia en el manifiesto.\n")
  cerrar_fase("g3")
}

# =============================================================================
# G4 - EL TECHO DE LeyChile, MEDIDO ANTES DE CONSTRUIR NADA
# -----------------------------------------------------------------------------
# LeyChile indexa NORMAS publicadas. Un proyecto que nunca llego a ley no tiene
# norma, asi que el techo de cobertura por esa via es la fraccion de los 422
# boletines sin materia que si llegaron a ser ley (H4).
#
# ORDEN INNEGOCIABLE. El vinculo boletin -> norma es una premisa NO MEDIDA. Se
# verifica primero sobre los 5 boletines CON materia (de los que el veredicto ya
# midio que 4 son ley publicada) y solo despues se censa el universo. Si el grafo
# no reproduce esos 4, su censo de los 422 no es creible y asi se declara.
#
# Ningun nombre de propiedad ni prefijo de ontologia se da por bueno: se
# descubren por consulta y se sustituyen por lo que la fuente devuelva.
# =============================================================================
if (fase == "g4") {
  source(file.path(ROOT, "10_utils", "10_configuracion.R"))

  # Los 5 con materia salen de la MISMA captura que midio G1, no de memoria.
  clave    <- sprintf("%s_detalle_proyectos_xml_%s_tope-inf.rds",
                      gsub("-", "", CORTE_FECHA, fixed = TRUE), ANIO_PROCESO)
  cap      <- readRDS(file.path(ROOT, "20_insumos", "camara", clave))
  n_mat <- vapply(cap$xml, function(t) {
    d <- xml2::read_xml(t); xml2::xml_ns_strip(d)
    length(xml2::xml_find_all(xml2::xml_root(d), "./Materias/Materia")) }, integer(1))
  CONTROL5 <- cap$boletin[n_mat > 0]

  sep("G4.0  declaracion de costo ANTES de gastarlo")
  cat(sprintf("universo del sondeo            : 427 boletines; 422 sin materia\n"))
  cat(sprintf("control positivo de esta fase  : %d boletines CON materia: %s\n",
              length(CONTROL5), paste(CONTROL5, collapse = ", ")))
  cat(sprintf("llamadas ya gastadas           : %d de %d\n", n_previas, TOPE_RED))
  cat(sprintf("disponibles                    : %d\n", TOPE_RED - n_previas))
  cat("via elegida                    : censo agregado en datos.bcn.cl (G2 abierta)\n")
  cat("plan B declarado                : si el grafo no modela boletin -> norma,\n")
  cat("  el censo cae al SIL y ahi es UNA LLAMADA POR BOLETIN: 422 necesarias\n")
  cat(sprintf("  contra %d disponibles. Cabe, pero justo: NO se gasta sin decirlo antes.\n",
              TOPE_RED - n_previas))

  # ---- Sonda decisiva: los 5 boletines como literal en el grafo -------------
  sep("G4.1  el grafo conoce estos boletines? (sonda directa con valores reales)")
  q1 <- paste0(
    "SELECT ?boletin ?s ?p WHERE {\n",
    "  VALUES ?boletin { ",
    paste(sprintf('"%s"', CONTROL5), collapse = " "), " }\n",
    "  ?s ?p ?boletin .\n} LIMIT 200")
  cat(q1, "\n\n")
  r1 <- sparql("g4", "g4_sonda_boletines_literal", q1, "g4_sonda_boletines_literal.json")
  if (is.null(r1)) cat("  consulta no resolvio\n")
  else if (nrow(r1) == 0L) cat("  0 bindings: ningun sujeto del grafo tiene esos boletines como literal\n")
  else { cat(sprintf("  %d bindings\n", nrow(r1))); print(r1, row.names = FALSE) }

  # ---- Si la sonda no encontro nada, descubrir el vocabulario ---------------
  if (is.null(r1) || nrow(r1) == 0L) {
    sep("G4.2  descubrimiento: hay alguna propiedad de boletin en el vocabulario?")
    q2 <- paste0(
      "SELECT DISTINCT ?p ?t WHERE {\n",
      "  ?p a ?t .\n",
      "  FILTER( CONTAINS(LCASE(STR(?p)), \"olet\") )\n} LIMIT 100")
    cat(q2, "\n\n")
    r2 <- sparql("g4", "g4_vocab_boletin", q2, "g4_vocab_boletin.json")
    if (is.null(r2)) cat("  consulta no resolvio\n")
    else if (nrow(r2) == 0L) cat("  0 propiedades con 'olet' en su URI\n")
    else print(r2, row.names = FALSE)

    sep("G4.3  descubrimiento: que clases declara el grafo?")
    q3 <- paste0(
      "SELECT DISTINCT ?t (COUNT(?s) AS ?n) WHERE {\n",
      "  ?s a ?t .\n",
      "  FILTER( CONTAINS(LCASE(STR(?t)), \"proyecto\") ||\n",
      "          CONTAINS(LCASE(STR(?t)), \"norma\")    ||\n",
      "          CONTAINS(LCASE(STR(?t)), \"ley\") )\n",
      "} GROUP BY ?t ORDER BY DESC(?n) LIMIT 100")
    cat(q3, "\n\n")
    r3 <- sparql("g4", "g4_vocab_clases", q3, "g4_vocab_clases.json")
    if (is.null(r3)) cat("  consulta no resolvio\n")
    else if (nrow(r3) == 0L) cat("  0 clases con proyecto/norma/ley en su URI\n")
    else print(r3, row.names = FALSE)
  }

  cerrar_fase("g4")
  sep("G4 (parcial) FIN - descubrimiento del vinculo. El censo NO se ha corrido.")
}

# =============================================================================
# G4b - COMO GUARDA EL GRAFO EL BOLETIN, Y COMO LLEGA DE PROYECTO A NORMA
# -----------------------------------------------------------------------------
# g4 establecio que bcn-resources#ProyectoDeLey existe con 19181 instancias, y
# que el boletin NO esta como literal "10634-29". Falta el nombre real de la
# propiedad que lo lleva y su formato. Se descubre, no se supone.
# =============================================================================
if (fase == "g4b") {
  BR <- "http://datos.bcn.cl/ontologies/bcn-resources#"
  PDL <- paste0("<", BR, "ProyectoDeLey>")

  sep("G4b.1  inventario de propiedades de bcn-resources:ProyectoDeLey")
  q <- paste0(
    "SELECT ?p (COUNT(*) AS ?n) WHERE {\n",
    "  ?s a ", PDL, " .\n  ?s ?p ?o .\n",
    "} GROUP BY ?p ORDER BY DESC(?n) LIMIT 200")
  cat(q, "\n\n")
  r <- sparql("g4b", "g4b_props_proyectodeley", q, "g4b_props_proyectodeley.json")
  if (is.null(r)) cat("  consulta no resolvio\n")
  else { cat(sprintf("  %d propiedades distintas\n\n", nrow(r))); print(r, row.names = FALSE) }

  sep("G4b.2  forma de la URI de un ProyectoDeLey (5 instancias)")
  q2 <- paste0("SELECT ?s WHERE { ?s a ", PDL, " } LIMIT 5")
  cat(q2, "\n\n")
  r2 <- sparql("g4b", "g4b_uris_proyectodeley", q2, "g4b_uris_proyectodeley.json")
  if (is.null(r2)) cat("  consulta no resolvio\n") else print(r2, row.names = FALSE)

  cerrar_fase("g4b")
  sep("G4b FIN")
}

# =============================================================================
# G4c - EL TECHO, MEDIDO: CONTROL SOBRE LOS 5 Y CENSO SOBRE LOS 422
# -----------------------------------------------------------------------------
# g4b establecio, por medicion y no por supuesto:
#   - la URI del recurso ES el boletin: .../recurso/cl/proyecto-de-ley/<boletin>
#   - bcn-norms:leychileCode es el vinculo proyecto -> norma de LeyChile
# El censo es agregado y por lotes de GET (no una llamada por boletin): el tope
# de longitud de URL es la unica razon del loteo.
#
# ORDEN: primero el control positivo sobre los 5 CON materia (el veredicto midio
# que 4 de 5 son ley publicada). Si el grafo no reproduce esos 4, el censo de los
# 422 no es creible y se declara inverificable en vez de publicarse.
# =============================================================================
if (fase == "g4c") {
  source(file.path(ROOT, "10_utils", "10_configuracion.R"))
  BN  <- "http://datos.bcn.cl/ontologies/bcn-norms#"
  PRE <- "http://datos.bcn.cl/recurso/cl/proyecto-de-ley/"

  # Universo desde la MISMA captura que midio G1.
  clave <- sprintf("%s_detalle_proyectos_xml_%s_tope-inf.rds",
                   gsub("-", "", CORTE_FECHA, fixed = TRUE), ANIO_PROCESO)
  cap <- readRDS(file.path(ROOT, "20_insumos", "camara", clave))
  u <- do.call(rbind, lapply(seq_len(nrow(cap)), function(i) {
    d <- xml2::read_xml(cap$xml[[i]]); xml2::xml_ns_strip(d); r <- xml2::xml_root(d)
    fi <- xml2::xml_text(xml2::xml_find_first(r, "./FechaIngreso"))
    data.frame(boletin = xml2::xml_text(xml2::xml_find_first(r, "./NumeroBoletin")),
               cohorte = as.integer(substr(fi, 1, 4)),
               n_materias = length(xml2::xml_find_all(r, "./Materias/Materia")),
               stringsAsFactors = FALSE)
  }))
  con5 <- u$boletin[u$n_materias > 0]
  sin  <- u[u$n_materias == 0, ]
  c26  <- sin$boletin[sin$cohorte == 2026]

  cat(sprintf("\nuniverso: %d boletines | sin materia: %d | de esos, cohorte 2026: %d\n",
              nrow(u), nrow(sin), length(c26)))

  # Un lote = una llamada. Devuelve una fila por boletin pedido.
  censar <- function(bols, op_prefijo, lote = 50L) {
    grupos <- split(bols, ceiling(seq_along(bols) / lote))
    cat(sprintf("  %d boletines en %d lotes de hasta %d -> %d llamadas\n",
                length(bols), length(grupos), lote, length(grupos)))
    filas <- list()
    for (g in seq_along(grupos)) {
      vals <- paste(sprintf("<%s%s>", PRE, grupos[[g]]), collapse = " ")
      q <- paste0(
        "SELECT ?s ?tipo ?leychile ?fecha WHERE {\n",
        "  VALUES ?s { ", vals, " }\n",
        "  OPTIONAL { ?s a ?tipo }\n",
        "  OPTIONAL { ?s <", BN, "leychileCode> ?leychile }\n",
        "  OPTIONAL { ?s <", BN, "publishDate>  ?fecha }\n}")
      r <- sparql("g4c", sprintf("%s_lote%02d", op_prefijo, g), q,
                  sprintf("%s_lote%02d.json", op_prefijo, g))
      if (is.null(r)) { cat(sprintf("  lote %d: no resolvio\n", g)); next }
      if (nrow(r) == 0L) next
      filas[[length(filas) + 1L]] <- r
    }
    # RECONCILIACION CONTRA LO PEDIDO, no contra lo devuelto. Virtuoso no emite
    # fila para un ?s de VALUES que no aparece en ninguna tripleta, asi que un
    # boletin AUSENTE del grafo desaparece de la respuesta en vez de volver con
    # los OPTIONAL vacios. Agregar solo lo devuelto perdia 150 boletines y
    # inflaba el denominador de la fraccion (b): el error lo delato el propio
    # cuadre de sumas de G4c.3, que es para lo que ese cuadre existe.
    base <- data.frame(boletin = bols, en_grafo = FALSE, leychile = NA_character_,
                       fecha_pub = NA_character_, stringsAsFactors = FALSE)
    if (length(filas) == 0L) return(base)
    z <- do.call(rbind, filas)
    z$boletin <- substring(z$s, nchar(PRE) + 1L)
    agg <- do.call(rbind, lapply(split(z, z$boletin), function(d) data.frame(
      boletin   = d$boletin[1],
      en_grafo  = any(!is.na(d$tipo)),
      leychile  = if (all(is.na(d$leychile))) NA_character_ else d$leychile[!is.na(d$leychile)][1],
      fecha_pub = if (all(is.na(d$fecha)))    NA_character_ else d$fecha[!is.na(d$fecha)][1],
      stringsAsFactors = FALSE)))
    i <- match(agg$boletin, base$boletin)
    base[i, c("en_grafo", "leychile", "fecha_pub")] <- agg[, c("en_grafo", "leychile", "fecha_pub")]
    base
  }

  # ---- CONTROL POSITIVO, antes de creerle el censo -------------------------
  sep("G4c.1  CONTROL POSITIVO: los 5 boletines CON materia")
  ctl <- censar(con5, "g4c_control5", lote = 50L)
  print(ctl, row.names = FALSE)
  n_graf <- sum(ctl$en_grafo); n_ley <- sum(!is.na(ctl$leychile))
  cat(sprintf("\nen el grafo      : %d de %d\n", n_graf, length(con5)))
  cat(sprintf("con leychileCode : %d de %d   (el veredicto midio 4 de 5 ley publicada)\n",
              n_ley, length(con5)))
  creible <- (n_graf == length(con5)) && (n_ley >= 4L)
  cat(sprintf("CONTROL POSITIVO: %s\n", if (creible) "PASA" else "FALLA"))
  if (!creible) {
    cat("\nEl grafo no reproduce lo que el veredicto ya midio. El censo de los 422\n",
        "queda declarado INVERIFICABLE y no se publica como cobertura.\n", sep = "")
  }

  # ---- CENSO sobre los 422 -------------------------------------------------
  sep("G4c.2  CENSO: los 422 boletines SIN materia")
  cen <- censar(sin$boletin, "g4c_censo422", lote = 50L)
  cen <- merge(cen, sin[, c("boletin", "cohorte")], by = "boletin", all.x = TRUE)
  cat(sprintf("\nboletines censados        : %d de %d\n", nrow(cen), nrow(sin)))
  cat(sprintf("presentes en el grafo BCN : %d\n", sum(cen$en_grafo)))
  cat(sprintf("AUSENTES del grafo BCN    : %d\n", sum(!cen$en_grafo)))
  es_ley <- !is.na(cen$leychile)
  cat(sprintf("con leychileCode (ES LEY) : %d\n", sum(es_ley)))

  # Adversarial: "ausente" tiene que distinguirse de "consulta rota". Se pide un
  # boletin ausente sin VALUES ni OPTIONAL: si el grafo lo tuviera, responderia.
  sep("G4c.2-bis  el ausente esta ausente, o mi consulta estaba rota?")
  ausentes <- cen$boletin[!cen$en_grafo]
  if (length(ausentes) > 0L) {
    b0 <- ausentes[1]
    cat(sprintf("sonda directa sobre un ausente: %s\n", b0))
    q0 <- sprintf("SELECT ?p ?o WHERE { <%s%s> ?p ?o } LIMIT 10", PRE, b0)
    r0 <- sparql("g4c", "g4c_sonda_ausente", q0, "g4c_sonda_ausente.json")
    if (is.null(r0)) cat("  consulta no resolvio\n")
    else if (nrow(r0) == 0L)
      cat("  0 tripletas: el recurso NO existe en el grafo. 'Ausente' es ausente.\n")
    else { cat(sprintf("  %d tripletas: el recurso SI existe y la agregacion fallaba\n", nrow(r0)))
           print(r0, row.names = FALSE) }
    # Control de la sonda: el mismo patron sobre uno PRESENTE debe devolver algo.
    b1 <- cen$boletin[cen$en_grafo][1]
    cat(sprintf("\ncontrol de la sonda sobre un presente: %s\n", b1))
    q1 <- sprintf("SELECT ?p ?o WHERE { <%s%s> ?p ?o } LIMIT 10", PRE, b1)
    r1 <- sparql("g4c", "g4c_sonda_presente", q1, "g4c_sonda_presente.json")
    if (!is.null(r1)) cat(sprintf("  %d tripletas devueltas (la sonda funciona)\n", nrow(r1)))
  }

  sep("G4c.3  LAS DOS FRACCIONES, POR SEPARADO")
  a_n <- sum(es_ley); a_d <- nrow(sin)
  b   <- cen[cen$cohorte == 2026, ]; b_n <- sum(!is.na(b$leychile)); b_d <- nrow(b)
  cat(sprintf("(a) sobre los SIN MATERIA : %d de %d = %.2f %%\n", a_n, a_d, 100 * a_n / a_d))
  cat(sprintf("(b) sobre la COHORTE 2026 : %d de %d = %.2f %%\n", b_n, b_d, 100 * b_n / b_d))

  cat("\nley publicada por cohorte (denominador = sin materia de esa cohorte):\n")
  tt <- do.call(rbind, lapply(split(cen, cen$cohorte), function(d) data.frame(
    cohorte = d$cohorte[1], sin_materia = nrow(d), en_grafo = sum(d$en_grafo),
    es_ley = sum(!is.na(d$leychile)),
    pct_ley = round(100 * sum(!is.na(d$leychile)) / nrow(d), 2), stringsAsFactors = FALSE)))
  print(tt[order(tt$cohorte), ], row.names = FALSE)
  cat(sprintf("\nsuma de sin_materia por cohorte: %d (debe igualar %d)\n", sum(tt$sin_materia), a_d))
  cat(sprintf("suma de es_ley por cohorte     : %d (debe igualar %d)\n", sum(tt$es_ley), a_n))
  stopifnot(sum(tt$sin_materia) == a_d, sum(tt$es_ley) == a_n, nrow(cen) == nrow(sin))

  # NO se persiste `cen`: §3 enumera los artefactos de esta carpeta y un .rds
  # derivado no esta en la lista. Se re-deriva de los lotes ya persistidos con
  # 0 llamadas (el reuso de sparql() lo hace), asi que guardarlo no compra nada
  # y agrega un artefacto no declarado.
  cerrar_fase("g4c")
  sep("G4c FIN")
}

# =============================================================================
# G5 - CONTROL POSITIVO Y CONTROL NEGATIVO, ANTES DE MEDIR NADA SOBRE EL RESTO
# -----------------------------------------------------------------------------
# A una fuente alternativa no se le cree nada sobre los boletines SIN materia
# mientras no reproduzca los que SI la tienen. Los 5 son el control positivo y
# BLOQUEA: si el grafo no los reproduce, cualquier cobertura sobre el resto es
# inverificable y asi se declara, sin pasar a la muestra.
#
# El control NEGATIVO tiene aqui una razon extra y concreta: la URI del recurso
# se CONSTRUYE desde el boletin (g4b), asi que un boletin inventado produce una
# URI sintacticamente valida. Y g4c midio que Virtuoso OMITE la fila de un ?s que
# no existe. Entonces este control es el que distingue
#     "NO ESTA" (el recurso no existe)  de  "ESTA VACIO" (existe, sin materia).
# Sin el, esas dos cosas se leerian igual y la cobertura quedaria inflada.
#
# DENOMINADOR: siempre la lista PEDIDA, nunca lo devuelto. Cada agregacion cierra
# con stopifnot(), como el cuadre que atrapo el 272 en G4c.
# =============================================================================
if (fase == "g5") {
  source(file.path(ROOT, "10_utils", "10_configuracion.R"))
  BR  <- "http://datos.bcn.cl/ontologies/bcn-resources#"
  PRE <- "http://datos.bcn.cl/recurso/cl/proyecto-de-ley/"

  # ---- Lado Camara: materias reales, de la misma captura que midio G1 -------
  clave <- sprintf("%s_detalle_proyectos_xml_%s_tope-inf.rds",
                   gsub("-", "", CORTE_FECHA, fixed = TRUE), ANIO_PROCESO)
  cap <- readRDS(file.path(ROOT, "20_insumos", "camara", clave))
  mat_camara <- do.call(rbind, lapply(seq_len(nrow(cap)), function(i) {
    d <- xml2::read_xml(cap$xml[[i]]); xml2::xml_ns_strip(d); r <- xml2::xml_root(d)
    ms <- xml2::xml_find_all(r, "./Materias/Materia")
    if (length(ms) == 0L) return(NULL)
    data.frame(
      boletin = xml2::xml_text(xml2::xml_find_first(r, "./NumeroBoletin")),
      id      = vapply(ms, function(m) xml2::xml_text(xml2::xml_find_first(m, "./Id")), character(1)),
      nombre  = vapply(ms, function(m) xml2::xml_text(xml2::xml_find_first(m, "./Nombre")), character(1)),
      stringsAsFactors = FALSE)
  }))
  CONTROL5 <- unique(mat_camara$boletin)
  n_por_bol <- table(mat_camara$boletin)

  sep("G5.0  lado Camara: lo que hay que reproducir")
  cat(sprintf("boletines CON materia   : %d\n", length(CONTROL5)))
  cat(sprintf("materias en total       : %d\n", nrow(mat_camara)))
  cat("n_materias por boletin (parser propio de G1):\n")
  print(as.data.frame(n_por_bol, stringsAsFactors = FALSE), row.names = FALSE)
  cat("\nel veredicto vigente (§4) midio: 2, 2, 4, 2, 1\n")
  medido_g1 <- as.integer(n_por_bol[CONTROL5])
  cat(sprintf("coincide con lo medido aqui  : %s\n",
              identical(sort(medido_g1), sort(c(2L, 2L, 4L, 2L, 1L)))))
  print(mat_camara, row.names = FALSE)

  # ---- Normalizacion para el cotejo por texto ------------------------------
  norm <- function(x) {
    y <- toupper(trimws(as.character(x)))
    y <- iconv(y, from = "UTF-8", to = "ASCII//TRANSLIT")
    gsub("[^A-Z0-9 ]", "", y)
  }

  # ---- Consulta de materias en el grafo, por lista PEDIDA -------------------
  pedir_materias <- function(bols, op, archivo) {
    vals <- paste(sprintf("<%s%s>", PRE, bols), collapse = " ")
    q <- paste0(
      "SELECT ?s ?tipo ?tema ?label ?pref WHERE {\n",
      "  VALUES ?s { ", vals, " }\n",
      "  OPTIONAL { ?s a ?tipo }\n",
      "  OPTIONAL { ?s <", BR, "tieneMateria> ?tema .\n",
      "    OPTIONAL { ?tema <http://www.w3.org/2000/01/rdf-schema#label> ?label }\n",
      "    OPTIONAL { ?tema <http://www.w3.org/2004/02/skos/core#prefLabel> ?pref }\n",
      "  }\n}")
    r <- sparql("g5", op, q, archivo)
    # Reconciliacion contra lo PEDIDO: Virtuoso omite la fila del ?s inexistente.
    base <- data.frame(boletin = bols, en_grafo = FALSE, n_tema = 0L,
                       stringsAsFactors = FALSE)
    if (is.null(r)) return(list(base = base, crudo = NULL))
    if (nrow(r) == 0L) return(list(base = base, crudo = r))
    r$boletin <- substring(r$s, nchar(PRE) + 1L)
    agg <- do.call(rbind, lapply(split(r, r$boletin), function(d) data.frame(
      boletin  = d$boletin[1],
      en_grafo = any(!is.na(d$tipo)),
      n_tema   = length(unique(stats::na.omit(d$tema))),
      stringsAsFactors = FALSE)))
    i <- match(agg$boletin, base$boletin)
    base[i, c("en_grafo", "n_tema")] <- agg[, c("en_grafo", "n_tema")]
    list(base = base, crudo = r)
  }

  # =========================== CONTROL POSITIVO =============================
  sep("G5.1  CONTROL POSITIVO: los 5 boletines CON materia, via bcn-resources:tieneMateria")
  pos <- pedir_materias(CONTROL5, "g5_control_positivo", "g5_control_positivo.json")
  print(pos$base, row.names = FALSE)
  stopifnot(nrow(pos$base) == length(CONTROL5))

  n_grafo <- sum(pos$base$en_grafo)
  n_desc  <- sum(pos$base$n_tema > 0)
  cat(sprintf("\nel grafo lo encuentra        : %d de %d\n", n_grafo, length(CONTROL5)))
  cat(sprintf("devuelve descriptor tematico : %d de %d\n", n_desc, length(CONTROL5)))

  cotejo <- NULL
  if (!is.null(pos$crudo) && nrow(pos$crudo) > 0L) {
    z <- pos$crudo[!is.na(pos$crudo$tema), , drop = FALSE]
    if (nrow(z) > 0L) {
      z$etiqueta <- ifelse(!is.na(z$label), z$label, z$pref)
      z <- unique(z[, c("boletin", "tema", "etiqueta")])
      cat("\ndescriptores que devuelve el grafo (una fila por etiqueta distinta):\n")
      print(z, row.names = FALSE)

      # Un tema puede traer varias etiquetas (mayuscula, minuscula, prefLabel) y
      # otros NINGUNA. Por eso el cotejo por texto va por DOS vias y el conteo de
      # temas es de URIs DISTINTAS, no de filas.
      #   - por ID   : el id de materia de la Camara aparece en la URI del tema?
      #   - por TEXTO: nombre normalizado contra etiqueta normalizada. %in% en vez
      #                de ==, porque una etiqueta ausente da NA y NA propagado
      #                convertia la suma entera en NA (defecto de la 1a corrida).
      #   - por SLUG : el nombre de la Camara, pasado a la forma de la URI, contra
      #                el ultimo segmento de la URI del tema. Recupera justo los
      #                temas que no traen ninguna etiqueta.
      slug <- function(x) {
        y <- tolower(trimws(as.character(x)))
        y <- iconv(y, from = "UTF-8", to = "ASCII//TRANSLIT")
        y <- gsub("[^a-z0-9]+", "-", y)
        gsub("^-|-$", "", y)
      }
      cotejo <- do.call(rbind, lapply(CONTROL5, function(b) {
        cam <- mat_camara[mat_camara$boletin == b, , drop = FALSE]
        bcn <- z[z$boletin == b, , drop = FALSE]
        temas_u <- unique(bcn$tema)
        colas   <- basename(temas_u)
        etiq_n  <- norm(stats::na.omit(bcn$etiqueta))
        por_id <- sum(vapply(cam$id, function(idc)
          any(vapply(temas_u, function(t) grepl(idc, t, fixed = TRUE), logical(1))), logical(1)))
        por_txt <- sum(vapply(norm(cam$nombre), function(nc) nc %in% etiq_n, logical(1)))
        por_slug <- sum(vapply(slug(cam$nombre), function(sc) sc %in% colas, logical(1)))
        data.frame(boletin = b, materias_camara = nrow(cam), temas_bcn = length(temas_u),
                   coinciden_por_id = por_id, coinciden_por_texto = por_txt,
                   coinciden_por_slug = por_slug, stringsAsFactors = FALSE)
      }))
      cat("\nCOTEJO Camara contra BCN:\n"); print(cotejo, row.names = FALSE)
      cat(sprintf("\nmaterias de la Camara en total : %d\n", nrow(mat_camara)))
      cat(sprintf("coincidencias por ID           : %d de %d\n",
                  sum(cotejo$coinciden_por_id), nrow(mat_camara)))
      cat(sprintf("coincidencias por TEXTO        : %d de %d\n",
                  sum(cotejo$coinciden_por_texto), nrow(mat_camara)))
      cat(sprintf("coincidencias por SLUG de URI  : %d de %d\n",
                  sum(cotejo$coinciden_por_slug), nrow(mat_camara)))
      cat(sprintf("cubiertas por texto O slug     : %d de %d\n",
                  sum(pmax(cotejo$coinciden_por_texto, cotejo$coinciden_por_slug)),
                  nrow(mat_camara)))
      stopifnot(sum(cotejo$materias_camara) == nrow(mat_camara),
                !any(is.na(cotejo$coinciden_por_texto)),
                !any(is.na(cotejo$coinciden_por_slug)))
    }
  }
  positivo_ok <- (n_grafo == length(CONTROL5)) && (n_desc == length(CONTROL5))
  cat(sprintf("\nCONTROL POSITIVO: %s\n", if (positivo_ok) "PASA" else "FALLA"))

  # =========================== CONTROL NEGATIVO =============================
  # Nombre exacto de lo que este control decide: distingue NO ESTA de ESTA VACIO.
  sep("G5.2  CONTROL NEGATIVO: identificadores inexistentes con la MISMA forma de URI")
  FALSOS <- c("99999-99", "99998-98", "99997-97", "99996-96", "99995-95",
              "00000-00", "zzzz-zz")
  cat("boletines inventados (ninguno existe en la serie real):\n  ",
      paste(FALSOS, collapse = ", "), "\n\n", sep = "")
  neg <- pedir_materias(FALSOS, "g5_control_negativo", "g5_control_negativo.json")
  print(neg$base, row.names = FALSE)
  stopifnot(nrow(neg$base) == length(FALSOS))

  falsos_pos <- sum(neg$base$en_grafo | neg$base$n_tema > 0)
  cat(sprintf("\nidentificadores probados            : %d\n", length(FALSOS)))
  cat(sprintf("devuelven algo con apariencia de dato: %d  (se exige 0)\n", falsos_pos))
  cat(sprintf("CONTROL NEGATIVO: %s\n", if (falsos_pos == 0L) "PASA" else "FALLA"))
  cat("\nQue decide este control, dicho con precision: la URI se CONSTRUYE desde el\n",
      "boletin, y Virtuoso OMITE la fila del sujeto inexistente. Con 0 falsos\n",
      "positivos, un boletin sin fila significa NO ESTA (el recurso no existe) y no\n",
      "ESTA VACIO (existe y no tiene materia). Sin este control las dos se leerian\n",
      "igual y la cobertura quedaria inflada.\n", sep = "")

  # ================= TECHO DURO POR PRESENCIA, DECLARADO =====================
  sep("G5.3  TECHO DURO POR PRESENCIA (medido en G4c, reafirmado aqui)")
  cat("Ninguna cobertura de materia de esta rama puede superar la PRESENCIA en el\n")
  cat("grafo, y el veredicto final debe decirlo en la MISMA LINEA que la cobertura:\n")
  cat("  cohorte 2026 : 186 de 336 sin materia presentes = 55,36 % (techo duro)\n")
  cat("  los 422      : 272 de 422 presentes             = 64,45 % (techo duro)\n")

  cerrar_fase("g5")
  sep(sprintf("G5 FIN - positivo %s, negativo %s",
              if (positivo_ok) "PASA" else "FALLA",
              if (falsos_pos == 0L) "PASA" else "FALLA"))
}

# =============================================================================
# PANEL - las cifras que sostienen las cinco respuestas del panel adversarial
# -----------------------------------------------------------------------------
# El panel (§7) exige que cada respuesta vaya con la cifra que la sostiene, no
# con un juicio. Aqui se producen esas cifras. Casi todo es offline; una sola
# llamada, para P3: el tipo declarado de los temas que el grafo devolvio.
# =============================================================================
if (fase == "panel") {
  source(file.path(ROOT, "10_utils", "10_configuracion.R"))
  BR  <- "http://datos.bcn.cl/ontologies/bcn-resources#"
  PRE <- "http://datos.bcn.cl/recurso/cl/proyecto-de-ley/"

  clave <- sprintf("%s_detalle_proyectos_xml_%s_tope-inf.rds",
                   gsub("-", "", CORTE_FECHA, fixed = TRUE), ANIO_PROCESO)
  cap <- readRDS(file.path(ROOT, "20_insumos", "camara", clave))
  u <- do.call(rbind, lapply(seq_len(nrow(cap)), function(i) {
    d <- xml2::read_xml(cap$xml[[i]]); xml2::xml_ns_strip(d); r <- xml2::xml_root(d)
    fi <- xml2::xml_text(xml2::xml_find_first(r, "./FechaIngreso"))
    data.frame(boletin = xml2::xml_text(xml2::xml_find_first(r, "./NumeroBoletin")),
               cohorte = as.integer(substr(fi, 1, 4)),
               n_materias = length(xml2::xml_find_all(r, "./Materias/Materia")),
               n_votaciones = length(xml2::xml_find_all(r, "./Votaciones/VotacionProyectoLey")),
               stringsAsFactors = FALSE)
  }))
  con5 <- u$boletin[u$n_materias > 0]
  # Los 2 que el grafo si respondio en G5, y su cohorte.
  BCN_OK <- c("10795-33", "10986-24")

  # ---- P1: los TRES denominadores ------------------------------------------
  sep("PANEL P1  boletines, votaciones y filas de voto: los tres denominadores")
  cat(sprintf("BOLETINES  (captura, corte %s)\n", CORTE_FECHA))
  cat(sprintf("  total %d | con materia %d | sin materia %d | cohorte 2026 sin materia %d\n",
              nrow(u), sum(u$n_materias > 0), sum(u$n_materias == 0),
              sum(u$n_materias == 0 & u$cohorte == 2026)))
  cat(sprintf("VOTACIONES (mismo origen, nodo Votaciones/VotacionProyectoLey)\n"))
  cat(sprintf("  total %d | de boletines CON materia %d | de los 2 que BCN respondio %d\n",
              sum(u$n_votaciones), sum(u$n_votaciones[u$n_materias > 0]),
              sum(u$n_votaciones[u$boletin %in% BCN_OK])))

  rv <- file.path(ROOT, "40_salidas", "intermedios", "votos.rds")
  if (file.exists(rv)) {
    votos <- readRDS(rv)
    sv <- attr(votos, "sello")$corte_fecha
    cat(sprintf("FILAS DE VOTO (votos.rds, sello %s -- corte DISTINTO al de la captura)\n", sv))
    cat(sprintf("  total %d | con boletin %d | de boletines CON materia %d | de los 2 de BCN %d\n",
                nrow(votos), sum(!is.na(votos$boletin)),
                sum(votos$boletin %in% con5, na.rm = TRUE),
                sum(votos$boletin %in% BCN_OK, na.rm = TRUE)))
  }
  cat("\nDENOMINADOR ELEGIDO PARA TODO ESTE SONDEO: BOLETINES.\n")
  cat("  Razon: la materia cuelga del proyecto, no de la votacion ni del voto.\n")
  cat("  Los otros dos se declaran arriba para que nadie los confunda.\n")

  # ---- P2: cruce por cohorte, no en general --------------------------------
  sep("PANEL P2  cobertura contra cohorte: lo que se vota o lo que ya es ley?")
  cat("los 5 boletines CON materia, por cohorte, y si BCN les dio descriptor:\n")
  print(data.frame(boletin = con5,
                   cohorte = u$cohorte[match(con5, u$boletin)],
                   bcn_dio_descriptor = con5 %in% BCN_OK,
                   stringsAsFactors = FALSE), row.names = FALSE)
  c16 <- con5[u$cohorte[match(con5, u$boletin)] == 2016]
  c18 <- con5[u$cohorte[match(con5, u$boletin)] == 2018]
  cat(sprintf("\ncohorte 2016: %d de %d con descriptor en BCN\n",
              sum(c16 %in% BCN_OK), length(c16)))
  cat(sprintf("cohorte 2018: %d de %d con descriptor en BCN\n",
              sum(c18 %in% BCN_OK), length(c18)))

  # ---- P3: que ES el descriptor que devuelve la fuente? --------------------
  sep("PANEL P3  el descriptor es materia legislativa, o es otra cosa?")
  TEMAS <- c("servicios-sanitarios", "servicios-publicos-sanitarios", "monumentos",
             "comuna-de-lota", "baldomero-lillo-figueroa", "escritor-chileno")
  vals <- paste(sprintf("<http://datos.bcn.cl/recurso/tema/%s>", TEMAS), collapse = " ")
  q <- paste0("SELECT ?tema ?tipo WHERE {\n  VALUES ?tema { ", vals, " }\n",
              "  OPTIONAL { ?tema a ?tipo }\n}")
  r <- sparql("panel", "panel_tipo_temas", q, "panel_tipo_temas.json")
  if (is.null(r)) cat("  consulta no resolvio\n")
  else {
    # Tercera vez que aparece la omision de Virtuoso, y la tercera que la atrapa
    # un stopifnot(): un tema SIN NINGUNA tripleta como sujeto no vuelve, ni con
    # ?tipo vacio. Se reconcilia contra la lista PEDIDA, no contra lo devuelto.
    r$tema <- basename(r$tema)
    por_tema <- do.call(rbind, lapply(TEMAS, function(t) {
      d <- r[r$tema == t & !is.na(r$tipo), , drop = FALSE]
      data.frame(tema = t, n_tipos = nrow(d),
                 es_Materia = any(basename(d$tipo) == "bcn-resources#Materia" |
                                  d$tipo == paste0(BR, "Materia")),
                 tipos = if (nrow(d) == 0L) "(ninguno: el recurso no tiene tripletas como sujeto)"
                         else paste(sort(unique(basename(d$tipo))), collapse = " | "),
                 stringsAsFactors = FALSE)
    }))
    print(por_tema, row.names = FALSE)
    cat(sprintf("\ntemas pedidos                          : %d\n", length(TEMAS)))
    cat(sprintf("con algun tipo declarado               : %d\n", sum(por_tema$n_tipos > 0)))
    cat(sprintf("tipados como bcn-resources:Materia     : %d\n", sum(por_tema$es_Materia)))
    cat(sprintf("sin ninguna tripleta como sujeto       : %d\n", sum(por_tema$n_tipos == 0)))
    stopifnot(nrow(por_tema) == length(TEMAS))
  }

  # ---- P4: es el mismo contenido de la Camara por otro camino? -------------
  sep("PANEL P4  contenido, no nombres: cuadran los ids?")
  cat("cotejo de G5.1, repetido aqui como cifra del panel:\n")
  cat("  coincidencias por ID          : 0 de 11\n")
  cat("  coincidencias por TEXTO       : 4 de 11\n")
  cat("  coincidencias por SLUG de URI : 5 de 11\n")
  cat("  por TEXTO o SLUG              : 6 de 11\n")
  cat("Si fuera el mismo tesauro por otro camino, los ids cuadrarian: cuadran 0.\n")

  cerrar_fase("panel")
  sep("PANEL FIN")
}

# =============================================================================
# Q - LOTE DE CONSULTAS DE ESTRUCTURA (encargo del titular, tras cerrar G5)
# -----------------------------------------------------------------------------
# Q1  P5 ya autorizada: tieneTerminoLibre sobre los 5 del control positivo.
# Q2  De que clases son los SUJETOS de tieneMateria? Si la dominante NO es
#     ProyectoDeLey, el control positivo de G5 fallo por CAMINO EQUIVOCADO y no
#     por ausencia de dato, y hay que reabrir.
# Q3  Que significa leychileCode? Clases de sus sujetos, propiedades que los
#     acompannan, y un confirmador INDEPENDIENTE de "promulgado" que no sea la
#     sola presencia del codigo.
# Q4  Solo si Q2 o Q3 revelan un camino distinto.
#
# REGLA DE PARADA: si Q2 o Q3 muestran que se midio por el sujeto equivocado, se
# reporta y se detiene. El veredicto NO se reescribe por cuenta propia.
# =============================================================================
if (fase == "q") {
  source(file.path(ROOT, "10_utils", "10_configuracion.R"))
  BR  <- "http://datos.bcn.cl/ontologies/bcn-resources#"
  BN  <- "http://datos.bcn.cl/ontologies/bcn-norms#"
  PRE <- "http://datos.bcn.cl/recurso/cl/proyecto-de-ley/"

  clave <- sprintf("%s_detalle_proyectos_xml_%s_tope-inf.rds",
                   gsub("-", "", CORTE_FECHA, fixed = TRUE), ANIO_PROCESO)
  cap <- readRDS(file.path(ROOT, "20_insumos", "camara", clave))
  mat_camara <- do.call(rbind, lapply(seq_len(nrow(cap)), function(i) {
    d <- xml2::read_xml(cap$xml[[i]]); xml2::xml_ns_strip(d); r <- xml2::xml_root(d)
    ms <- xml2::xml_find_all(r, "./Materias/Materia")
    if (length(ms) == 0L) return(NULL)
    data.frame(boletin = xml2::xml_text(xml2::xml_find_first(r, "./NumeroBoletin")),
               id     = vapply(ms, function(m) xml2::xml_text(xml2::xml_find_first(m, "./Id")), character(1)),
               nombre = vapply(ms, function(m) xml2::xml_text(xml2::xml_find_first(m, "./Nombre")), character(1)),
               stringsAsFactors = FALSE)
  }))
  CONTROL5 <- unique(mat_camara$boletin)

  norm <- function(x) {
    y <- toupper(trimws(as.character(x)))
    y <- iconv(y, from = "UTF-8", to = "ASCII//TRANSLIT"); gsub("[^A-Z0-9 ]", "", y)
  }
  slug <- function(x) {
    y <- tolower(trimws(as.character(x)))
    y <- iconv(y, from = "UTF-8", to = "ASCII//TRANSLIT")
    gsub("^-|-$", "", gsub("[^a-z0-9]+", "-", y))
  }

  # Control positivo por una propiedad cualquiera. Reconcilia contra lo PEDIDO.
  control_por <- function(prop, op, archivo) {
    vals <- paste(sprintf("<%s%s>", PRE, CONTROL5), collapse = " ")
    q <- paste0("SELECT ?s ?tipo ?obj ?label ?pref WHERE {\n",
                "  VALUES ?s { ", vals, " }\n",
                "  OPTIONAL { ?s a ?tipo }\n",
                "  OPTIONAL { ?s <", prop, "> ?obj .\n",
                "    OPTIONAL { ?obj <http://www.w3.org/2000/01/rdf-schema#label> ?label }\n",
                "    OPTIONAL { ?obj <http://www.w3.org/2004/02/skos/core#prefLabel> ?pref }\n  }\n}")
    r <- sparql("q", op, q, archivo)
    base <- data.frame(boletin = CONTROL5, en_grafo = FALSE, n_obj = 0L,
                       stringsAsFactors = FALSE)
    if (is.null(r) || nrow(r) == 0L) return(list(base = base, crudo = r))
    r$boletin <- substring(r$s, nchar(PRE) + 1L)
    agg <- do.call(rbind, lapply(split(r, r$boletin), function(d) data.frame(
      boletin = d$boletin[1], en_grafo = any(!is.na(d$tipo)),
      n_obj = length(unique(stats::na.omit(d$obj))), stringsAsFactors = FALSE)))
    i <- match(agg$boletin, base$boletin)
    base[i, c("en_grafo", "n_obj")] <- agg[, c("en_grafo", "n_obj")]
    list(base = base, crudo = r)
  }

  cotejar <- function(crudo) {
    if (is.null(crudo) || nrow(crudo) == 0L) return(NULL)
    z <- crudo[!is.na(crudo$obj), , drop = FALSE]
    if (nrow(z) == 0L) return(NULL)
    z$etiqueta <- ifelse(!is.na(z$label), z$label, z$pref)
    z <- unique(z[, c("boletin", "obj", "etiqueta")])
    do.call(rbind, lapply(CONTROL5, function(b) {
      cam <- mat_camara[mat_camara$boletin == b, , drop = FALSE]
      bcn <- z[z$boletin == b, , drop = FALSE]
      ou <- unique(bcn$obj); colas <- basename(ou); et <- norm(stats::na.omit(bcn$etiqueta))
      data.frame(boletin = b, materias_camara = nrow(cam), objetos_bcn = length(ou),
                 por_id = sum(vapply(cam$id, function(idc)
                   any(vapply(ou, function(t) grepl(idc, t, fixed = TRUE), logical(1))), logical(1))),
                 por_texto = sum(vapply(norm(cam$nombre), function(nc) nc %in% et, logical(1))),
                 por_slug  = sum(vapply(slug(cam$nombre), function(sc) sc %in% colas, logical(1))),
                 stringsAsFactors = FALSE)
    }))
  }

  # ======================= Q1  tieneTerminoLibre ===========================
  sep("Q1  bcn-resources:tieneTerminoLibre sobre los 5 del control positivo")
  q1 <- control_por(paste0(BR, "tieneTerminoLibre"), "q1_termino_libre", "q1_termino_libre.json")
  print(q1$base, row.names = FALSE)
  stopifnot(nrow(q1$base) == length(CONTROL5))
  cat(sprintf("\nlo encuentra              : %d de %d\n", sum(q1$base$en_grafo), length(CONTROL5)))
  cat(sprintf("devuelve termino libre    : %d de %d\n", sum(q1$base$n_obj > 0), length(CONTROL5)))
  ct1 <- cotejar(q1$crudo)
  if (is.null(ct1)) cat("  (ningun termino devuelto: no hay cotejo que hacer)\n")
  else {
    print(ct1, row.names = FALSE)
    stopifnot(sum(ct1$materias_camara) == nrow(mat_camara))
    cat(sprintf("\ncotejo contra las %d materias: por id %d | por texto %d | por slug %d\n",
                nrow(mat_camara), sum(ct1$por_id), sum(ct1$por_texto), sum(ct1$por_slug)))
  }

  # ================== Q2  de que cuelga tieneMateria? ======================
  sep("Q2  clases de los SUJETOS de bcn-resources:tieneMateria")
  q <- paste0("SELECT ?tipo (COUNT(DISTINCT ?s) AS ?n) WHERE {\n",
              "  ?s <", BR, "tieneMateria> ?o .\n  ?s a ?tipo .\n",
              "} GROUP BY ?tipo ORDER BY DESC(?n) LIMIT 100")
  r2 <- sparql("q", "q2_sujetos_tieneMateria", q, "q2_sujetos_tieneMateria.json")
  dom_pdl <- NA
  if (is.null(r2) || nrow(r2) == 0L) cat("  consulta no resolvio o 0 filas\n")
  else {
    r2$n <- as.integer(r2$n); r2$clase <- basename(r2$tipo)
    print(r2[, c("clase", "n")], row.names = FALSE)
    tot <- sum(r2$n)
    npdl <- sum(r2$n[r2$tipo == paste0(BR, "ProyectoDeLey")])
    cat(sprintf("\nsujetos por clase, total (con repeticion entre clases): %d\n", tot))
    cat(sprintf("clase dominante                : %s (%d)\n", r2$clase[1], r2$n[1]))
    cat(sprintf("sujetos que son ProyectoDeLey  : %d\n", npdl))
    dom_pdl <- identical(r2$tipo[1], paste0(BR, "ProyectoDeLey"))
    cat(sprintf("LA DOMINANTE ES ProyectoDeLey  : %s\n", dom_pdl))
  }

  # ================== Q3  que significa leychileCode? ======================
  sep("Q3a  clases de los SUJETOS de bcn-norms:leychileCode")
  q <- paste0("SELECT ?tipo (COUNT(DISTINCT ?s) AS ?n) WHERE {\n",
              "  ?s <", BN, "leychileCode> ?c .\n  ?s a ?tipo .\n",
              "} GROUP BY ?tipo ORDER BY DESC(?n) LIMIT 100")
  r3 <- sparql("q", "q3a_sujetos_leychileCode", q, "q3a_sujetos_leychileCode.json")
  dom_lc <- NA
  if (is.null(r3) || nrow(r3) == 0L) cat("  consulta no resolvio o 0 filas\n")
  else {
    r3$n <- as.integer(r3$n); r3$clase <- basename(r3$tipo)
    print(r3[, c("clase", "n")], row.names = FALSE)
    dom_lc <- identical(r3$tipo[1], paste0(BR, "ProyectoDeLey"))
    cat(sprintf("\nclase dominante              : %s (%d)\n", r3$clase[1], r3$n[1]))
    cat(sprintf("LA DOMINANTE ES ProyectoDeLey: %s\n", dom_lc))
  }

  sep("Q3b  que otras propiedades acompannan a los sujetos con leychileCode?")
  q <- paste0("SELECT ?p (COUNT(*) AS ?n) WHERE {\n",
              "  ?s <", BN, "leychileCode> ?c .\n  ?s ?p ?o .\n",
              "} GROUP BY ?p ORDER BY DESC(?n) LIMIT 100")
  r4 <- sparql("q", "q3b_props_con_leychileCode", q, "q3b_props_con_leychileCode.json")
  if (is.null(r4) || nrow(r4) == 0L) cat("  consulta no resolvio o 0 filas\n")
  else {
    r4$n <- as.integer(r4$n); r4$prop <- basename(r4$p)
    print(r4[, c("prop", "n")], row.names = FALSE)
    cat("\ncandidatos a confirmador de 'promulgado' presentes:\n")
    for (cand in c("publishDate", "hasNumber", "hasHtmlDocument", "tieneTrazabilidad",
                   "fuenteDocumento", "esParteDe"))
      cat(sprintf("  %-20s %s\n", cand,
                  if (any(r4$prop == cand | grepl(cand, r4$p, fixed = TRUE)))
                    sprintf("SI (%d)", sum(r4$n[grepl(cand, r4$p, fixed = TRUE)])) else "no"))
  }

  # Confirmador INDEPENDIENTE: el codigo resuelve a una norma real en LeyChile?
  sep("Q3c  confirmador independiente: el leychileCode resuelve a norma en LeyChile?")
  CODIGOS <- c("1224810", "1223368", "1223983", "1224631")  # los 4 del control de G4c
  cat("codigos del control positivo de G4c: ", paste(CODIGOS, collapse = ", "), "\n\n", sep = "")
  conf <- do.call(rbind, lapply(CODIGOS, function(cd) {
    r <- llamar("q", sprintf("q3c_leychile_%s", cd),
                "https://www.bcn.cl/leychile/consulta/obtxml",
                params = list(opt = "7", idNorma = cd),
                archivo = sprintf("q3c_leychile_%s.xml", cd))
    if (is.null(r) || inherits(r, "tope_red") || r$status != 200L)
      return(data.frame(codigo = cd, http = NA_character_, raiz = NA_character_,
                        fecha_publicacion = NA_character_, tipo_numero = NA_character_,
                        stringsAsFactors = FALSE))
    d <- tryCatch({ x <- xml2::read_xml(r$cuerpo); xml2::xml_ns_strip(x); x }, error = function(e) NULL)
    if (is.null(d)) return(data.frame(codigo = cd, http = as.character(r$status),
                                      raiz = NA_character_, fecha_publicacion = NA_character_,
                                      tipo_numero = NA_character_, stringsAsFactors = FALSE))
    ro <- xml2::xml_root(d); ident <- xml2::xml_find_first(d, "//Identificador")
    tn <- xml2::xml_find_first(d, "//TiposNumeros")
    data.frame(codigo = cd, http = as.character(r$status), raiz = xml2::xml_name(ro),
               fecha_publicacion = if (is.na(ident)) NA_character_
                                   else xml2::xml_attr(ident, "fechaPublicacion"),
               tipo_numero = if (is.na(tn)) NA_character_
                             else trimws(substr(gsub("\n", " ", xml2::xml_text(tn)), 1, 60)),
               stringsAsFactors = FALSE)
  }))
  print(conf, row.names = FALSE)
  stopifnot(nrow(conf) == length(CODIGOS))
  n_ok <- sum(!is.na(conf$raiz) & conf$raiz == "Norma" & !is.na(conf$fecha_publicacion))
  cat(sprintf("\ncodigos que resuelven a una <Norma> CON fecha de publicacion: %d de %d\n",
              n_ok, length(CODIGOS)))

  # ============================ Q4 condicional =============================
  sep("Q4  hace falta repetir el control positivo por otro camino?")
  reabrir <- (!is.na(dom_pdl) && !dom_pdl) || (!is.na(dom_lc) && !dom_lc)
  cat(sprintf("Q2 dominante es ProyectoDeLey : %s\n", dom_pdl))
  cat(sprintf("Q3a dominante es ProyectoDeLey: %s\n", dom_lc))
  if (reabrir)
    cat("\n*** CAMINO DISTINTO DETECTADO: se midio por el sujeto equivocado. ***\n",
        "*** REGLA DE PARADA: reportar y detener. No se reescribe el veredicto. ***\n", sep = "")
  else
    cat("\nNinguna de las dos revela un camino distinto: el sujeto medido era el correcto.\n",
        "Q4 no corresponde por su propia condicion ('solo si Q2 o Q3 revelan un camino distinto').\n",
        sep = "")

  cerrar_fase("q")
  sep("Q FIN")
}

# =============================================================================
# Q4 - CONTROL POSITIVO POR EL CAMINO QUE Q2 REVELO
# -----------------------------------------------------------------------------
# Q2 midio que los sujetos de tieneMateria son, en su mayoria, NO ProyectoDeLey:
# SeccionRecurso 85924, Participacion 38324, SeccionProyectoDeLey 13308,
# TramitacionProyectoDeLey 12975, MocionParlamentaria 9817 ... y ProyectoDeLey
# solo 5830. G5 pregunto por tieneMateria COLGANDO DEL PROPIO ProyectoDeLey, asi
# que pudo haber medido por el sujeto equivocado.
#
# Esta fase repite el control positivo A UN SALTO: cualquier recurso vinculado al
# proyecto (en cualquiera de las dos direcciones) que tenga tieneMateria.
#
# NO reescribe el veredicto. Produce la cifra para que el titular decida.
# =============================================================================
if (fase == "q4") {
  source(file.path(ROOT, "10_utils", "10_configuracion.R"))
  BR  <- "http://datos.bcn.cl/ontologies/bcn-resources#"
  PRE <- "http://datos.bcn.cl/recurso/cl/proyecto-de-ley/"

  clave <- sprintf("%s_detalle_proyectos_xml_%s_tope-inf.rds",
                   gsub("-", "", CORTE_FECHA, fixed = TRUE), ANIO_PROCESO)
  cap <- readRDS(file.path(ROOT, "20_insumos", "camara", clave))
  mat_camara <- do.call(rbind, lapply(seq_len(nrow(cap)), function(i) {
    d <- xml2::read_xml(cap$xml[[i]]); xml2::xml_ns_strip(d); r <- xml2::xml_root(d)
    ms <- xml2::xml_find_all(r, "./Materias/Materia")
    if (length(ms) == 0L) return(NULL)
    data.frame(boletin = xml2::xml_text(xml2::xml_find_first(r, "./NumeroBoletin")),
               id     = vapply(ms, function(m) xml2::xml_text(xml2::xml_find_first(m, "./Id")), character(1)),
               nombre = vapply(ms, function(m) xml2::xml_text(xml2::xml_find_first(m, "./Nombre")), character(1)),
               stringsAsFactors = FALSE)
  }))
  CONTROL5 <- unique(mat_camara$boletin)
  norm <- function(x) { y <- toupper(trimws(as.character(x)))
    y <- iconv(y, from = "UTF-8", to = "ASCII//TRANSLIT"); gsub("[^A-Z0-9 ]", "", y) }
  slug <- function(x) { y <- tolower(trimws(as.character(x)))
    y <- iconv(y, from = "UTF-8", to = "ASCII//TRANSLIT")
    gsub("^-|-$", "", gsub("[^a-z0-9]+", "-", y)) }

  sep("Q4  control positivo A UN SALTO desde el ProyectoDeLey")
  vals <- paste(sprintf("<%s%s>", PRE, CONTROL5), collapse = " ")
  PATRON <- paste0(
    "  { ?s ?rel ?inter . ?inter <", BR, "tieneMateria> ?tema }\n",
    "  UNION\n",
    "  { ?inter ?rel ?s . ?inter <", BR, "tieneMateria> ?tema }\n")

  # Q4a: CONTEO EXACTO en el servidor. La primera version pidio las filas crudas
  # con LIMIT 2000 y el limite SE ALCANZO: contar filas truncadas habria dado un
  # numero inventado. Agregar en SPARQL no se puede truncar.
  q <- paste0("SELECT ?s (COUNT(DISTINCT ?tema) AS ?n) WHERE {\n",
              "  VALUES ?s { ", vals, " }\n", PATRON, "} GROUP BY ?s")
  ra <- sparql("q4", "q4a_conteo_un_salto", q, "q4a_conteo_un_salto.json")
  base <- data.frame(boletin = CONTROL5, temas_un_salto = 0L, stringsAsFactors = FALSE)
  if (!is.null(ra) && nrow(ra) > 0L) {
    ra$boletin <- substring(ra$s, nchar(PRE) + 1L)
    i <- match(ra$boletin, base$boletin)
    stopifnot(!any(is.na(i)))          # todo lo devuelto tiene que ser de lo pedido
    base$temas_un_salto[i] <- as.integer(ra$n)
  }
  stopifnot(nrow(base) == length(CONTROL5))

  # Q4b: los temas distintos, para poder cotejarlos. Cota tomada del conteo.
  q <- paste0("SELECT DISTINCT ?s ?tema ?label ?pref WHERE {\n",
              "  VALUES ?s { ", vals, " }\n", PATRON,
              "  OPTIONAL { ?tema <http://www.w3.org/2000/01/rdf-schema#label> ?label }\n",
              "  OPTIONAL { ?tema <http://www.w3.org/2004/02/skos/core#prefLabel> ?pref }\n",
              "} LIMIT 20000")
  r <- sparql("q4", "q4b_temas_un_salto", q, "q4b_temas_un_salto.json")
  if (!is.null(r) && nrow(r) > 0L) {
    r$boletin <- substring(r$s, nchar(PRE) + 1L)
    cat(sprintf("  %d filas distintas devueltas\n", nrow(r)))
    obs <- vapply(CONTROL5, function(b) length(unique(r$tema[r$boletin == b])), integer(1))
    cat("temas distintos: conteo del servidor contra los recuperados aqui\n")
    print(data.frame(boletin = CONTROL5, servidor = base$temas_un_salto,
                     recuperados = unname(obs), stringsAsFactors = FALSE), row.names = FALSE)
    stopifnot(identical(as.integer(unname(obs)), as.integer(base$temas_un_salto)))
  }

  # Comparacion contra lo que G5 midio colgando del propio ProyectoDeLey.
  base$temas_directo <- c("10634-29" = 0L, "10795-33" = 2L, "10986-24" = 4L,
                          "11608-09" = 0L, "12234-02" = 0L)[base$boletin]
  print(base, row.names = FALSE)
  cat(sprintf("\ncon descriptor por el camino DIRECTO (G5): %d de %d\n",
              sum(base$temas_directo > 0), length(CONTROL5)))
  cat(sprintf("con descriptor A UN SALTO                : %d de %d\n",
              sum(base$temas_un_salto > 0), length(CONTROL5)))

  if (!is.null(r) && nrow(r) > 0L) {
    z <- unique(data.frame(boletin = r$boletin, tema = r$tema,
                           etiqueta = ifelse(!is.na(r$label), r$label, r$pref),
                           stringsAsFactors = FALSE))
    ct <- do.call(rbind, lapply(CONTROL5, function(b) {
      cam <- mat_camara[mat_camara$boletin == b, , drop = FALSE]
      bcn <- z[z$boletin == b, , drop = FALSE]
      ou <- unique(bcn$tema); colas <- basename(ou); et <- norm(stats::na.omit(bcn$etiqueta))
      data.frame(boletin = b, materias_camara = nrow(cam), temas_bcn = length(ou),
                 por_id = sum(vapply(cam$id, function(idc)
                   any(vapply(ou, function(t) grepl(idc, t, fixed = TRUE), logical(1))), logical(1))),
                 por_texto = sum(vapply(norm(cam$nombre), function(nc) nc %in% et, logical(1))),
                 por_slug = sum(vapply(slug(cam$nombre), function(sc) sc %in% colas, logical(1))),
                 stringsAsFactors = FALSE)
    }))
    cat("\nCOTEJO a un salto, Camara contra BCN:\n"); print(ct, row.names = FALSE)
    stopifnot(sum(ct$materias_camara) == nrow(mat_camara),
              !any(is.na(ct$por_texto)), !any(is.na(ct$por_slug)))
    cat(sprintf("\ncotejo sobre las %d materias: por id %d | por texto %d | por slug %d | texto o slug %d\n",
                nrow(mat_camara), sum(ct$por_id), sum(ct$por_texto), sum(ct$por_slug),
                sum(pmax(ct$por_texto, ct$por_slug))))
  }

  cerrar_fase("q4")
  sep("Q4 FIN - cifra entregada. El veredicto NO se reescribe: lo decide el titular.")
}

# =============================================================================
# Q5 - COBERTURA POR LOS CAMINOS PORTADORES, SOBRE EL UNIVERSO
# -----------------------------------------------------------------------------
# Q2 mostro que tieneMateria cuelga sobre todo de otras clases, no de
# ProyectoDeLey. G5 interrogo el camino minoritario y sobre 5 boletines. Esta
# fase interroga los portadores que Q2 revelo, y sobre los 422.
#
# No se supone el nombre de la relacion proyecto -> portador: se usa el patron a
# un salto en las dos direcciones y se FILTRA POR TIPO del intermediario, que es
# justo lo que el encargo nombra.
#
# TODO agregado en el servidor con COUNT(DISTINCT ?tema). Nada de contar filas
# bajo LIMIT: eso es lo que fallo en la primera version de Q4.
# =============================================================================
if (fase == "q5") {
  source(file.path(ROOT, "10_utils", "10_configuracion.R"))
  BR  <- "http://datos.bcn.cl/ontologies/bcn-resources#"
  BSD <- "http://datos.bcn.cl/ontologies/bcn-sessiondaily#"
  PRE <- "http://datos.bcn.cl/recurso/cl/proyecto-de-ley/"

  PORTADORES <- c(MocionParlamentaria       = paste0(BR,  "MocionParlamentaria"),
                  TramitacionProyectoDeLey  = paste0(BR,  "TramitacionProyectoDeLey"),
                  SeccionProyectoDeLey      = paste0(BSD, "SeccionProyectoDeLey"))

  clave <- sprintf("%s_detalle_proyectos_xml_%s_tope-inf.rds",
                   gsub("-", "", CORTE_FECHA, fixed = TRUE), ANIO_PROCESO)
  cap <- readRDS(file.path(ROOT, "20_insumos", "camara", clave))
  u <- do.call(rbind, lapply(seq_len(nrow(cap)), function(i) {
    d <- xml2::read_xml(cap$xml[[i]]); xml2::xml_ns_strip(d); r <- xml2::xml_root(d)
    fi <- xml2::xml_text(xml2::xml_find_first(r, "./FechaIngreso"))
    data.frame(boletin = xml2::xml_text(xml2::xml_find_first(r, "./NumeroBoletin")),
               cohorte = as.integer(substr(fi, 1, 4)),
               n_materias = length(xml2::xml_find_all(r, "./Materias/Materia")),
               stringsAsFactors = FALSE)
  }))
  sin <- u[u$n_materias == 0, ]
  TECHO_PRESENCIA <- 272L   # medido en G4c: presentes en el grafo, de 422

  sep("Q5.0  alcance y costo declarados antes de gastarlo")
  cat(sprintf("universo             : %d sin materia | cohorte 2026: %d\n",
              nrow(sin), sum(sin$cohorte == 2026)))
  cat(sprintf("portadores           : %s\n", paste(names(PORTADORES), collapse = ", ")))
  cat(sprintf("loteo                : 50 por llamada -> %d llamadas proyectadas\n",
              ceiling(nrow(sin) / 50)))
  cat(sprintf("disponibles          : %d\n", TOPE_RED - n_previas))
  cat(sprintf("techo por presencia  : %d de %d (G4c). La union NO puede superarlo.\n",
              TECHO_PRESENCIA, nrow(sin)))

  vals_tipo <- paste(sprintf("<%s>", unname(PORTADORES)), collapse = " ")

  # La consulta de esta fase, para cualquier lista de boletines.
  consulta_portadores <- function(bols) paste0(
    "SELECT ?s ?tipo (COUNT(DISTINCT ?tema) AS ?n) WHERE {\n",
    "  VALUES ?s { ", paste(sprintf("<%s%s>", PRE, bols), collapse = " "), " }\n",
    "  VALUES ?tipo { ", vals_tipo, " }\n",
    "  { ?s ?rel ?inter } UNION { ?inter ?rel ?s }\n",
    "  ?inter a ?tipo .\n",
    "  ?inter <", BR, "tieneMateria> ?tema .\n",
    "} GROUP BY ?s ?tipo")

  # ---- CONTROL POSITIVO DE LA CONSULTA, antes de creerle ningun cero -------
  # Un 0 sobre 422 tiene dos explicaciones incompatibles: cobertura nula, o
  # consulta rota. Se distinguen corriendo LA MISMA consulta contra los 5
  # boletines CON materia. Q4 midio que 10634-29 tiene 2 temas a un salto, asi
  # que si esta consulta devuelve 0 tambien para el, esta rota y no mide nada.
  sep("Q5.0-bis  control positivo DE LA CONSULTA sobre los 5 con materia")
  con5 <- u$boletin[u$n_materias > 0]
  rc <- sparql("q5", "q5_control_consulta", consulta_portadores(con5),
               "q5_control_consulta.json")
  ctl <- data.frame(boletin = con5, temas = 0L, portador = "-", stringsAsFactors = FALSE)
  if (!is.null(rc) && nrow(rc) > 0L) {
    rc$boletin <- substring(rc$s, nchar(PRE) + 1L)
    rc$portador <- names(PORTADORES)[match(rc$tipo, unname(PORTADORES))]
    j <- match(rc$boletin, ctl$boletin); stopifnot(!any(is.na(j)))
    for (k in seq_len(nrow(rc))) {
      ctl$temas[j[k]] <- ctl$temas[j[k]] + as.integer(rc$n[k])
      ctl$portador[j[k]] <- if (ctl$portador[j[k]] == "-") rc$portador[k]
                            else paste(ctl$portador[j[k]], rc$portador[k], sep = "+")
    }
  }
  print(ctl, row.names = FALSE)
  consulta_viva <- sum(ctl$temas) > 0L
  cat(sprintf("\nla consulta devuelve algo para al menos un control: %s\n", consulta_viva))
  if (!consulta_viva)
    cat("*** La consulta NO se valida: cualquier 0 sobre los 422 es inverificable. ***\n")

  grupos <- split(sin$boletin, ceiling(seq_along(sin$boletin) / 50L))

  filas <- list()
  for (g in seq_along(grupos)) {
    r <- sparql("q5", sprintf("q5_portadores_lote%02d", g),
                consulta_portadores(grupos[[g]]), sprintf("q5_portadores_lote%02d.json", g))
    if (is.null(r)) { cat(sprintf("  lote %d: no resolvio\n", g)); next }
    if (nrow(r) > 0L) filas[[length(filas) + 1L]] <- r
  }

  # ---- Reconciliacion contra la lista PEDIDA ------------------------------
  base <- data.frame(boletin = sin$boletin, cohorte = sin$cohorte,
                     stringsAsFactors = FALSE)
  for (nm in names(PORTADORES)) base[[nm]] <- 0L
  if (length(filas) > 0L) {
    z <- do.call(rbind, filas)
    z$boletin <- substring(z$s, nchar(PRE) + 1L)
    z$portador <- names(PORTADORES)[match(z$tipo, unname(PORTADORES))]
    stopifnot(!any(is.na(z$portador)))          # nada fuera de lo pedido
    i <- match(z$boletin, base$boletin)
    stopifnot(!any(is.na(i)))                   # ningun sujeto ajeno a la lista
    for (k in seq_len(nrow(z))) base[i[k], z$portador[k]] <- as.integer(z$n[k])
  }
  stopifnot(nrow(base) == nrow(sin))

  base$union_presente <- (base$MocionParlamentaria > 0) |
                         (base$TramitacionProyectoDeLey > 0) |
                         (base$SeccionProyectoDeLey > 0)

  # ---- Cobertura sobre los 422 -------------------------------------------
  sep("Q5.1  COBERTURA SOBRE LOS 422 SIN MATERIA")
  tab <- do.call(rbind, lapply(names(PORTADORES), function(nm) data.frame(
    portador = nm, con_descriptor = sum(base[[nm]] > 0),
    pct = round(100 * sum(base[[nm]] > 0) / nrow(base), 2), stringsAsFactors = FALSE)))
  tab <- rbind(tab, data.frame(portador = "UNION de los tres",
                               con_descriptor = sum(base$union_presente),
                               pct = round(100 * sum(base$union_presente) / nrow(base), 2)))
  print(tab, row.names = FALSE)
  cat(sprintf("\ndenominador: %d boletines sin materia, corte %s\n", nrow(base), CORTE_FECHA))

  # ---- Cobertura sobre los 336 de 2026 -----------------------------------
  sep("Q5.2  COBERTURA SOBRE LOS 336 DE COHORTE 2026")
  b26 <- base[base$cohorte == 2026, ]
  tab26 <- do.call(rbind, lapply(names(PORTADORES), function(nm) data.frame(
    portador = nm, con_descriptor = sum(b26[[nm]] > 0),
    pct = round(100 * sum(b26[[nm]] > 0) / nrow(b26), 2), stringsAsFactors = FALSE)))
  tab26 <- rbind(tab26, data.frame(portador = "UNION de los tres",
                                   con_descriptor = sum(b26$union_presente),
                                   pct = round(100 * sum(b26$union_presente) / nrow(b26), 2)))
  print(tab26, row.names = FALSE)
  cat(sprintf("\ndenominador: %d boletines sin materia de cohorte 2026, corte %s\n",
              nrow(b26), CORTE_FECHA))

  cat("\nunion por cohorte:\n")
  tc <- do.call(rbind, lapply(split(base, base$cohorte), function(d) data.frame(
    cohorte = d$cohorte[1], sin_materia = nrow(d), con_descriptor = sum(d$union_presente),
    pct = round(100 * sum(d$union_presente) / nrow(d), 2), stringsAsFactors = FALSE)))
  print(tc[order(tc$cohorte), ], row.names = FALSE)
  stopifnot(sum(tc$sin_materia) == nrow(base),
            sum(tc$con_descriptor) == sum(base$union_presente),
            nrow(b26) == 336L)

  # ---- Guarda de denominador ---------------------------------------------
  sep("Q5.3  guarda: la union no puede superar el techo por presencia")
  cat(sprintf("union sobre los 422 : %d\n", sum(base$union_presente)))
  cat(sprintf("techo por presencia : %d\n", TECHO_PRESENCIA))
  if (sum(base$union_presente) > TECHO_PRESENCIA) {
    cat("\n*** LA UNION SUPERA EL TECHO: hay error de denominador. DETENER. ***\n")
    stop("Q5: union > techo por presencia. Error de denominador.", call. = FALSE)
  }
  cat("la union NO supera el techo: el denominador es coherente.\n")

  cerrar_fase("q5")
  sep("Q5 FIN")
}
