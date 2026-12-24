# =============================================================================
# P-66 acto A - G7: verificacion propia de las objeciones del panelista P2
# -----------------------------------------------------------------------------
# El encargo obliga a recontar toda cifra que se reporte, tambien las que trae
# un panelista. Cero red: se opera sobre los 427 XML ya persistidos.
# Tres objeciones a verificar:
#   (1) "parseable" no es "valida": habria una fecha imposible.
#   (2) la mediana de tramites es igual al minimo -> estadistico poco informativo.
#   (3) `leynro` esta PRESENTE en 427/427 y vacio en 399: contar por presencia
#       de nodo en vez de por contenido da 427 en vez de 28.
# =============================================================================

source(here::here("10_utils", "10_locale.R"))
asegurar_locale_utf8("p66_g7_correcciones")

DIR <- here::here("20_insumos", "exploracion", "20260813")
pedidos <- readRDS(file.path(DIR, "p66_g4_pedidos.rds"))
ruta <- file.path(DIR, paste0("p66_g4_", sub("-.*$", "", pedidos), ".xml"))
stopifnot(all(file.exists(ruta)))

docs <- lapply(ruta, function(p) xml2::read_xml(p, encoding = "UTF-8"))

# ---- (1) fechas: parseables vs plausibles -----------------------------------
fechas <- do.call(rbind, lapply(seq_along(docs), function(k) {
  v <- xml2::xml_text(xml2::xml_find_all(docs[[k]], "//proyecto/tramitacion/tramite/FECHA"))
  if (!length(v)) return(NULL)
  data.frame(boletin = pedidos[k], fecha = trimws(v), stringsAsFactors = FALSE)
}))
fechas$d <- as.Date(fechas$fecha, format = "%d/%m/%Y")
n_f <- nrow(fechas)
cat("=== (1) FECHAS ===\n")
cat("nodos FECHA totales      :", n_f, "\n")
cat("parseables con %d/%m/%Y  :", sum(!is.na(fechas$d)), "de", n_f, "\n")
anio <- as.integer(format(fechas$d, "%Y"))
# Rango plausible: ningun tramite puede ser anterior a la primera legislatura
# cubierta por el universo ni posterior al corte vigente.
CORTE <- as.Date("2026-08-12")
fuera <- fechas[!is.na(fechas$d) & (anio < 2000 | fechas$d > CORTE), ]
cat("rango observado          :", format(min(fechas$d, na.rm = TRUE)), "a",
    format(max(fechas$d, na.rm = TRUE)), "\n")
cat("FUERA de rango plausible :", nrow(fuera), "de", n_f, "\n")
if (nrow(fuera) > 0) print(fuera, row.names = FALSE)
sin_la_mala <- fechas$d[!is.na(fechas$d) & anio >= 2000 & fechas$d <= CORTE]
cat("rango excluyendo las fuera de rango:", format(min(sin_la_mala)), "a",
    format(max(sin_la_mala)), "\n")

# ---- (2) distribucion de tramites, con cuantiles altos ----------------------
n_tram <- vapply(docs, function(d)
  length(xml2::xml_find_all(d, "//proyecto/tramitacion/tramite")), integer(1))
cat("\n=== (2) TRAMITES POR BOLETIN ===\n")
cat("total:", sum(n_tram), "| min:", min(n_tram), "| mediana:", stats::median(n_tram),
    "| media:", round(mean(n_tram), 2), "| max:", max(n_tram), "\n")
cat("boletines con exactamente 2 tramites:", sum(n_tram == 2), "de", length(n_tram),
    sprintf(" (%.1f %%)", 100 * sum(n_tram == 2) / length(n_tram)), "\n")
q <- stats::quantile(n_tram, c(.5, .75, .9, .99))
cat("cuantiles p50 / p75 / p90 / p99:", paste(q, collapse = " / "), "\n")
cat("boletin con el maximo:", pedidos[which.max(n_tram)], "\n")

# ---- (3) leynro: presencia de nodo vs contenido ------------------------------
pres <- vapply(docs, function(d)
  length(xml2::xml_find_all(d, "//proyecto/descripcion/leynro")) > 0, logical(1))
cont <- vapply(docs, function(d) {
  n <- xml2::xml_find_first(d, "//proyecto/descripcion/leynro")
  if (inherits(n, "xml_missing")) "" else trimws(xml2::xml_text(n))
}, character(1))
cat("\n=== (3) leynro: PRESENCIA vs CONTENIDO ===\n")
cat("nodo PRESENTE  :", sum(pres), "de", length(pres), "\n")
cat("con CONTENIDO  :", sum(nzchar(cont)), "de", length(cont), "\n")
cat("presente y VACIO:", sum(pres & !nzchar(cont)), "\n")
cat("Contar por presencia daria", sum(pres), "en vez de", sum(nzchar(cont)),
    sprintf(" (error de %.1fx)\n", sum(pres) / sum(nzchar(cont))))

# Misma trampa en etapa y estado, para dejarlo medido y no supuesto.
for (campo in c("etapa", "estado")) {
  p <- vapply(docs, function(d)
    length(xml2::xml_find_all(d, paste0("//proyecto/descripcion/", campo))) > 0, logical(1))
  cc <- vapply(docs, function(d) {
    n <- xml2::xml_find_first(d, paste0("//proyecto/descripcion/", campo))
    if (inherits(n, "xml_missing")) "" else trimws(xml2::xml_text(n))
  }, character(1))
  cat(sprintf("%-7s presente %d, con contenido %d\n", campo, sum(p), sum(nzchar(cc))))
}

# ---- (4) espacio final en `estado` (fragilidad del conteo) ------------------
est_crudo <- vapply(docs, function(d) {
  n <- xml2::xml_find_first(d, "//proyecto/descripcion/estado")
  if (inherits(n, "xml_missing")) NA_character_ else xml2::xml_text(n)
}, character(1))
cat("\n=== (4) `estado`: espacio final ===\n")
cat("valores con espacio final:", sum(endsWith(est_crudo, " "), na.rm = TRUE),
    "de", length(est_crudo), "\n")
cat("distintos SIN trim:", length(unique(est_crudo)),
    "| CON trim:", length(unique(trimws(est_crudo))), "\n")

saveRDS(list(fuera_rango = fuera, n_tram = n_tram, q = q,
             leynro_presente = sum(pres), leynro_contenido = sum(nzchar(cont))),
        file.path(DIR, "p66_g7_correcciones.rds"))
