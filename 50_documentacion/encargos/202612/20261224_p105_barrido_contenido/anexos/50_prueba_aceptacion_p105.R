# =============================================================================
# 50_prueba_aceptacion_p105.R - Prueba de aceptacion del barrido de contenido
# -----------------------------------------------------------------------------
# La escribe la sesion redactora y NO se edita durante el encargo. Comprueba la
# especificacion (50_especificacion_p105.md) desde fuera: llama a las funciones,
# arma archivos en tempdir() y corre el paso de commit del workflow en un
# repositorio de prueba. Nunca escribe en el repositorio real ni usa la red.
#
# Uso, desde la raiz del proyecto:
#   Rscript --no-init-file <este archivo>                     (todo)
#   Rscript --no-init-file <este archivo> --solo=G1,G2        (grupos: G1 a G7; G0 corre siempre)
#   Rscript --no-init-file <este archivo> --modulo=<ruta.R>   (otro modulo)
# Salida: una linea por caso y al final `casos: <n> | fallas: <k>`. Estado 1 si
# hay fallas. Los senuelos se arman con piezas en ejecucion: el archivo no
# contiene ningun dato con forma de RUT, correo ni telefono.
# =============================================================================
arg <- commandArgs(trailingOnly = TRUE)
opc <- function(n, def) { v <- sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), arg, value = TRUE)); if (length(v)) v[1] else def }
MODULO <- opc("modulo", "10_utils/10_barrido_contenido.R")
SOLO <- opc("solo", "")
RAIZ <- normalizePath(".")
stopifnot(file.exists("10_utils/10_utils.R"), file.exists(MODULO))
MODULO <- normalizePath(MODULO)
Sys.setenv(GIT_CONFIG_GLOBAL = "/dev/null", GIT_CONFIG_SYSTEM = "/dev/null", GIT_TERMINAL_PROMPT = "0")
Sys.unsetenv(c("GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"))
TMP <- file.path(tempdir(), "p105"); dir.create(TMP)
n_casos <- 0L; n_fallas <- 0L
caso <- function(id, desc, ok, detalle = "") {
  n_casos <<- n_casos + 1L; ok <- isTRUE(ok); if (!ok) n_fallas <<- n_fallas + 1L
  cat(sprintf("%-5s %-7s %s%s\n", if (ok) "ok" else "FALLA", id, desc, if (!ok && nzchar(detalle)) paste0(" -> ", detalle) else ""))
}
grupo <- function(g) !nzchar(SOLO) || g %in% strsplit(SOLO, ",", fixed = TRUE)[[1]]
fin <- function() { cat(sprintf("casos: %d | fallas: %d\n", n_casos, n_fallas)); quit(save = "no", status = if (n_fallas > 0L) 1L else 0L) }
P <- function(...) paste0(...)

# ---- G0: forma del modulo ---------------------------------------------------
src <- readLines(MODULO, warn = FALSE, encoding = "UTF-8"); cod <- src[!grepl("^\\s*#", src)]
peligro <- grepl("memDecompress\\s*\\(", cod)
caso("G0.1", "el modulo no llama a memDecompress(): con un gzip truncado agota la memoria", !any(peligro))
if (any(peligro)) { cat("Se detiene aqui: seguir pondria en riesgo la maquina.\n"); fin() }
caso("G0.2", "el modulo no carga paquetes", !any(grepl("(library|require|requireNamespace|loadNamespace)\\s*\\(", cod)) &&
       !any(grepl("[A-Za-z0-9.]+::", gsub("(base|utils|tools|stats|methods)::", "", cod))))
source(file.path(RAIZ, "10_utils", "10_locale.R")); asegurar_locale_utf8()
source(file.path(RAIZ, "10_utils", "10_utils.R"))
antes <- ls(globalenv(), all.names = TRUE); wd <- getwd(); loc <- Sys.getlocale("LC_CTYPE")
sal <- capture.output(source(MODULO))
caso("G0.3", "cargar el modulo no imprime ni cambia carpeta o locale", length(sal) == 0L && identical(wd, getwd()) && identical(loc, Sys.getlocale("LC_CTYPE")))
req <- c("ESTADOS_CONTENIDO", "MOTIVOS_ILEGIBLE", "DETECTORES_CONTENIDO", "CAMPOS_IDENTIFICADORES", "alcance_contenido", "barrer_contenido", "compuerta_contenido")
faltan <- req[!vapply(req, exists, logical(1))]
caso("G0.4", "define los siete nombres de la especificacion", length(faltan) == 0L, paste(faltan, collapse = ", "))
if (length(faltan)) fin()
DET <- c("correo", "rut_con_puntos", "rut_sin_puntos", "rut_sin_guion", "rut_etiquetado", "telefono", "campo_identificador")
MOT <- c("no_existe", "no_es_archivo", "enlace", "no_abre", "formato_no_admitido", "compresion_no_admitida", "descompresion_incompleta",
         "serializacion_no_admitida", "no_deserializa", "tipo_no_admitido", "utf8_invalido", "byte_nulo", "volumen_no_cuadra", "error_inesperado")
COL <- c("archivo", "estado", "motivo", "detectores", "coincidencias", "bytes_disco", "bytes_contenido", "bytes_barridos")
caso("G0.5", "vocabularios: estados, detectores y motivos", identical(ESTADOS_CONTENIDO, c("limpio", "hallazgos", "ilegible")) &&
       setequal(names(DETECTORES_CONTENIDO), DET) && setequal(MOTIVOS_ILEGIBLE, MOT))
caso("G0.6", "el alcance es fijo y contiene lo que el bot versiona y territorio",
     setequal(alcance_contenido(), c(rutas_versionables_crudo(), "20_insumos/territorio", "40_salidas/json", "docs/data", "10_utils/10_configuracion.R")))

# ---- Senuelos (armados con piezas) ------------------------------------------
g <- "-"; a <- "@"; DU <- "\u00a0"; EN <- "\u2013"; ME <- "\u2212"
SEN <- list(
  correo = c(P("ana.perez", a, "ejemplo.cl"), P("a", a, "sub.dominio.gob.cl"), P("ana", "&#64;", "ejemplo.cl"), P("ana", "&#x40;", "ejemplo.cl"), P("ana", "%40", "ejemplo.cl"), P("ana", "\\u0040", "ejemplo.cl"), P("ana", "&amp;#64;", "ejemplo.cl"), P("ana ", a, " ejemplo.cl")),
  rut_con_puntos = c(P("12.345.678", g, "5"), P("1.234.567", g, "K"), P("12.345.678", EN, "5"), P("12.345.678 ", g, " 5"), P("9.876.543", g, "k"), P("12.345.678", DU, g, DU, "5"), P("12.345.678", "&ndash;", "5")),
  rut_sin_puntos = c(P("12345678", g, "5"), P("1234578", g, "k"), P("12345678", EN, "5"), P("12345678", ME, "5"), P("12345678 ", g, " 5"), P("1234567", g, "4")),
  rut_sin_guion = c(P("12345670", "K"), P("1234578", "k"), P("12.345.670", "K")),
  rut_etiquetado = c(P("RUT ", "12345678"), P("RUT: ", "123456785"), P("R.U.T. N\u00b0 ", "12.345.678"), P("RUN ", "12345678"), P("c\u00e9dula de identidad N\u00b0 ", "12.345.678"), P("Cedula ", "1234567"), P("RUT", DU, "12345678"), P("Rol \u00danico Nacional N\u00b0 ", "12.345.678"), P("C.I. ", "12345678"), P("RUT:\n", "12.345.678")),
  telefono = c(P("+56", "912345678"), P("+56 9 ", "1234 5678"), P("+56 32 ", "212 3456"), P("+56 (32) ", "212 3456"), P("0056 9 ", "1234 5678"), P("56", "912345678"), P("56 ", "912345678"),
               P("Fono: 32 ", "212 3456"), P("tel\u00e9fono ", "912345678"), P("celular 9 ", "1234 5678"), P("Tel. (32) ", "2123456"), P("WhatsApp ", "912345678"), P("Tel: 32 ", "212 3456"), P("Cel. 9 ", "1234-5678"), P("+56", DU, "9", DU, "1234", DU, "5678"), P("tel\u00e9fono N\u00b0 ", "912.345.678")),
  campo_identificador = c(P("<RUT>", "12345678</RUT>"), P("<RUTDV>", "5</RUTDV>"), P("<Rut tipo=\"p\">\n   ", "12345678\n</Rut>"), P("<w:rut>", "1</w:rut>"), P("<RUT><Numero>", "12345678</Numero></RUT>"),
                          P("<RUT><![CDATA[", "12345678]]></RUT>"), P("<Persona rut=\"", "12345678\"/>"), P("<Correo_Electronico>", "x</Correo_Electronico>"), P("<Tel\u00e9fono>", "1</Tel\u00e9fono>"), P("<Direccion>", "Calle 1</Direccion>"),
                          P("{\"rut\": ", "12345678}"), P("{\"e_mail\":\"", "x\"}"), P("{\"fono\" : [", "1]}"), P("{\"direcci\u00f3n\":\"", "Calle 1\"}"), P("<Direccion Valor=\"", "Calle 1\"/>"), P("{\"correo electr\u00f3nico\":\"", "x\"}")))
XMLG <- P("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<Coleccion>", strrep("<Diputado><Id>1009</Id><RUT/><RUTDV/><Nombre>Ana</Nombre></Diputado>\n", 1500L))
hondo <- function(x, n) { for (i in seq_len(n)) x <- list(x); x }
CONT <- list(
  columna = function(s) data.frame(a = c("1009", s, "18232-25"), stringsAsFactors = FALSE),
  pegado_izq = function(s) c("1234567", "9", s, "7", "8-1"),
  atributo = function(s) structure(list(b = 1L), nota = s),
  nombre = function(s) setNames(list(1L, 2L), c("a", s)),
  fila = function(s) structure(list(a = 1:2), names = "a", row.names = c("x", s), class = "data.frame"),
  hondo = function(s) hondo(s, 60L),
  nivel = function(s) factor(c("a", s)),
  nivel_sin_uso = function(s) factor("a", levels = c("a", s)),
  lista_columna = function(s) { d <- data.frame(id = 1:2); d$l <- list(data.frame(z = "a"), data.frame(z = s)); d },
  dimnames = function(s) matrix("x", 1, 1, dimnames = list("f", s)),
  dentro_de_xml = function(s) data.frame(boletin = "1", xml = P(XMLG, " ", s, " ", XMLG), stringsAsFactors = FALSE),
  clase = function(s) structure(list(1L), class = c("tbl_df", s)))
esc <- function(obj, f, ...) { saveRDS(obj, f, ...); f }
crudo <- function(b, f) { writeBin(b, f); f }
tex <- function(x, f) crudo(charToRaw(enc2utf8(x)), f)
nuevo <- local({ i <- 0L; function(ext) { i <<- i + 1L; file.path(TMP, sprintf("a%05d.%s", i, ext)) } })
tiene <- function(fila, d) identical(fila$estado, "hallazgos") && d %in% strsplit(fila$detectores, ",", fixed = TRUE)[[1]]

# ---- G1: deteccion ----------------------------------------------------------
if (grupo("G1")) {
  for (d in names(SEN)) {
    mal <- character(0); con <- 0L
    for (k in seq_along(SEN[[d]])) {
      s <- enc2utf8(SEN[[d]][k]); fs <- character(0); et <- character(0)
      for (nm in names(CONT)) { fs <- c(fs, esc(CONT[[nm]](s), nuevo("rds"))); et <- c(et, nm) }
      for (x in c("json", "csv", "txt", "R")) {
        cuerpo <- switch(x, json = P("{\n  \"id\": \"1009\",\n  \"nota\": 1 ", s, "\n}"), csv = P("# nota\nid,nombre\n1,", s, "\n"), txt = P("linea\n", s), R = P("# ", s, "\nx <- 1\n"))
        fs <- c(fs, tex(cuerpo, nuevo(x))); et <- c(et, x) }
      b <- barrer_contenido(fs); con <- con + length(fs)
      for (i in seq_along(fs)) if (!tiene(b[i, ], d)) mal <- c(mal, sprintf("forma %d en %s", k, et[i]))
      unlink(fs)
    }
    caso(P("G1.", d), sprintf("%d formas en %d contenedores", length(SEN[[d]]), con), length(mal) == 0L,
         P(length(mal), " sin detectar: ", paste(head(mal, 6), collapse = "; ")))
    mal <- 0L; tot <- 0L; fs <- character(0)
    for (s in enc2utf8(SEN[[d]])) { n0 <- nchar(s, "bytes") + 1L
      for (L in n0:max(n0, 135L)) { relleno <- P(s, " ", strrep("y", L - n0)); fs <- c(fs, esc(relleno, nuevo("rds"))) } }
    b <- barrer_contenido(fs); tot <- length(fs); mal <- sum(!vapply(seq_along(fs), function(i) tiene(b[i, ], d), logical(1))); unlink(fs)
    caso(P("G1.", d, ".L"), sprintf("al inicio de una cadena de cualquier largo (%d cadenas)", tot), mal == 0L, P(mal, " sin detectar"))
  }
  num <- list(rut = data.frame(rut = 12345678), RUT_DV = data.frame(RUT_DV = 5L), telefono = list(telefono = 1), correo = c(correo = "x"), Cedula = structure(list("x"), names = "C\u00e9dula"), hondo = hondo(list(run = 1), 30L), attr = structure(1, rut = 12345678))
  fs <- vapply(num, function(o) esc(o, nuevo("rds")), ""); b <- barrer_contenido(unname(fs))
  ok <- vapply(seq_along(fs), function(i) tiene(b[i, ], "campo_identificador"), logical(1))
  caso("G1.numero", "un campo identificador con valor numerico o de texto", all(ok), paste(names(num)[!ok], collapse = ", "))
  fs <- c(tex("id,RUT\n1,5\n", nuevo("csv")), tex("# nota\n\"id\";\"Tel\u00e9fono\"\n1;5\n", nuevo("csv")), tex("\ufeffcorreo,id\na,1\n", nuevo("csv")),
          tex("Nomina de invitados;;\nNombre;Domicilio;RUT\nAna;x;1\n", nuevo("csv")), tex("Nombre,Correo electr\u00f3nico\nAna,x\n", nuevo("csv")))
  b <- barrer_contenido(fs); caso("G1.csv", "una columna identificadora en la cabecera de un csv", all(vapply(seq_along(fs), function(i) tiene(b[i, ], "campo_identificador"), logical(1))), paste(b$estado, collapse = ","))
  d <- file.path(TMP, "nom"); dir.create(d); f <- file.path(d, P("ficha_12345678", g, "5.json")); tex("{}", f)
  caso("G1.ruta", "un dato en el nombre del archivo", tiene(barrer_contenido(f), "rut_sin_puntos"))
  mil <- esc(as.list(as.character(1:300000)), nuevo("rds")); t0 <- proc.time()[[3]]
  b <- tryCatch({ setTimeLimit(elapsed = 90, transient = TRUE); barrer_contenido(mil) }, error = function(e) data.frame(estado = "sin terminar")); setTimeLimit(elapsed = Inf)
  caso("G1.lista", "una lista de 300 mil elementos se recorre en menos de 60 s", identical(b$estado, "limpio") && proc.time()[[3]] - t0 < 60)
  h <- esc(hondo(P("RUT ", "12345678"), 3000L), nuevo("rds")); b <- barrer_contenido(h)
  caso("G1.fondo", "una lista de 3000 niveles se detecta o se declara ilegible, nunca limpia", !identical(b$estado, "limpio"))
}

# ---- G2: lo que no se puede mirar es ilegible, con el dato adentro ----------
if (grupo("G2")) {
  s <- P("ana", a, "ejemplo.cl"); base <- readBin(esc(data.frame(a = s), nuevo("rds")), "raw", 1e6); n <- length(base)
  gz <- function(r) { f <- nuevo("gz"); con <- gzfile(f, "wb"); writeBin(r, con); close(con); readBin(f, "raw", 1e7) }
  ser <- function(o) serialize(o, NULL, xdr = TRUE); e1 <- new.env(); assign("x", s, e1)
  malo <- rawToChar(as.raw(c(0x61, 0xff, 0x62))); lat <- rawToChar(as.raw(c(0x61, 0xf1, 0x6f))); Encoding(lat) <- "latin1"
  bit <- base; bit[n - 6L] <- xor(bit[n - 6L], as.raw(1L)); medio <- base; medio[n %/% 2L] <- xor(medio[n %/% 2L], as.raw(255L))
  dirf <- nuevo("rds"); dir.create(dirf); lk <- nuevo("json"); file.symlink(tex("{}", nuevo("json")), lk); lkr <- nuevo("txt"); file.symlink(file.path(TMP, "no_hay"), lkr)
  gn <- c(base[1:3], as.raw(8L), base[5:10], charToRaw(s), as.raw(0L), base[-(1:10)])
  J <- function(...) as.raw(c(...)); jt <- charToRaw(P("{\"a\":\"", s, "\"}"))
  casos <- list(
    list("no existe", file.path(TMP, "no_existe.rds"), "no_existe"), list("carpeta", dirf, "no_es_archivo"),
    list("enlace a un archivo", lk, "enlace"), list("enlace roto", lkr, c("enlace", "no_existe")),
    list("extension no declarada", crudo(jt, nuevo("bin")), "formato_no_admitido"), list("xml suelto", crudo(jt, nuevo("xml")), "formato_no_admitido"), list("sin extension", crudo(jt, file.path(TMP, "suelto")), "formato_no_admitido"),
    list("rds de 0 bytes", crudo(raw(0), nuevo("rds")), "compresion_no_admitida"), list("rds que es texto", tex(P("hola ", s), nuevo("rds")), "compresion_no_admitida"),
    list("rds sin comprimir", esc(s, nuevo("rds"), compress = FALSE), "compresion_no_admitida"), list("rds en xz", esc(s, nuevo("rds"), compress = "xz"), "compresion_no_admitida"), list("rds en bzip2", esc(s, nuevo("rds"), compress = "bzip2"), "compresion_no_admitida"),
    list("rds truncado al final", crudo(base[1:(n - 6L)], nuevo("rds")), "descompresion_incompleta"), list("rds truncado a la mitad", crudo(base[1:(n %/% 2L)], nuevo("rds")), "descompresion_incompleta"),
    list("rds con el control alterado", crudo(bit, nuevo("rds")), "descompresion_incompleta"), list("rds con un byte alterado", crudo(medio, nuevo("rds")), c("descompresion_incompleta", "no_deserializa", "serializacion_no_admitida", "volumen_no_cuadra")),
    list("rds con cola en claro", crudo(c(base, charToRaw(s)), nuevo("rds")), "descompresion_incompleta"), list("rds con un segundo miembro gzip", crudo(c(base, gz(charToRaw(s))), nuevo("rds")), c("descompresion_incompleta", "volumen_no_cuadra")),
    list("rds con una cola que repite el control", crudo(c(base, charToRaw(s), base[n - 7:0]), nuevo("rds")), "descompresion_incompleta"),
    list("rds con otro miembro vacio detras, con un nombre en claro", crudo(c(base, as.raw(c(0x1f, 0x8b, 8, 8, 0, 0, 0, 0, 0, 3)), charToRaw(s), as.raw(c(0, 3, 0, 0, 0, 0, 0)), base[n - 3:0]), nuevo("rds")), "descompresion_incompleta"),
    list("rds con el largo alterado", crudo(c(base[-n], xor(base[n], as.raw(1L))), nuevo("rds")), "descompresion_incompleta"),
    list("rds despues de un miembro gzip vacio", crudo(c(gz(raw(0)), base), nuevo("rds")), "descompresion_incompleta"),
    list("rds con un nombre en la cabecera gzip", crudo(gn, nuevo("rds")), "compresion_no_admitida"),
    list("rds en ascii", esc(s, nuevo("rds"), ascii = TRUE), "serializacion_no_admitida"), list("gzip que no es rds", crudo(gz(charToRaw(P("hola ", s))), nuevo("rds")), "serializacion_no_admitida"),
    list("rds cortado y recomprimido", crudo(gz(head(ser(data.frame(a = s, b = "z")), -20L)), nuevo("rds")), "no_deserializa"), list("bytes despues del objeto", crudo(gz(c(ser("a"), charToRaw(s))), nuevo("rds")), "volumen_no_cuadra"),
    list("entorno", esc(e1, nuevo("rds")), "tipo_no_admitido"), list("entorno en un atributo", esc(structure(1, e = e1), nuevo("rds")), "tipo_no_admitido"), list("entorno en una lista honda", esc(hondo(e1, 40L), nuevo("rds")), "tipo_no_admitido"),
    list("raw", esc(charToRaw(s), nuevo("rds")), "tipo_no_admitido"), list("raw en una columna", { d <- data.frame(i = 1); d$r <- list(charToRaw(s)); esc(d, nuevo("rds")) }, "tipo_no_admitido"),
    list("funcion", esc(eval(parse(text = "function(x) 'z'")), nuevo("rds")), "tipo_no_admitido"), list("simbolo", esc(as.name(s), nuevo("rds")), "tipo_no_admitido"), list("llamada", esc(call("f", s), nuevo("rds")), "tipo_no_admitido"), list("formula", esc(y ~ x, nuevo("rds")), "tipo_no_admitido"), list("complejo", esc(1i, nuevo("rds")), "tipo_no_admitido"),
    list("rds con UTF-8 invalido", esc(data.frame(x = malo), nuevo("rds")), "utf8_invalido"), list("rds con UTF-8 invalido en un nombre", esc(setNames(list(1), malo), nuevo("rds")), "utf8_invalido"), list("rds con UTF-8 invalido en un atributo", esc(structure(1, z = malo), nuevo("rds")), "utf8_invalido"), list("rds con latin1", esc(lat, nuevo("rds")), "utf8_invalido"),
    list("json con UTF-8 invalido", crudo(c(jt, J(0xff)), nuevo("json")), "utf8_invalido"), list("csv en latin1", crudo(c(charToRaw("a\n"), J(0xf1)), nuevo("csv")), "utf8_invalido"), list("txt con UTF-8 cortado", crudo(c(jt, J(0xc3)), nuevo("txt")), "utf8_invalido"),
    list("txt con un byte nulo al medio", crudo(c(charToRaw("ab"), J(0), jt), nuevo("txt")), "byte_nulo"), list("json con un byte nulo al inicio", crudo(c(J(0), jt), nuevo("json")), "byte_nulo"), list("csv con un byte nulo al final", crudo(c(jt, J(0)), nuevo("csv")), "byte_nulo"), list("txt en UTF-16", crudo(as.vector(rbind(jt, as.raw(0))), nuevo("txt")), "byte_nulo"))
  if (Sys.info()[["user"]] != "root") { f <- tex(s, nuevo("txt")); Sys.chmod(f, "000"); casos <- c(casos, list(list("sin permiso de lectura", f, "no_abre"))) } else cat("nota  G2      sin permiso de lectura: no se prueba como root\n")
  b <- barrer_contenido(vapply(casos, `[[`, "", 2L))
  for (i in seq_along(casos)) caso(sprintf("G2.%02d", i), casos[[i]][[1]], identical(b$estado[i], "ilegible") && b$motivo[i] %in% casos[[i]][[3]], P(b$estado[i], " / ", b$motivo[i]))
}

# ---- G3: lo que no es un dato personal no detiene ---------------------------
if (grupo("G3")) {
  LIM <- c(monto = "el guarismo \"166951281\" a \"189695752\"", decimal = "0.98387096774193505", boletin = "18232-25", fecha = "2026-12-24T23:59:59-03:00", compacta = "20261224-0312", miles = "$12.345.678 y 1.035.811 pesos",
           ley = "Ley N\u00b0 20.019", ruta = "Ruta 5 Sur, $1.035.811", fruto = "fruto de 2.098.391 aportes", disfrute = "disfrute 12345678", vacio = "<RUT/><RUTDV/>", vacio2 = "<RUT></RUT><RUTDV >  </RUTDV>", nil = "<RUT xsi:nil=\"true\"/>\n<Id>12345678</Id>",
           json_nulo = "{\"telefono\": null, \"rut\": \"\", \"correo\": [], \"run\": {}}", arroba = "3 kg @ 2 y @camara_cl", url = "https://www.camara.cl/v.aspx?prmID=12345678&t=2", resolucion = "resoluci\u00f3n 1234567-2026", id = "Id 987654321",
           ruta2 = "enruta 1.234.567", correo_palabra = "por correo electr\u00f3nico, art\u00edculo 12", telefono_palabra = "servicio de telefon\u00eda 2026", tilde = "\u00d1u\u00f1oa \u2014 \u00ab\u00c1ngel\u00bb", tab = "a\tb\r\nc",
           bip = P("c\u00f3digo BIP N\u00b0 30481237", g, "0"), cuotas = "$12.345.678 - 5 cuotas", oficio = P("oficio N\u00b0 20261224", g, "1"), archivo = P("https://www.camara.cl/doc/20261224", g, "3.pdf"), otro_digito = P("expediente 12345678", g, "9"), rango = "entre 1.500.000 - 2.000.000 pesos", rango2 = P("de 1.500.000", g, "2.000.000"),
           cedula_monto = "la c\u00e9dula de identidad, por $1.500.000 miles", cedula_multa = "notificaci\u00f3n por c\u00e9dula, con multa de hasta $2.098.391", monto56 = "$56.912.345.678 y 56.912.345.678 pesos", guarismo56 = "$ 56912345678",
           celular_monto = "telefon\u00eda celular $12.345.678", fono_monto = "Programa Fono Infancia, $87.293.704 miles", movil_monto = "trimestre m\u00f3vil, por M$87.293.704", movil_miles = "telefon\u00eda m\u00f3vil: 87.293.704", movil_anios = "red m\u00f3vil 2024-2026", movil_fecha = "telefon\u00eda m\u00f3vil, 2024-10-15", cuenta = "Instagram @maria.perez")
  fs <- character(0); for (x in LIM) fs <- c(fs, esc(data.frame(a = x), nuevo("rds")), tex(P("[", x, "]"), nuevo("txt")))
  b <- barrer_contenido(fs); et <- rep(names(LIM), each = 2L); m <- b$estado != "limpio"
  caso("G3.texto", sprintf("%d textos legislativos corrientes, en rds y en texto", length(LIM)), !any(m), paste(unique(P(et[m], ":", b$detectores[m], b$motivo[m])), collapse = " "))
  OBJ <- list(na = data.frame(rut = NA, correo = "", telefono = NA_character_), nulo = NULL, vacia = list(), cero = data.frame(rut = character(0)), numeros = c(166951281, 1e15, NA, Inf), entero = 2000000000L, fecha = as.POSIXct(1.7e9, origin = "1970-01-01"), logico = c(TRUE, NA), secuencia = 1:100000, na_chr = NA_character_, vecinas = c("Regula las redes de telefon\u00eda m\u00f3vil", "987654321"), vecinas2 = list(nombre = "Sobre la c\u00e9dula", id = "20261224"))
  fs <- vapply(OBJ, function(o) esc(o, nuevo("rds")), ""); b <- barrer_contenido(unname(fs)); m <- b$estado != "limpio"
  caso("G3.objeto", sprintf("%d objetos sin dato personal", length(OBJ)), !any(m), paste(names(OBJ)[m], b$detectores[m], b$motivo[m], collapse = "; "))
  f0 <- file.path(TMP, ".gitkeep"); file.create(f0); b <- barrer_contenido(c(f0, tex("", nuevo("json"))))
  caso("G3.cero", "un archivo de texto de 0 bytes es limpio con volumen 0", all(b$estado == "limpio") && all(b$bytes_disco == 0) && all(b$bytes_barridos == 0))
}

# ---- G4: contrato de la funcion ---------------------------------------------
if (grupo("G4")) {
  s <- P("ana.unica", a, "ejemplo.cl"); f1 <- esc(data.frame(a = "x"), nuevo("rds")); f2 <- tex(P("{\"a\":\"", s, "\"}"), nuevo("json")); f3 <- file.path(TMP, "no_existe.txt")
  md <- tools::md5sum(c(f1, f2)); ls0 <- list.files(TMP, all.files = TRUE); av <- 0L
  sal <- capture.output(b <- withCallingHandlers(barrer_contenido(c(f2, f1, f3, f2)), warning = function(w) { av <<- av + 1L; invokeRestart("muffleWarning") }))
  caso("G4.1", "una fila por entrada, en su orden y con repetidos", identical(b$archivo, c(f2, f1, f3, f2)) && identical(b$estado, c("hallazgos", "limpio", "ilegible", "hallazgos")))
  caso("G4.2", "columnas y tipos", identical(names(b), COL) && is.character(b$estado) && is.numeric(b$bytes_disco) && is.numeric(b$coincidencias))
  caso("G4.3", "no imprime, no advierte y no deja archivos", length(sal) == 0L && av == 0L && identical(ls0, list.files(TMP, all.files = TRUE)))
  caso("G4.4", "no toca lo que lee", identical(md, tools::md5sum(c(f1, f2))))
  le <- b$estado != "ilegible"
  caso("G4.5", "lo leido reconcilia: barridos igual a contenido; en texto, igual a disco", all(b$bytes_barridos[le] == b$bytes_contenido[le]) && b$bytes_contenido[1] == file.size(f2) && b$bytes_disco[2] == file.size(f1) && b$bytes_contenido[2] > 0)
  caso("G4.6", "lo ilegible declara 0 bytes barridos y un motivo; lo demas, motivo NA", all(b$bytes_barridos[!le] == 0) && b$motivo[3] %in% MOT && all(is.na(b$motivo[le])))
  caso("G4.7", "el resultado no copia el texto hallado", !any(grepl("ana.unica", unlist(lapply(b[setdiff(COL, "archivo")], as.character)), fixed = TRUE)) && b$coincidencias[1] >= 1)
  z <- tryCatch(barrer_contenido(character(0)), error = function(e) NULL); caso("G4.8", "sin entradas devuelve 0 filas con las mismas columnas", is.data.frame(z) && nrow(z) == 0L && identical(names(z), COL))
  z <- tryCatch(barrer_contenido(c("", NA_character_, f1)), error = function(e) NULL); caso("G4.9", "una entrada vacia o NA es ilegible y no aborta", is.data.frame(z) && identical(z$estado, c("ilegible", "ilegible", "limpio")))
  fs <- c(f1, f2, esc(P("c\u00e9dula N\u00b0 ", "12.345.678"), nuevo("rds")), tex(P("tel\u00e9fono ", "912345678"), nuevo("txt")), esc(structure(list("x"), names = "Direcci\u00f3n"), nuevo("rds")), esc("\u00d1u\u00f1oa", nuevo("rds")))
  aux <- nuevo("R"); out <- nuevo("tsv")
  writeLines(c("a <- commandArgs(TRUE)", "source(a[1]); source(a[2])", "b <- barrer_contenido(a[-(1:3)])", "write.table(b[c('estado','detectores','coincidencias','bytes_barridos')], a[3], quote = FALSE, row.names = FALSE)"), aux)
  corre <- function(l) { unlink(out); suppressWarnings(system2("env", c(P("LC_ALL=", l), P("LANG=", l), "Rscript", "--no-init-file", "--no-environ", shQuote(c(aux, file.path(RAIZ, "10_utils", "10_utils.R"), MODULO, out, fs))), stdout = FALSE, stderr = FALSE)); if (file.exists(out)) readLines(out) else "sin salida" }
  r1 <- corre("C"); r2 <- corre("en_US.UTF-8"); caso("G4.10", "da lo mismo con LC_ALL=C que con UTF-8", identical(r1, r2) && length(r1) == 7L, P(r1[1], " | ", r2[1]))
}

# ---- Repositorio de prueba --------------------------------------------------
git <- function(d, ...) { r <- suppressWarnings(system2("git", c("-C", shQuote(d), ...), stdout = TRUE, stderr = TRUE)); r }
mini <- function() {
  d <- tempfile("repo_", TMP); dir.create(d)
  for (x in c("10_utils", "20_insumos/camara", "20_insumos/senado", "20_insumos/territorio", "40_salidas/json/perfiles", "docs/data/perfiles", ".github/workflows")) dir.create(file.path(d, x), recursive = TRUE)
  cp <- function(f, x = f) stopifnot(file.copy(file.path(RAIZ, f), file.path(d, x)))
  for (f in c("10_utils/10_utils.R", "10_utils/10_configuracion.R", "10_utils/10_locale.R", ".gitignore", "20_insumos/territorio/catalogo_distrito_region.csv")) cp(f)
  file.copy(MODULO, file.path(d, "10_utils/10_barrido_contenido.R"))
  esc(data.frame(boletin = "18232-25", xml = "<RUT/>"), file.path(d, "20_insumos/camara/20260101_a.rds")); esc(data.frame(boletin = "18232-25"), file.path(d, "20_insumos/senado/20260101_b.rds")); file.create(file.path(d, "20_insumos/camara/.gitkeep"))
  for (x in c("40_salidas/json", "docs/data")) { tex("[{\"id\":\"1009\"}]\n", file.path(d, x, "indice_diputados.json")); tex("{\"id\":\"1009\"}\n", file.path(d, x, "perfiles/1009.json")) }
  git(d, "init", "-q", "-b", "main"); git(d, "config", "user.name", "prueba"); git(d, "config", "user.email", P("prueba", a, "localhost")); git(d, "add", "-A"); git(d, "commit", "-q", "-m", "base"); d
}
puerta <- function(d, ...) { r <- NA; out <- capture.output(r <- tryCatch(compuerta_contenido(raiz = d, ...), error = function(e) P("error: ", conditionMessage(e)))); list(r = r, out = out) }
S0 <- P("ana.oculta", a, "ejemplo.cl")

# ---- G5: la compuerta -------------------------------------------------------
if (grupo("G5")) {
  es <- function(x, v) is.numeric(x$r) && length(x$r) == 1L && x$r == v
  ult <- function(x) tail(x$out[nzchar(x$out)], 1)
  d <- mini(); x <- puerta(d, exigir_staged = TRUE); nv <- length(git(d, "ls-files", "--", shQuote(alcance_contenido())))
  caso("G5.01", "sin cambios: pasa, y dice rutas, estados, archivos y bytes", es(x, 0) && identical(ult(x), "COMPUERTA DE CONTENIDO: PASA") && any(grepl(sprintf("%d archivo", nv), x$out)) && sum(grepl("[1-9][0-9]* bytes barridos", x$out)) == 1L &&
         all(vapply(c(alcance_contenido(), ESTADOS_CONTENIDO), function(p) any(grepl(p, x$out, fixed = TRUE)), logical(1))), paste(x$out, collapse = " / "))
  tex(P("{\"id\":\"1009\",\"nota\":\"", S0, "\"}"), file.path(d, "docs/data/perfiles/1009.json")); git(d, "add", "docs/data"); x <- puerta(d, exigir_staged = TRUE)
  caso("G5.02", "crudo sin cambios y un derivado con dato: detiene", es(x, 1) && identical(ult(x), "COMPUERTA DE CONTENIDO: DETIENE") && any(grepl("HALLAZGO.*docs/data/perfiles/1009[.]json.*correo", x$out)))
  caso("G5.03", "la salida no copia el dato", !any(grepl("ana.oculta", x$out, fixed = TRUE)))
  d <- mini(); esc(P("RUT ", "12345678"), file.path(d, "20_insumos/senado/20260108_b.rds")); git(d, "add", "20_insumos"); caso("G5.04", "una captura nueva con dato: detiene", es(puerta(d, exigir_staged = TRUE), 1))
  d <- mini(); crudo(charToRaw("no es un rds"), file.path(d, "20_insumos/camara/20260108_a.rds")); git(d, "add", "20_insumos"); x <- puerta(d, exigir_staged = TRUE); caso("G5.05", "una captura ilegible: detiene y dice el motivo", es(x, 1) && any(grepl("ILEGIBLE.*compresion_no_admitida", x$out)))
  d <- mini(); esc(S0, file.path(d, "20_insumos/camara/20260108_a.rds")); x <- puerta(d); caso("G5.06", "un archivo sin seguimiento no se commitea y no detiene", es(x, 0))
  d <- mini(); tex("{\"id\":\"2\"}", file.path(d, "docs/data/perfiles/1009.json")); caso("G5.07", "el disco difiere de lo que se commitea: detiene", es(puerta(d), 1))
  d <- mini(); f <- file.path(d, "40_salidas/json/perfiles/1009.json"); tex(P("{\"n\":\"", S0, "\"}"), f); git(d, "add", "40_salidas"); tex("{\"id\":\"1009\"}\n", f); caso("G5.08", "el dato esta en el indice y no en el disco: detiene", es(puerta(d), 1))
  d <- mini(); unlink(file.path(d, "docs/data/perfiles/1009.json")); caso("G5.09", "un versionado que falta en el disco: detiene", es(puerta(d), 1))
  d <- mini(); git(d, "rm", "-q", "docs/data/perfiles/1009.json"); caso("G5.10", "un archivo dado de baja en el commit no detiene", es(puerta(d, exigir_staged = TRUE), 0))
  d <- mini(); git(d, "rm", "-q", "-r", "20_insumos/senado"); git(d, "commit", "-q", "-m", "x"); caso("G5.11", "una ruta del alcance sin archivos: detiene", es(puerta(d), 1))
  d <- mini(); tex("hola\n", file.path(d, "nota.txt")); git(d, "add", "nota.txt")
  caso("G5.12", "algo en el commit que el barrido no miro: detiene si se exige", es(puerta(d, exigir_staged = TRUE), 1)); caso("G5.13", "y no detiene en el uso a mano", es(puerta(d), 0))
  d <- tempfile("nada_", TMP); dir.create(d); caso("G5.14", "una carpeta que no es repositorio: detiene", es(puerta(d), 1))
  d <- mini(); f <- P("docs/data/perfiles/12345678", g, "5.json"); tex("{}", file.path(d, f)); git(d, "add", "docs/data"); x <- puerta(d); caso("G5.15", "un dato en el nombre: detiene sin imprimirlo", es(x, 1) && !any(grepl(P("12345678", g, "5"), x$out, fixed = TRUE)))
  d <- mini(); cf <- file.path(d, "10_utils/10_configuracion.R"); cat(P("# ", S0, "\n"), file = cf, append = TRUE); git(d, "add", "10_utils"); caso("G5.16", "un dato en 10_configuracion.R: detiene", es(puerta(d), 1))
  d <- mini(); f <- "docs/data/perfiles/\u00f1u\u00f1o a.json"; tex(P("{\"n\":\"", S0, "\"}"), file.path(d, f)); git(d, "add", "docs/data"); caso("G5.17", "un nombre con tilde y espacio no escapa al barrido", es(puerta(d), 1))
  d <- mini(); file.symlink("indice_diputados.json", file.path(d, "docs/data/enlace.json")); git(d, "add", "docs/data"); caso("G5.18", "un enlace simbolico versionado: detiene", es(puerta(d), 1))
  viejo <- Sys.getenv("PATH"); Sys.setenv(PATH = file.path(TMP, "sin_nada")); x <- puerta(mini0 <- d); Sys.setenv(PATH = viejo); caso("G5.19", "sin git: detiene", es(x, 1))
}

# ---- G6: los workflows ------------------------------------------------------
if (grupo("G6")) {
  yml <- readLines(file.path(RAIZ, ".github/workflows/refresh-semanal.yml"), encoding = "UTF-8"); ver <- readLines(file.path(RAIZ, ".github/workflows/verificacion.yml"), encoding = "UTF-8")
  i <- grep("- name: Commit en rama y apertura del PR", yml, fixed = TRUE); j <- grep("^\\s*run: \\|", yml); j <- j[j > i][1]
  sang <- function(x) nchar(sub("\\S.*$", "", x)); k <- j + 1L; while (k <= length(yml) && (!nzchar(trimws(yml[k])) || sang(yml[k]) > sang(yml[j]))) k <- k + 1L
  paso <- yml[(j + 1L):(k - 1L)]; pos <- function(p) { w <- grep(p, paso); w <- w[!grepl("^\\s*#", paso[w])]; if (length(w)) w[1] else NA }
  o <- c(pos("^\\s*git add "), pos("Validacion del staged"), pos("compuerta_contenido\\("), pos("^\\s*if git diff --cached --quiet"), pos("^\\s*git commit "), pos("^\\s*git push "))
  caso("G6.1", "la compuerta va despues de la de rutas y antes de decidir si hay commit", !anyNA(o) && !is.unsorted(o, strictly = TRUE), paste(o, collapse = " "))
  caso("G6.2", "el paso exige que todo lo del commit este barrido", any(grepl("exigir_staged\\s*=\\s*TRUE", paso)))
  # Cada job que corre R lleva su LANG, y cada paso nuevo su `if: always()`.
  trozos <- function(y, p) { w <- grep(p, y); lapply(seq_along(w), function(q) y[w[q]:(if (q < length(w)) w[q + 1L] - 1L else length(y))]) }
  idioma <- function(y) { u <- y[seq(grep("^jobs:", y)[1], length(y))]; con_r <- Filter(function(t) any(grepl("Rscript", t)), trozos(u, "^  [A-Za-z_-]+:\\s*$"))
    length(con_r) > 0L && all(vapply(con_r, function(t) any(grepl("^ {6}LANG: [\"']?[A-Za-z_]+\\.UTF-8", t)), logical(1))) }
  siempre <- function(p) { t <- Filter(function(t) any(grepl(p, t, fixed = TRUE)), trozos(ver, "^ {6}- ")); length(t) == 1L && any(grepl("^\\s+if: always\\(\\)", t[[1]])) }
  caso("G6.3", "verificacion.yml corre siempre el arnes y la compuerta, y mira los datos", siempre("Rscript 50_documentacion/andamios/50_verificar_barrido_contenido.R") && siempre("compuerta_contenido(") && all(vapply(c("20_insumos/**", "40_salidas/json/**", "docs/data/**"), function(p) any(grepl(p, ver, fixed = TRUE)), logical(1))))
  caso("G6.8", "todo job que corre R declara LANG en UTF-8 (POLITICA 5.2bis)", idioma(yml) && idioma(ver))
  bin <- file.path(TMP, "bin"); dir.create(bin); writeLines(c("#!/bin/sh", "echo \"gh $*\" >> \"$GH_LOG\"", "exit 0"), file.path(bin, "gh")); Sys.chmod(file.path(bin, "gh"), "755")
  sh <- file.path(TMP, "paso.sh"); writeLines(substring(paso, sang(yml[j]) + 3L), sh)
  corre <- function(cambio) {
    d <- mini(); rem <- tempfile("rem_", TMP); system2("git", c("init", "-q", "--bare", shQuote(rem))); git(d, "remote", "add", "origin", shQuote(rem)); git(d, "push", "-q", "origin", "main")
    cambio(d); rt <- tempfile("rt_", TMP); dir.create(rt); writeLines("resumen", file.path(rt, "resumen_diff.txt")); lg <- file.path(rt, "gh.log"); file.create(lg); wd <- getwd(); on.exit(setwd(wd)); setwd(d)
    out <- suppressWarnings(system2("env", c(P("PATH=", shQuote(P(bin, ":", Sys.getenv("PATH")))), "CORTE=2026-01-08", P("RUNNER_TEMP=", shQuote(rt)), P("RESUMEN=", shQuote(file.path(rt, "resumen_diff.txt"))), P("GH_LOG=", shQuote(lg)), "GH_TOKEN=x", "GITHUB_REPOSITORY=x/y", "bash", "-e", shQuote(sh)), stdout = TRUE, stderr = TRUE))
    st <- attr(out, "status"); list(st = if (is.null(st)) 0L else st, out = out, ramas = git(rem, "branch", "--list", shQuote("refresh/*")), gh = readLines(lg))
  }
  ok <- function(d) { esc(data.frame(boletin = "18233-07"), file.path(d, "20_insumos/camara/20260108_a.rds")); for (x in c("40_salidas/json", "docs/data")) tex("{\"id\":\"1009\",\"n\":2}\n", file.path(d, x, "perfiles/1009.json")) }
  x <- corre(ok); caso("G6.4", "refresh limpio: publica la rama y abre el PR", x$st == 0 && length(x$ramas) == 1L && any(grepl("pr create", x$gh)) && any(x$out == "COMPUERTA DE CONTENIDO: PASA"), tail(x$out, 1))
  x <- corre(function(d) for (y in c("40_salidas/json", "docs/data")) tex(P("{\"c\":\"", S0, "\"}"), file.path(d, y, "perfiles/1009.json")))
  caso("G6.5", "solo derivados, con dato: ni commit, ni rama, ni PR, ni el dato en el log", x$st != 0 && length(x$ramas) == 0L && !any(grepl("pr create", x$gh)) && !any(grepl("ana.oculta", x$out, fixed = TRUE)))
  x <- corre(function(d) { ok(d); crudo(as.raw(c(0x1f, 0x8b, 0x08, 0, 0, 0)), file.path(d, "20_insumos/senado/20260108_b.rds")) }); caso("G6.6", "una captura ilegible: ni commit, ni rama, ni PR", x$st != 0 && length(x$ramas) == 0L && !any(grepl("pr create", x$gh)))
  x <- corre(function(d) NULL); caso("G6.7", "sin cambios: sale en 0, sin rama, y la compuerta igual declaro su volumen", x$st == 0 && length(x$ramas) == 0L && any(grepl("bytes barridos", x$out)))
}

# ---- G7: lo versionado hoy --------------------------------------------------
if (grupo("G7")) {
  t0 <- proc.time()[["elapsed"]]; x <- puerta(RAIZ); s <- proc.time()[["elapsed"]] - t0
  caso("G7.1", "todo lo versionado en el alcance pasa", identical(as.integer(x$r), 0L), paste(tail(x$out, 4), collapse = " / "))
  caso("G7.2", sprintf("en menos de 180 s (%.0f s)", s), s < 180)
  cat(paste0("      | ", x$out), sep = "\n")
}
fin()
