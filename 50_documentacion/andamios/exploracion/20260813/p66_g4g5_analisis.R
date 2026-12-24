# =============================================================================
# P-66 acto A - G4 (cuadre y cobertura) y G5 (costo por refresh)
# -----------------------------------------------------------------------------
# CERO llamadas de red: opera sobre p66_g4_censo.rds y el manifiesto que dejo
# el censo. La reconciliacion se hace SIEMPRE contra la lista PEDIDA (D38),
# nunca contra lo devuelto, y el cuadre se prueba con stopifnot().
# =============================================================================

source(here::here("10_utils", "10_locale.R"))
asegurar_locale_utf8("p66_g4g5_analisis")

DIR <- here::here("20_insumos", "exploracion", "20260813")
censo <- readRDS(file.path(DIR, "p66_g4_censo.rds"))
pedidos_guardados <- readRDS(file.path(DIR, "p66_g4_pedidos.rds"))

filas   <- censo$filas
pedidos <- censo$pedidos

# ---- CUADRE OBLIGATORIO (D38) ------------------------------------------------
# Todo se mide contra la lista pedida. Si el censo no cubre exactamente lo
# pedido, la medicion no vale y hay que detenerse: por eso son stopifnot().
stopifnot(identical(pedidos, pedidos_guardados))
stopifnot(length(filas) == length(pedidos))
stopifnot(identical(vapply(filas, function(x) x$boletin, character(1)), pedidos))
n_ped <- length(pedidos)
cat("CUADRE (D38): la lista pedida y el censo coinciden en", n_ped, "boletines. PASA\n")

pct <- function(n, d) sprintf("%d/%d (%.2f %%)", n, d, 100 * n / d)
prim <- function(x) if (length(x) == 0) NA_character_ else trimws(x[1])
lleno <- function(v) !is.na(v) & nzchar(v)

estado    <- vapply(filas, function(x) x$estado, character(1))
n_tram    <- vapply(filas, function(x) as.integer(x$n_tramites), integer(1))
status    <- vapply(filas, function(x) if (is.null(x$status) || is.na(x$status)) NA_integer_ else as.integer(x$status), integer(1))
ms        <- vapply(filas, function(x) as.numeric(x$ms), numeric(1))
bytes     <- vapply(filas, function(x) if (is.null(x$bytes) || is.na(x$bytes)) NA_integer_ else as.integer(x$bytes), integer(1))
bol_dev   <- vapply(filas, function(x) as.character(x$boletin_devuelto %||% NA_character_), character(1))

resueltos <- estado %in% c("existe_con_tramites", "existe_sin_tramites")
n_res <- sum(resueltos)

# El boletin devuelto debe ser el pedido: sin esta comprobacion, un servicio que
# resuelve por aproximacion pasaria por cobertura perfecta (trampa del §6 del
# veredicto del Senado, donde 2 de 15 pasaban por falsos positivos).
coincide <- vapply(seq_along(filas), function(k) {
  identical(sub("-.*$", "", bol_dev[k]), sub("-.*$", "", pedidos[k]))
}, logical(1))
cat("boletin devuelto == boletin pedido:", pct(sum(coincide & resueltos), n_res),
    "sobre resueltos\n\n")

fil <- list()
add <- function(medida, valor, denominador, nota = "") {
  fil[[length(fil) + 1L]] <<- data.frame(medida = medida, valor = valor,
                                         denominador = denominador, nota = nota,
                                         stringsAsFactors = FALSE)
}

# ---- 1. Boletines resueltos sobre pedidos -----------------------------------
add("1. Boletines resueltos", pct(n_res, n_ped), "boletines PEDIDOS",
    "resuelto = la respuesta trae nodo //proyecto o //boletin")

# ---- 2. Tramites totales y distribucion --------------------------------------
tot_tram <- sum(n_tram)
tr_res <- n_tram[resueltos]
add("2a. Tramites totales", as.character(tot_tram), "-", "suma sobre los resueltos")
add("2b. Tramites por boletin (min / mediana / max)",
    sprintf("%d / %g / %d", min(tr_res), stats::median(tr_res), max(tr_res)),
    sprintf("%d boletines resueltos", n_res), "")

# ---- 3. Tramites con fecha parseable -----------------------------------------
# El SIL entrega DD/MM/AAAA, formato distinto del ISO de la Camara. Se parsea
# explicitamente con ese formato: NA => no parseable.
fechas_todas <- unlist(lapply(filas, function(x) x$fechas), use.names = FALSE)
fechas_todas <- fechas_todas[!is.na(fechas_todas)]
parseadas <- as.Date(trimws(fechas_todas), format = "%d/%m/%Y")
add("3. Tramites con fecha parseable", pct(sum(!is.na(parseadas)), length(fechas_todas)),
    "nodos FECHA de tramite", "formato de la fuente: DD/MM/AAAA")

# ---- 4. Etapa, estado y ley_numero, con SUS DOS denominadores ----------------
etapa_v <- vapply(filas, function(x) prim(x$etapa_actual), character(1))
estad_v <- vapply(filas, function(x) prim(x$estado_proy),  character(1))
ley_v   <- vapply(filas, function(x) prim(x$ley_numero),   character(1))
subet_v <- vapply(filas, function(x) prim(x$subetapa),     character(1))

for (nm in c("etapa", "estado", "ley_numero", "subetapa")) {
  v <- switch(nm, etapa = etapa_v, estado = estad_v, ley_numero = ley_v, subetapa = subet_v)
  n_ok <- sum(lleno(v))
  add(sprintf("4. Boletines con `%s` no vacia - sobre RESUELTOS", nm),
      pct(sum(lleno(v) & resueltos), n_res), "boletines resueltos", "")
  add(sprintf("4. Boletines con `%s` no vacia - sobre PEDIDOS", nm),
      pct(n_ok, n_ped), "boletines pedidos", "las dos cifras son distintas y ambas importan")
}

# ---- 5. Distribucion de etapa y estado; codigo vs texto libre (D29) ---------
etapas_d <- sort(table(etapa_v[lleno(etapa_v)]), decreasing = TRUE)
estad_d  <- sort(table(estad_v[lleno(estad_v)]), decreasing = TRUE)
add("5a. Valores distintos de `etapa`", as.character(length(etapas_d)),
    sprintf("%d boletines con etapa no vacia", sum(lleno(etapa_v))), "")
add("5b. Valores distintos de `estado`", as.character(length(estad_d)),
    sprintf("%d boletines con estado no vacio", sum(lleno(estad_v))), "")
n_attrs_tot <- sum(vapply(filas, function(x)
  if (is.null(x$n_attrs) || is.na(x$n_attrs)) 0L else as.integer(x$n_attrs), integer(1)))
add("5c. Atributos XML en toda la respuesta (D29)", as.character(n_attrs_tot),
    sprintf("%d respuestas", n_res),
    if (n_attrs_tot == 0) "SIN codigo de dominio: etapa y estado son TEXTO LIBRE, solo glosa"
    else "hay atributos: revisar si portan codigo de dominio")

tabla_g4 <- do.call(rbind, fil)
cat("=== G4 - CENSO DEL SIL SOBRE EL UNIVERSO ===\n\n")
print(tabla_g4, row.names = FALSE)

cat("\n--- distribucion de `etapa` (top 15) ---\n")
print(utils::head(etapas_d, 15))
cat("\n--- distribucion de `estado` (todas) ---\n")
print(estad_d)

# ---- G5: costo por refresh ---------------------------------------------------
dur_seg <- as.numeric(difftime(censo$t_fin, censo$t_ini, units = "secs"))
no200 <- sum(is.na(status) | status != 200L)
bytes_tot <- sum(bytes, na.rm = TRUE)

fil5 <- list()
add5 <- function(medida, valor, nota = "") {
  fil5[[length(fil5) + 1L]] <<- data.frame(medida = medida, valor = valor, nota = nota,
                                           stringsAsFactors = FALSE)
}
add5("1. Duracion total del censo",
     sprintf("%.1f s (%.1f min)", dur_seg, dur_seg / 60),
     sprintf("%d llamadas, con pausa de cortesia de 0,35 s entre llamadas", censo$llamadas))
add5("2. Latencia mediana por llamada", sprintf("%.0f ms", stats::median(ms)), "")
add5("3. Latencia maxima por llamada", sprintf("%.0f ms", max(ms)), "")
add5("4. Tasa de respuestas no 200", pct(no200, n_ped), "ninguna respuesta != 200 se persistio")
add5("5. Tamano agregado descargado",
     sprintf("%.2f MB", bytes_tot / 1024^2), "solo cuerpos con status 200")
add5("Proyeccion al cron semanal",
     sprintf("+%.1f min por corrida y +%.2f MB por corte", dur_seg / 60, bytes_tot / 1024^2),
     "GATE ABIERTO: la decision de si entra al cron es del titular")

tabla_g5 <- do.call(rbind, fil5)
cat("\n=== G5 - COSTO POR REFRESH ===\n\n")
print(tabla_g5, row.names = FALSE)

saveRDS(list(tabla_g4 = tabla_g4, tabla_g5 = tabla_g5,
             etapas = etapas_d, estados = estad_d,
             n_res = n_res, n_ped = n_ped, tot_tram = tot_tram,
             dur_seg = dur_seg, llamadas = censo$llamadas,
             bytes_tot = bytes_tot, no200 = no200,
             ms_mediana = stats::median(ms), ms_max = max(ms),
             fechas_ok = sum(!is.na(parseadas)), fechas_tot = length(fechas_todas),
             etapa_v = etapa_v, estado_v = estad_v, ley_v = ley_v,
             coincide = sum(coincide & resueltos)),
        file.path(DIR, "p66_g4g5_resultado.rds"))
cat("\nResultados persistidos en 20_insumos/exploracion/20260813/p66_g4g5_resultado.rds\n")
