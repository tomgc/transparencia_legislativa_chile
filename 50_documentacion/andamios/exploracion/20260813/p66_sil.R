# =============================================================================
# P-66 acto A - REPRODUCTOR del sondeo y censo del SIL
# -----------------------------------------------------------------------------
# Uso: Rscript 20_insumos/exploracion/20260813/p66_sil.R <fase>
#      fase: "g3" (prueba de vida y controles) | "g4" (censo del universo)
#
# SOLO LECTURA sobre el repositorio. Todo lo que descarga va a
# 20_insumos/exploracion/20260813/ (gitignorada). 20_insumos/camara/ NO se toca.
# Ninguna respuesta con status distinto de 200 se persiste (🔒 del encargo):
# cachear una pagina de error convierte un fallo transitorio en dato falso
# permanente. El manifiesto SI registra la llamada fallida, para que quien lea
# distinga "no existe" de "no respondio hoy".
#
# Presupuesto de red del encargo §4: 20 llamadas en G3, 560 en G4, 600 total.
# El contador es duro: al alcanzarlo, stop().
# =============================================================================

suppressWarnings(suppressMessages({
  ROOT <- rprojroot::find_root(rprojroot::has_file(".here"))
  source(file.path(ROOT, "10_utils", "10_utils.R"))
  instalar_si_falta(c("httr", "xml2"))
  source(file.path(ROOT, "10_utils", "10_configuracion.R"))
}))
options(width = 200)

DIR <- file.path(ROOT, "20_insumos", "exploracion", "20260813")
fs::dir_create(DIR)
MANIFIESTO <- file.path(DIR, "p66_manifiesto_llamadas.csv")

BASE_SIL <- "https://tramitacion.senado.cl/wspublico/"
PAUSA    <- 0.35   # cortesia con la fuente, del orden del patron ya usado

TOPE_G3 <- 20L
TOPE_G4 <- 560L

fase <- commandArgs(trailingOnly = TRUE)[1]
if (is.na(fase)) fase <- "g3"

# ---- Contador duro de llamadas ----------------------------------------------
CONTADOR <- new.env(parent = emptyenv())
CONTADOR$n <- 0L
CONTADOR$tope <- if (identical(fase, "g3")) TOPE_G3 else TOPE_G4

# El boletin de la Camara es NNNNN-NN; el SIL toma solo la parte previa al guion.
numero_de_boletin <- function(b) sub("-.*$", "", b)

# ---- Descarga: persiste solo 200, mide latencia, registra siempre -----------
bajar_sil <- function(num, destino) {
  if (CONTADOR$n >= CONTADOR$tope)
    stop(sprintf("p66_sil: tope de %d llamadas alcanzado en la fase %s.",
                 CONTADOR$tope, fase), call. = FALSE)
  ruta <- file.path(DIR, destino)
  url  <- paste0(BASE_SIL, "tramitacion.php")
  t0 <- Sys.time()
  r <- tryCatch(
    httr::GET(url, query = list(boletin = num), httr::timeout(60),
              httr::user_agent("transparencia_legislativa_chile (R; medicion P-66, datos publicos)")),
    error = function(e) e)
  ms <- as.numeric(difftime(Sys.time(), t0, units = "secs")) * 1000
  CONTADOR$n <- CONTADOR$n + 1L

  registrar <- function(status, bytes, nota) {
    fila <- data.frame(fase = fase, boletin_num = num, destino = destino,
                       status = status, bytes = bytes,
                       latencia_ms = round(ms, 1), nota = nota,
                       stringsAsFactors = FALSE)
    utils::write.table(fila, MANIFIESTO, sep = ",", row.names = FALSE,
                       col.names = !file.exists(MANIFIESTO),
                       append = file.exists(MANIFIESTO))
  }
  if (inherits(r, "error")) {
    registrar(NA_integer_, NA_integer_, conditionMessage(r))
    Sys.sleep(PAUSA)
    return(list(ok = FALSE, status = NA_integer_, ruta = NA_character_, ms = ms))
  }
  st <- httr::status_code(r)
  crudo <- httr::content(r, as = "raw")
  if (st != 200L) {
    registrar(st, length(crudo), "no persistido (status != 200)")
    Sys.sleep(PAUSA)
    return(list(ok = FALSE, status = st, ruta = NA_character_, ms = ms))
  }
  writeBin(crudo, ruta)
  registrar(st, length(crudo), "ok")
  Sys.sleep(PAUSA)
  list(ok = TRUE, status = st, ruta = ruta, ms = ms, bytes = length(crudo))
}

leer_xml_local <- function(ruta) {
  if (is.na(ruta) || !file.exists(ruta)) return(NULL)
  tryCatch(xml2::read_xml(ruta), error = function(e) NULL)
}

# ---- Clasificacion de la respuesta (A82: forma, no status) ------------------
# Devuelve la estructura observada, sin decidir por el codigo de estado.
clasificar <- function(doc, num_pedido) {
  if (is.null(doc))
    return(list(estado = "sin_respuesta", n_tramites = 0L, boletin_devuelto = NA_character_,
                root = NA_character_, hijos = ""))
  root <- xml2::xml_root(doc)
  nom_root <- xml2::xml_name(root)
  proyectos <- xml2::xml_find_all(doc, "//proyecto")
  bol_nodo  <- xml2::xml_find_all(doc, "//boletin")
  tramites  <- xml2::xml_find_all(doc, "//tramite")
  bol_dev <- if (length(bol_nodo) > 0) xml2::xml_text(bol_nodo[[1]]) else NA_character_
  hijos <- if (length(proyectos) > 0)
    paste(unique(xml2::xml_name(xml2::xml_children(proyectos[[1]]))), collapse = ", ") else ""
  estado <- if (length(proyectos) == 0 && length(bol_nodo) == 0) "no_existe"
            else if (length(tramites) == 0) "existe_sin_tramites"
            else "existe_con_tramites"
  list(estado = estado, n_tramites = length(tramites), boletin_devuelto = bol_dev,
       root = nom_root, hijos = hijos, n_proyectos = length(proyectos))
}

# ---- Busqueda de la llave tambien en URI/atributo (A83) ---------------------
buscar_llave <- function(doc, num) {
  if (is.null(doc)) return("sin respuesta")
  texto_todo <- paste(xml2::xml_text(xml2::xml_find_all(doc, "//*")), collapse = " ")
  attrs <- unlist(lapply(xml2::xml_find_all(doc, "//*"), function(n)
    as.character(xml2::xml_attrs(n))), use.names = FALSE)
  attr_todo <- paste(attrs, collapse = " ")
  paste0("literal_en_texto=", grepl(num, texto_todo, fixed = TRUE),
         " literal_en_atributos=", grepl(num, attr_todo, fixed = TRUE),
         " n_atributos=", length(attrs))
}

# =============================================================================
# FASE G3 - prueba de vida y controles
# =============================================================================
fase_g3 <- function() {
  universo <- readRDS(file.path(DIR, "p66_g1_universo.rds"))$boletines
  set.seed(20260813)
  positivos <- sample(universo, 5)

  # Control negativo (A84): misma serie (5 digitos, mismo formato), numero que la
  # Camara no ha emitido. Se construye por encima del maximo observado + 30000
  # para que sea estructuralmente identico y con certeza inexistente.
  nums_univ <- suppressWarnings(as.integer(numero_de_boletin(universo)))
  tope_real <- max(nums_univ, na.rm = TRUE)
  negativos <- as.character(seq(tope_real + 30000L, by = 1L, length.out = 5))

  cat("\n=== G3 - PRUEBA DE VIDA DEL SIL ===\n")
  cat("maximo boletin real del universo:", tope_real, "\n")
  cat("control positivo (5 del universo G1):", paste(positivos, collapse = ", "), "\n")
  cat("control negativo (5 inexistentes)   :", paste(negativos, collapse = ", "), "\n\n")

  medir <- function(bols, etiqueta, prefijo) {
    res <- lapply(seq_along(bols), function(k) {
      b   <- bols[k]
      num <- numero_de_boletin(b)
      d   <- bajar_sil(num, sprintf("%s_%s.xml", prefijo, num))
      doc <- leer_xml_local(d$ruta)
      cl  <- clasificar(doc, num)
      cat(sprintf("[%s %d/%d] boletin=%-10s num=%-7s status=%-4s estado=%-20s tramites=%-4d devuelto=%s\n",
                  etiqueta, k, length(bols), b, num, as.character(d$status),
                  cl$estado, cl$n_tramites, as.character(cl$boletin_devuelto)))
      cat("            llave (A83): ", buscar_llave(doc, num), "\n", sep = "")
      c(cl, list(pedido = num, status = d$status, ms = d$ms))
    })
    res
  }

  pos <- medir(positivos, "POS", "p66_g3_pos")
  cat("\n")
  neg <- medir(negativos, "NEG", "p66_g3_neg")

  # ---- Forma del resultado (A82) --------------------------------------------
  cat("\n--- Forma del resultado observada (A82: estructura, no status) ---\n")
  roots <- unique(vapply(pos, function(x) as.character(x$root), character(1)))
  hijos <- unique(vapply(pos, function(x) as.character(x$hijos), character(1)))
  cat("nodo raiz en el control positivo :", paste(roots, collapse = " | "), "\n")
  cat("hijos de //proyecto              :", paste(hijos, collapse = " | "), "\n")
  d1 <- leer_xml_local(file.path(DIR, sprintf("p66_g3_pos_%s.xml", numero_de_boletin(positivos[1]))))
  if (!is.null(d1)) {
    tr <- xml2::xml_find_all(d1, "//tramite")
    if (length(tr) > 0) {
      cat("hijos de //tramite               :",
          paste(unique(xml2::xml_name(xml2::xml_children(tr[[1]]))), collapse = ", "), "\n")
    }
  }

  # ---- Criterio de termino ---------------------------------------------------
  pos_ok <- sum(vapply(pos, function(x) identical(x$estado, "existe_con_tramites"), logical(1)))
  neg_fp <- sum(vapply(neg, function(x) x$estado %in% c("existe_con_tramites", "existe_sin_tramites"),
                       logical(1)))
  neg_estados <- table(vapply(neg, function(x) as.character(x$estado), character(1)))

  cat("\n--- CRITERIO DE TERMINO G3 ---\n")
  cat("control positivo con tramites : ", pos_ok, " de 5\n", sep = "")
  cat("control negativo, estados     : ",
      paste(sprintf("%s=%d", names(neg_estados), as.integer(neg_estados)), collapse = ", "), "\n", sep = "")
  cat("falsos positivos del negativo : ", neg_fp, " de 5\n", sep = "")
  cat("llamadas gastadas en G3       : ", CONTADOR$n, " de ", TOPE_G3, "\n", sep = "")
  distinguible <- length(unique(c(
    vapply(pos, function(x) as.character(x$estado), character(1)),
    vapply(neg, function(x) as.character(x$estado), character(1))))) > 1
  cat("distingue 'no existe' de 'existe sin tramites': ", distinguible, "\n", sep = "")

  saveRDS(list(pos = pos, neg = neg, positivos = positivos, negativos = negativos,
               pos_ok = pos_ok, neg_fp = neg_fp, llamadas = CONTADOR$n),
          file.path(DIR, "p66_g3_resultado.rds"))

  if (pos_ok < 5L)
    stop(sprintf(paste0("G3 FALLA: el control positivo dio %d de 5. Un censo sobre una consulta ",
                        "que no aprueba su propio control no es medicion."), pos_ok), call. = FALSE)
  cat("\nG3 CUMPLE.\n")
}

# =============================================================================
# FASE G4 - censo del universo completo
# =============================================================================
fase_g4 <- function() {
  universo <- readRDS(file.path(DIR, "p66_g1_universo.rds"))$boletines
  pedidos  <- sort(unique(universo))
  # La lista PEDIDA se guarda ANTES de llamar (D38): la reconciliacion se hace
  # siempre contra ella, nunca contra lo devuelto.
  saveRDS(pedidos, file.path(DIR, "p66_g4_pedidos.rds"))
  cat("\n=== G4 - CENSO DEL SIL ===\n")
  cat("boletines pedidos:", length(pedidos), "(lista persistida antes de llamar)\n\n")

  if (length(pedidos) > TOPE_G4)
    stop(sprintf(paste0("G4: el universo tiene %d boletines y el presupuesto autoriza %d. ",
                        "El universo crecio mas de lo previsto y el costo por refresh es ",
                        "decision del titular."), length(pedidos), TOPE_G4), call. = FALSE)

  t_ini <- Sys.time()
  filas <- vector("list", length(pedidos))
  for (k in seq_along(pedidos)) {
    b   <- pedidos[k]
    num <- numero_de_boletin(b)
    d   <- bajar_sil(num, sprintf("p66_g4_%s.xml", num))
    doc <- leer_xml_local(d$ruta)
    cl  <- clasificar(doc, num)

    # XPath MEDIDOS sobre la respuesta real en G3b, no heredados del arte previo:
    # el sondeo del 2026-08-07 sugeria //tramite/ETAPA y //leynro sueltos, y esos
    # nombres devuelven 0 filas contra la fuente de hoy. Censar con ellos habria
    # dado una columna entera vacia sin que ningun status lo delatara (A82).
    esc <- function(xp) if (is.null(doc)) character(0) else
      xml2::xml_text(xml2::xml_find_all(doc, xp))
    etapa_actual <- esc("//proyecto/descripcion/etapa")
    estado_proy  <- esc("//proyecto/descripcion/estado")
    ley_numero   <- esc("//proyecto/descripcion/leynro")
    subetapa     <- esc("//proyecto/descripcion/subetapa")
    fechas       <- esc("//proyecto/tramitacion/tramite/FECHA")
    camaras      <- esc("//proyecto/tramitacion/tramite/CAMARATRAMITE")
    etapas_tr    <- esc("//proyecto/tramitacion/tramite/ETAPDESCRIPCION")
    desc_tr      <- esc("//proyecto/tramitacion/tramite/DESCRIPCIONTRAMITE")
    # D29: se registra si estos nodos traen atributo de dominio (codigo) ademas
    # de la glosa. Si no lo traen, el dato es texto libre y hay que decirlo.
    n_attrs <- if (is.null(doc)) NA_integer_ else
      length(unlist(lapply(xml2::xml_find_all(doc, "//*"),
                           function(n) as.character(xml2::xml_attrs(n))), use.names = FALSE))
    filas[[k]] <- list(
      boletin = b, num = num, status = d$status, ms = d$ms,
      bytes = if (isTRUE(d$ok)) d$bytes else NA_integer_,
      estado = cl$estado, n_tramites = cl$n_tramites,
      boletin_devuelto = cl$boletin_devuelto,
      etapa_actual = etapa_actual, estado_proy = estado_proy,
      ley_numero = ley_numero, subetapa = subetapa,
      fechas = fechas, camaras = camaras, etapas_tr = etapas_tr,
      desc_tr = desc_tr, n_attrs = n_attrs)
    if (k %% 25 == 0)
      cat(sprintf("  ... %d de %d (llamadas %d)\n", k, length(pedidos), CONTADOR$n))
  }
  t_fin <- Sys.time()

  saveRDS(list(pedidos = pedidos, filas = filas, llamadas = CONTADOR$n,
               t_ini = t_ini, t_fin = t_fin),
          file.path(DIR, "p66_g4_censo.rds"))
  cat("\ncenso persistido; llamadas gastadas:", CONTADOR$n, "de", TOPE_G4, "\n")
  cat("duracion total (seg):", round(as.numeric(difftime(t_fin, t_ini, units = "secs")), 1), "\n")
}

if (identical(fase, "g3")) fase_g3() else if (identical(fase, "g4")) fase_g4() else
  stop("fase desconocida: usa g3 o g4")
