# P-66 acto b - F1: de donde sale la diferencia 4799 (acto A, 14:41) vs 4800
# (captura de F1, 17:52). El encargo obliga a declarar toda diferencia contra la
# ficha; una diferencia es un resultado a explicar, no un error a ocultar.
# Cero red: compara dos conjuntos de XML ya en disco.
source(here::here("10_utils", "10_locale.R"))
asegurar_locale_utf8("p66b_f1_diferencia")

DIR_EXP <- here::here("20_insumos", "exploracion", "20260813")
pedidos <- readRDS(file.path(DIR_EXP, "p66_g4_pedidos.rds"))
captura <- readRDS(here::here("20_insumos", "senado",
                              "20260812_tramitacion_sil_2026_tope-inf.rds"))

n_tram <- function(txt) length(xml2::xml_find_all(
  xml2::read_xml(txt), "//proyecto/tramitacion/tramite"))

viejo <- vapply(pedidos, function(b) {
  r <- file.path(DIR_EXP, paste0("p66_g4_", sub("-.*$", "", b), ".xml"))
  n_tram(paste(readLines(r, warn = FALSE), collapse = "\n"))
}, integer(1))
nuevo <- vapply(seq_len(nrow(captura)), function(i) n_tram(captura$xml[i]), integer(1))
names(nuevo) <- captura$boletin
stopifnot(identical(names(viejo), names(nuevo)))

cat("=== TRAMITES POR CAPTURA ===\n")
cat("acto A  (2026-08-13 ~14:41):", sum(viejo), "\n")
cat("acto b  (2026-08-13  17:52):", sum(nuevo), "\n")
cat("diferencia                 :", sum(nuevo) - sum(viejo), "\n\n")

d <- nuevo - viejo
cambiados <- names(d)[d != 0]
cat("boletines con distinto conteo:", length(cambiados), "\n")
for (b in cambiados)
  cat(sprintf("  %-12s  antes=%d  ahora=%d  (%+d)\n", b, viejo[[b]], nuevo[[b]], d[[b]]))

# El tramite nuevo, con su fecha: decide si el acotamiento debia atraparlo.
if (length(cambiados) > 0) {
  cat("\n=== tramites del boletin que cambio, en la captura NUEVA ===\n")
  i <- match(cambiados[1], captura$boletin)
  doc <- xml2::read_xml(captura$xml[i])
  ns <- xml2::xml_find_all(doc, "//proyecto/tramitacion/tramite")
  for (n in ns)
    cat(sprintf("  fecha=%-12s camara=%-14s etapa=%s\n",
                xml2::xml_text(xml2::xml_find_first(n, "./FECHA")),
                xml2::xml_text(xml2::xml_find_first(n, "./CAMARATRAMITE")),
                substr(xml2::xml_text(xml2::xml_find_first(n, "./ETAPDESCRIPCION")), 1, 46)))
}

cat("\n=== estado del intermedio derivado ===\n")
tr <- readRDS(here::here("40_salidas", "intermedios", "tramitacion.rds"))
cat("columnas:", paste(names(tr), collapse = ", "), "\n")
cat("filas:", nrow(tr), "| tramites acotados:", sum(tr$n_tramites),
    "| descartados:", sum(tr$n_tramites_descartados), "\n")
s <- attr(tr, "sello")
cat("sello corte:", s$corte_fecha, "| hash_origen:", names(s$hash_origen), "\n")
cat("camara_origen no vacio:", sum(!is.na(tr$camara_origen)), "de", nrow(tr), "\n")
cat("fecha_ingreso no vacio:", sum(!is.na(tr$fecha_ingreso)), "de", nrow(tr), "\n")
print(table(tr$camara_origen, useNA = "ifany"))
