# =============================================================================
# 50_prueba_aceptacion_p94.R - Prueba de aceptacion de los grupos por comision
# -----------------------------------------------------------------------------
# La escribe la sesion redactora y NO se edita durante el encargo. Comprueba la
# especificacion (50_especificacion_p94.md) desde fuera. No escribe en el
# repositorio ni usa la red.
#
# Uso, desde la raiz del proyecto:
#   Rscript --no-init-file <este archivo> [--modulo=<ruta.R>] [--solo=G1,G2]
#   G1 a G4: datos inventados. G5 y G6 necesitan una corrida del pipeline:
#     --clon=<repo donde corrio run_all() con el codigo nuevo>
#     --antes=<40_salidas/json de una corrida con el codigo anterior>
# Salida: una linea por caso y al final `casos: <n> | fallas: <k>`.
# =============================================================================
arg <- commandArgs(trailingOnly = TRUE)
opc <- function(n, def) { v <- sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), arg, value = TRUE)); if (length(v)) v[1] else def }
MODULO <- opc("modulo", "10_utils/10_grupos_boletin.R"); SOLO <- opc("solo", ""); CLON <- opc("clon", ""); ANTES <- opc("antes", "")
este <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))[1]
stopifnot(file.exists("10_utils/10_locale.R"), file.exists(MODULO))
source("10_utils/10_locale.R"); asegurar_locale_utf8()
suppressPackageStartupMessages(library(dplyr))
n_casos <- 0L; n_fallas <- 0L
caso <- function(id, desc, ok, detalle = "") {
  n_casos <<- n_casos + 1L; ok <- isTRUE(ok); detalle <- paste(detalle, collapse = " "); if (!ok) n_fallas <<- n_fallas + 1L
  cat(sprintf("%-5s %-6s %s%s\n", if (ok) "ok" else "FALLA", id, desc, if (!ok && nzchar(detalle)) paste0(" -> ", substr(detalle, 1, 200)) else ""))
}
grupo <- function(g) !nzchar(SOLO) || g %in% strsplit(SOLO, ",", fixed = TRUE)[[1]]
probar <- function(e) tryCatch(e, error = function(e) structure(list(paste("error:", conditionMessage(e))), class = "fallo"))
fin <- function() { cat(sprintf("casos: %d | fallas: %d\n", n_casos, n_fallas)); quit(save = "no", status = if (n_fallas > 0L) 1L else 0L) }

# ---- G0: forma del modulo ---------------------------------------------------
src <- readLines(MODULO, warn = FALSE, encoding = "UTF-8"); cod <- src[!grepl("^\\s*#", src)]
caso("G0.1", "no carga paquetes, no lee ni escribe archivos", !any(grepl("(library|require|readRDS|saveRDS|read_|write|file\\(|url\\()\\s*\\(?", cod)))
antes <- ls(globalenv(), all.names = TRUE); sal <- capture.output(source(MODULO))
req <- c("TENDENCIAS_ORDEN", "codigo_de_boletin", "primera_comision", "rotulo_comision", "grupos_por_comision")
faltan <- req[!vapply(req, exists, NA)]
caso("G0.2", "carga en silencio y define los cinco nombres", !length(sal) && !length(faltan), paste(faltan, collapse = ", ")); if (length(faltan)) fin()

# ---- G1: la comision de un proyecto -----------------------------------------
tra <- function(d, camara = "C.Diputados", fecha = "2026-05-04") data.frame(fecha = fecha, camara = camara, etapa = "x", descripcion = d, sesion = "/", stringsAsFactors = FALSE)
if (grupo("G1")) {
  T1 <- list(
    c("Cuenta de proyecto . Pasa a Comisi\u00f3n de Trabajo y Seguridad Social, y a la Comisi\u00f3n de Hacienda en lo que corresponda", "de", "Trabajo y Seguridad Social", "trabajo"),
    c("Pasa a Comisi\u00f3n de la Familia", "de la", "Familia", "familia"),
    c("Pasa a Comisi\u00f3n del Adulto Mayor y Discapacidad", "del", "Adulto Mayor y Discapacidad", "adulto"),
    c("Pasa a Comisi\u00f3n Unida de Constituci\u00f3n, Legislaci\u00f3n, Justicia y Reglamento, y de Seguridad Ciudadana", "de", "Constituci\u00f3n, Legislaci\u00f3n, Justicia y Reglamento, y de Seguridad Ciudadana", "constituci\u00f3n"),
    c("Pasa a Comisi\u00f3n Medio Ambiente y Recursos Naturales", "de", "Medio Ambiente y Recursos Naturales", "medio"),
    c("Pasa a Comisi\u00f3n de  Vivienda, Desarrollo Urbano y Bienes Nacionales; y a la de Emergencia, Desastres y Bomberos", "de", "Vivienda, Desarrollo Urbano y Bienes Nacionales", "vivienda"),
    c("Pasa a Comisi\u00f3n de Defensa Nacional, a la de Seguridad P\u00fablica  y a la de Hacienda, en su caso", "de", "Defensa Nacional", "defensa"),
    c("Pasa a Comisi\u00f3n de Educaci\u00f3n. Se remite el proyecto a la Corte Suprema.", "de", "Educaci\u00f3n", "educaci\u00f3n"),
    c("Cuenta. PASA A LA COMISION DE SALUD Y A COMISI\u00d3N DE HACIENDA", "de", "SALUD", "salud"),
    c("Pasa a Comisiones Unidas de Hacienda, y a las comisiones de Medio Ambiente y Recursos Naturales, y de Trabajo", "de", "Hacienda", "hacienda"),
    c("Pasa a Comisi\u00f3n Comisi\u00f3n Especial del Adulto Mayor y a la de Hacienda, en su caso", "de", "Especial del Adulto Mayor", "especial"),
    c("Pasa a Comisi\u00f3n de Econom\u00eda, Fomento; Micro, Peque\u00f1a y Mediana Empresa, Protecci\u00f3n de los Consumidores y Turismo", "de", "Econom\u00eda, Fomento; Micro, Peque\u00f1a y Mediana Empresa, Protecci\u00f3n de los Consumidores y Turismo", "econom\u00eda"))
  for (i in seq_along(T1)) { r <- probar(primera_comision(tra(c("Ingreso de proyecto .", T1[[i]][1]))))
    v <- if (is.data.frame(r) && nrow(r) == 1L) c(tolower(r$articulo), r$nombre, r$clave) else "sin fila"
    caso(sprintf("G1.%02d", i), substr(T1[[i]][1], 1, 60), identical(as.character(v), T1[[i]][2:4]), paste(v, collapse = " | ")) }
  r <- probar(primera_comision(rbind(tra("Oficio. Pasa a Comisi\u00f3n de Salud", "Senado", "2025-01-02"), tra("Pasa a Comisi\u00f3n de Hacienda", fecha = "2024-01-01"))))
  caso("G1.13", "manda el orden de la tabla, y vienen su camara y su fecha", is.data.frame(r) && r$clave == "salud" && r$camara == "Senado" && r$fecha == "2025-01-02")
  caso("G1.14", "sin envio a comision, sin tramites o con otro «Pasa a»: NULL", is.null(probar(primera_comision(tra("Ingreso de proyecto .")))) && is.null(probar(primera_comision(tra("x")[0, ]))) && is.null(probar(primera_comision(tra("Pasa a Sala")))))
  r <- probar(primera_comision(tra(c("Pasa a Sala", "Pasa a Comisi\u00f3n de Salud")))); caso("G1.15", "un «Pasa a Sala» anterior no cuenta", is.data.frame(r) && r$clave == "salud")
  caso("G1.16", "la terminacion es texto y conserva el cero", identical(probar(codigo_de_boletin(c("18230-13", "9000-07"))), c("13", "07")))
}

# ---- G2: el rotulo ----------------------------------------------------------
fi <- function(nombre, n = 1L, camara = "C.Diputados", articulo = "de", fecha = "2026-01-01") data.frame(camara = camara, fecha = fecha, articulo = articulo, nombre = rep(nombre, n), clave = tolower(sub("[ ,;].*$", "", nombre)), stringsAsFactors = FALSE)
if (grupo("G2")) {
  es <- function(r, nombre, camara, n, de) is.list(r) && identical(r$nombre, nombre) && identical(r$camara, camara) && r$n == n && r$de == de
  R <- function(...) probar(rotulo_comision(rbind(...))); ver <- function(r) paste(unlist(r), collapse = " | ")
  r <- R(fi("Salud", 3L), fi("Hacienda", 1L)); caso("G2.1", "la mayoria nombra al grupo", es(r, "Comisi\u00f3n de Salud", "C\u00e1mara", 3, 4), ver(r))
  r <- R(fi("Salud", 2L), fi("Hacienda", 2L)); caso("G2.2", "la mitad exacta no alcanza", is.null(r), ver(r))
  r <- R(fi("Salud", 2L), fi("Hacienda", 1L), fi("Pesca", 2L)); caso("G2.3", "la mas frecuente sin mayoria no alcanza", is.null(r), ver(r))
  r <- R(fi("Vivienda y Desarrollo Urbano", 5L, fecha = "2022-01-01"), fi("Vivienda, Desarrollo Urbano y Bienes Nacionales", 4L, fecha = "2026-06-01"), fi("Hacienda", 6L)); caso("G2.4", "las variantes de un nombre suman, y gana la mas frecuente aunque sea la mas antigua", es(r, "Comisi\u00f3n de Vivienda y Desarrollo Urbano", "C\u00e1mara", 9, 15), ver(r))
  r <- R(fi("Gobierno Interior Nacionalidad Ciudadan\u00eda y Regionalizaci\u00f3n", 8L), fi("Gobierno Interior, Nacionalidad,Ciudadan\u00eda y Regionalizaci\u00f3n", 1L), fi("Gobierno Interior, Nacionalidad, Ciudadan\u00eda y Regionalizaci\u00f3n", 3L))
  caso("G2.5", "se publica la escritura con sus comas", es(r, "Comisi\u00f3n de Gobierno Interior, Nacionalidad, Ciudadan\u00eda y Regionalizaci\u00f3n", "C\u00e1mara", 12, 12), ver(r))
  r <- R(fi("Relaciones Exteriores", 3L, "Senado"), fi("Relaciones Exteriores e Integraci\u00f3n", 5L)); caso("G2.6", "la comision del Senado no se suma a la de la Camara", es(r, "Comisi\u00f3n de Relaciones Exteriores e Integraci\u00f3n", "C\u00e1mara", 5, 8), ver(r))
  r <- R(fi("Cultura, Patrimonio", 2L, "Senado")); caso("G2.7", "solo del Senado: lo dice", es(r, "Comisi\u00f3n de Cultura, Patrimonio", "Senado", 2, 2), ver(r))
  r <- R(fi("Familia", 2L, articulo = "de la")); caso("G2.8", "conserva el articulo", es(r, "Comisi\u00f3n de la Familia", "C\u00e1mara", 2, 2), ver(r))
  r <- R(fi("Futuro, Ciencias", 2L, fecha = "2024-01-01"), fi("Futuro e Innovaci\u00f3n", 2L, fecha = "2026-01-01")); caso("G2.9", "si dos formas empatan, la usada mas recientemente", es(r, "Comisi\u00f3n de Futuro e Innovaci\u00f3n", "C\u00e1mara", 4, 4), ver(r))
  r <- R(fi("Cultura, Patrimonio", 3L, "Senado"), fi("Cultura, Artes", 3L)); caso("G2.10", "entre las dos camaras, la mitad exacta tampoco alcanza", is.null(r), ver(r))
  caso("G2.11", "sin filas: NULL", is.null(probar(rotulo_comision(fi("x")[0, ]))) && is.null(probar(rotulo_comision(NULL))))
}

# ---- Corpus inventado -------------------------------------------------------
vt <- function(id, fecha, tipo = "General", quorum = "Qu\u00f3rum Simple") data.frame(votacion_id = id, fecha = paste0(fecha, "T10:00:00"), tipo_votacion_glosa = tipo, quorum_glosa = quorum, resultado_glosa = "otra glosa", stringsAsFactors = FALSE)
NV <- vt("x", "2026-01-01")[0, ]
PD <- tibble(boletin = c("20001-07", "20005-07", "20002-13", "20003-13", "20004-21"), nombre = paste("Proyecto", 1:5), tipo_iniciativa = c("Moci\u00f3n", "Mensaje", "Moci\u00f3n", "Moci\u00f3n", "Moci\u00f3n"),
             votaciones = list(rbind(vt("12", "2026-05-02"), vt("11", "2026-05-02", quorum = "Qu\u00f3rum Calificado"), vt("13", "2026-05-01"), vt("14", "2026-05-03", "Particular"), vt("15", "2026-05-03", "\u00danica"), vt("16", "2026-03-10"), vt("19", "2026-06-01")), rbind(vt("20", "2026-03-11")), NV, NV, NV))
TR <- tibble(boletin = PD$boletin, tramites = list(tra("Pasa a Comisi\u00f3n de Constituci\u00f3n, Legislaci\u00f3n"), tra("Pasa a Comisi\u00f3n de Constituci\u00f3n, Legislaci\u00f3n"), tra("Pasa a Comisi\u00f3n de Salud"), tra("x")[0, ], tra("x")[0, ]))
DI <- tibble(diputado_id = as.character(1:7), tendencia = c("izquierda", "izquierda", "centro", "derecha", "derecha", NA, "centroderecha"))
VO <- bind_rows(lapply(c("11", "12", "13", "14", "15", "16", "20"), function(i) tibble(votacion_id = i, boletin = if (i == "20") "20005-07" else "20001-07", resultado = if (i == "11") "Rechazado" else "Aprobado",
        diputado_id = c(as.character(1:7), "99"), sentido = switch(i, "11" = c("a_favor", "en_contra", "abstencion", "no_vota", "dispensado", "a_favor", "a_favor", "en_contra"), "20" = rep("en_contra", 8), rep("a_favor", 8)))))
CEL <- function(g) { x <- vapply(g$tendencias, function(t) paste(t$a_favor, t$emitidos, sep = "/"), ""); paste(x, collapse = " ") }

# ---- G3: los votos ----------------------------------------------------------
if (grupo("G3") || grupo("G4")) { G <- probar(grupos_por_comision(PD, TR, VO, DI, "2026-03-11")); de <- function(k) { x <- if (inherits(G, "fallo")) list() else Filter(function(z) identical(z$codigo, k), G); if (length(x)) x[[1]] else list(tendencias = list(), proyectos = list()) } }
if (grupo("G3")) {
  a <- de("07"); caso("G3.1", "solo entran votaciones en general, del periodo y con voto nominal", identical(as.integer(c(a$n_proyectos, a$n_votados, a$n_votaciones)), c(2L, 2L, 4L)), paste(a$n_proyectos, a$n_votados, a$n_votaciones))
  caso("G3.2", "a favor y emitidos por tendencia, sin ausencias", identical(CEL(a), "5/8 0/0 2/4 3/4 4/6"), CEL(a))
  caso("G3.3", "los emitidos sin tendencia se cuentan aparte (independiente y fuera del padron)", identical(as.integer(a$votos_sin_tendencia), 8L), as.character(a$votos_sin_tendencia))
  p <- a$proyectos; ids <- lapply(p, function(x) vapply(x$votaciones, `[[`, "", "votacion_id"))
  caso("G3.4", "votaciones por fecha y despues por id; proyectos de mayor a menor", length(p) == 2L && identical(p[[1]]$boletin, "20005-07") && identical(ids[[2]], c("13", "11", "12")), paste(unlist(ids), collapse = ","))
  w <- if (length(p) == 2L && length(p[[2]]$votaciones) == 3L) p[[2]]$votaciones[[2]] else list(tendencias = list())
  caso("G3.5", "el detalle de una votacion", identical(w$fecha, "2026-05-02") && identical(w$quorum, "Qu\u00f3rum Calificado") && identical(w$resultado, "Rechazado") && identical(CEL(w), "1/2 0/0 0/1 1/1 0/0"), CEL(w))
  b <- de("21"); caso("G3.6", "un grupo sin votaciones: ceros y cinco tendencias", identical(as.integer(c(b$n_proyectos, b$n_votados, b$n_votaciones, b$votos_sin_tendencia)), c(1L, 0L, 0L, 0L)) && identical(CEL(b), "0/0 0/0 0/0 0/0 0/0"), CEL(b))
  d2 <- PD; d2$votaciones[[2]] <- rbind(d2$votaciones[[2]], d2$votaciones[[2]]); x <- probar(grupos_por_comision(d2, TR, VO, DI, "2026-03-11")); x <- if (inherits(x, "fallo")) list() else Filter(function(z) z$codigo %in% "07", x); x <- if (length(x)) x[[1]] else list(n_votaciones = -1)
  caso("G3.7", "una votacion repetida cuenta una vez", identical(as.integer(x$n_votaciones), 4L), as.character(x$n_votaciones))
  x <- probar(grupos_por_comision(PD, TR, VO[0, ], DI, "2026-03-11")); caso("G3.8", "sin ningun voto no aborta y conserva los proyectos", !inherits(x, "fallo") && length(x) == 3L && sum(vapply(x, function(z) as.integer(z$n_proyectos), 1L)) == 5L, paste(unlist(x)[1]))
  PP <- function(n) { d <- PD; d$votaciones <- list(do.call(rbind, lapply(seq_len(n), function(i) vt(as.character(1000L + i), "2026-05-02", "Particular"))), NV, NV, NV, NV); d }
  x <- tryCatch({ grupos_por_comision(PP(200L), TR, VO, DI, "2026-03-11"); "no se detuvo" }, error = function(e) conditionMessage(e)); y <- probar(grupos_por_comision(PP(199L), TR, VO, DI, "2026-03-11"))
  caso("G3.9", "200 votaciones del periodo y ninguna en general: se detiene y nombra la glosa; con 199, no", grepl("General", x, fixed = TRUE) && !inherits(y, "fallo"), x)
}

# ---- G4: la forma -----------------------------------------------------------
CLAVES <- c("codigo", "comision", "n_proyectos", "n_votados", "n_votaciones", "votos_sin_tendencia", "tendencias", "proyectos")
if (grupo("G4")) {
  ok <- !inherits(G, "fallo")
  caso("G4.1", "un grupo por terminacion, ordenados", ok && identical(vapply(G, `[[`, "", "codigo"), c("07", "13", "21")))
  caso("G4.2", "claves en su orden", ok && all(vapply(G, function(g) identical(names(g), CLAVES), NA)), if (ok) paste(names(G[[1]]), collapse = ",") else "")
  caso("G4.3", "un proyecto sin tramitacion no cuenta; un grupo sin ninguna queda sin rotulo", ok && identical(as.integer(c(de("13")$comision$n, de("13")$comision$de)), c(1L, 1L)) && is.null(de("21")$comision))
  js <- if (ok) as.character(jsonlite::toJSON(G, auto_unbox = TRUE, null = "null", na = "null")) else "{}"; k <- jsonlite::fromJSON(js, simplifyVector = FALSE)
  caso("G4.4", "en JSON, el grupo sin rotulo trae comision null y la lista vacia es []", grepl("\"codigo\":\"21\",\"comision\":null", js, fixed = TRUE) && grepl("\"votaciones\":[]", js, fixed = TRUE))
  caso("G4.5", "conteos enteros", ok && !grepl("[0-9]\\.[0-9]", gsub("\"[^\"]*\"", "", js)))
  caso("G4.6", "cinco tendencias siempre, en su orden", ok && all(vapply(G, function(g) identical(vapply(g$tendencias, `[[`, "", "tendencia"), c("izquierda", "centroizquierda", "centro", "centroderecha", "derecha")), NA)))
}

# ---- G5: el corte vigente, contra las cifras que midio la sesion redactora ---
leer <- function(...) jsonlite::fromJSON(file.path(...), simplifyVector = FALSE)
md <- function(f) unname(tools::md5sum(f))
if (nzchar(CLON) && grupo("G5")) {
  J <- file.path(CLON, "40_salidas", "json"); D <- file.path(CLON, "docs", "data"); esp <- leer(dirname(este), "50_esperado_p94.txt"); idx <- probar(leer(J, "indice_grupos.json"))
  if (inherits(idx, "fallo")) { caso("G5.1", "el paso 39 escribe el indice de grupos", FALSE, idx[[1]]) } else {
    caso("G5.1", "claves del indice en su orden", identical(names(idx), c("corte", "periodo", "desde", "tramitacion_al", "grupos")) && identical(unname(unlist(idx[1:4])), unname(unlist(esp[1:4]))), paste(unlist(idx[1:4]), collapse = " "))
    f <- function(g) paste(g$codigo, if (is.null(g$comision)) "sin rotulo" else paste(unlist(g$comision[c("nombre", "camara", "n", "de")]), collapse = "|"), g$n_proyectos, g$n_votados, g$n_votaciones, g$votos_sin_tendencia, CEL(g))
    x <- vapply(idx$grupos, f, ""); y <- vapply(esp$grupos, f, ""); caso("G5.2", sprintf("los %d grupos, con su rotulo y sus conteos", length(y)), identical(x, y), paste(setdiff(x, y), collapse = " ; "))
    gs <- list.files(file.path(J, "grupos"), full.names = TRUE); caso("G5.3", "un archivo por grupo, con el mismo grupo mas sus proyectos", identical(sub("[.]json$", "", basename(gs)), vapply(idx$grupos, `[[`, "", "codigo")) &&
        all(mapply(function(p, g) { z <- leer(p); identical(names(z), CLAVES) && identical(z[names(z) != "proyectos"], g) && length(z$proyectos) == g$n_proyectos }, gs, idx$grupos)))
    det <- vapply(gs, function(p) { z <- leer(p); paste(vapply(z$proyectos, function(q) paste(q$boletin, paste(vapply(q$votaciones, function(v) paste(v$votacion_id, v$fecha, v$quorum, v$resultado, CEL(v)), ""), collapse = ";")), ""), collapse = "\n") }, "")
    tf <- tempfile(); con <- file(tf, "wb"); writeBin(charToRaw(enc2utf8(paste(det, collapse = "\n"))), con); close(con); caso("G5.4", "el detalle de cada votacion", identical(md(tf), esp$md5_detalle), md(tf))
    caso("G5.5", "docs/data es copia fiel", identical(md(file.path(J, "indice_grupos.json")), md(file.path(D, "indice_grupos.json"))) && identical(md(gs), md(file.path(D, "grupos", basename(gs)))) && length(list.files(file.path(D, "grupos"))) == length(gs))
    # Recuento por otro camino: los perfiles publicados, que no pasan por el modulo.
    pd <- readRDS(file.path(CLON, "40_salidas", "intermedios", "proyectos_detalle.rds")); gen <- unique(unlist(lapply(pd$votaciones, function(x) x$votacion_id[x$tipo_votacion_glosa %in% "General" & x$fecha >= idx$desde])))
    V <- do.call(rbind, lapply(list.files(file.path(J, "perfiles"), full.names = TRUE), function(p) { p <- leer(p); v <- p$votaciones$votos; if (!length(v)) return(NULL); data.frame(t = if (is.null(p$perfil$tendencia)) NA else p$perfil$tendencia, id = vapply(v, `[[`, "", "votacion_id"), b = vapply(v, function(x) if (is.null(x$boletin)) "" else x$boletin, ""), s = vapply(v, `[[`, "", "sentido")) }))
    V <- V[V$id %in% gen & V$s %in% c("a_favor", "en_contra", "abstencion"), ]; V$g <- sub("^.*-", "", V$b); mal <- 0L; n <- 0L
    for (g in idx$grupos) { for (t in g$tendencias) { z <- V[V$g == g$codigo & V$t %in% t$tendencia, ]; n <- n + 1L; if (nrow(z) != t$emitidos || sum(z$s == "a_favor") != t$a_favor) mal <- mal + 1L }; if (sum(V$g == g$codigo & is.na(V$t)) != g$votos_sin_tendencia) mal <- mal + 1L }
    caso("G5.6", sprintf("recuento desde los perfiles publicados: %d celdas, %d votos", n, nrow(V)), mal == 0L && nrow(V) > 10000L, paste(mal, "distintas"))
  }
}

# ---- G6: nada mas cambia ----------------------------------------------------
if (nzchar(CLON) && nzchar(ANTES) && grupo("G6")) {
  J <- file.path(CLON, "40_salidas", "json"); a <- list.files(ANTES, recursive = TRUE); b <- list.files(J, recursive = TRUE); nuevos <- setdiff(b, a)
  caso("G6.1", "solo se agregan el indice y los grupos; nada desaparece", !length(setdiff(a, b)) && all(grepl("^(indice_grupos[.]json|grupos/[0-9]{2}[.]json)$", nuevos)) && length(nuevos) > 1L, paste(head(c(setdiff(a, b), nuevos), 4), collapse = " "))
  sin <- function(f) { x <- readLines(f, warn = FALSE, encoding = "UTF-8"); x[!grepl("^\\s*\"generado\": ", x)] }
  mal <- a[!vapply(a, function(f) file.exists(file.path(J, f)) && identical(sin(file.path(ANTES, f)), sin(file.path(J, f))), NA)]
  caso("G6.2", sprintf("los %d JSON anteriores quedan iguales, salvo su marca de hora", length(a)), length(a) > 900L && !length(mal), paste(length(mal), "distintos:", paste(head(mal, 3), collapse = " ")))
}
fin()
