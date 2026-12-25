# =============================================================================
# 50_verificar_barrido_contenido.R
# -----------------------------------------------------------------------------
# Proposito: probar, sin red, que 10_utils/10_barrido_contenido.R ve un dato
#            personal en cualquier forma y lugar, que declara ilegible lo que no
#            puede mirar entero, que no detiene por un texto corriente y que su
#            compuerta detiene cuando debe (P-105, D72).
# Como:      arma archivos y repositorios de prueba en tempdir(). El arbol del
#            proyecto no se toca y ningun dato de prueba queda escrito aqui: los
#            senuelos se arman con piezas en ejecucion.
# Uso:       Rscript 50_documentacion/andamios/50_verificar_barrido_contenido.R
#            ... --modulo=<ruta.R>   contra otra copia del modulo (para ver fallar
#                                    al arnes con una copia rota a proposito).
# Salida:    una linea [ok] o [FALLA] por caso; estado 1 si alguno falla. Las
#            salidas de la compuerta se capturan y no se imprimen: una linea
#            DETIENE de un caso se confundiria en el registro con la de verdad.
# Creado:    2026-12-24 (sesion 27)
# =============================================================================

# ---- Carga -------------------------------------------------------------------
este  <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
raiz  <- normalizePath(file.path(dirname(este), "..", ".."))
opcion <- grep("^--modulo=", commandArgs(TRUE), value = TRUE)
MODULO <- if (length(opcion)) sub("^--modulo=", "", opcion[1]) else file.path(raiz, "10_utils", "10_barrido_contenido.R")
MODULO <- normalizePath(MODULO, mustWork = TRUE)

source(file.path(raiz, "10_utils", "10_locale.R"))
asegurar_locale_utf8("arnes del barrido de contenido")
source(file.path(raiz, "10_utils", "10_utils.R"))
source(MODULO)

# La configuracion de git de la maquina no puede cambiar el resultado.
Sys.setenv(GIT_CONFIG_GLOBAL = "/dev/null", GIT_CONFIG_SYSTEM = "/dev/null", GIT_TERMINAL_PROMPT = "0",
           GIT_AUTHOR_NAME = "arnes", GIT_AUTHOR_EMAIL = "arnes", GIT_COMMITTER_NAME = "arnes",
           GIT_COMMITTER_EMAIL = "arnes")
Sys.unsetenv(c("GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"))

taller <- file.path(tempdir(), "p105_arnes")
dir.create(taller)

# ---- Utilidades del arnes ----------------------------------------------------
fallas <- 0L; casos <- 0L
caso <- function(nombre, condicion, detalle = "") {
  casos <<- casos + 1L
  ok <- isTRUE(tryCatch(condicion, error = function(e) { detalle <<- conditionMessage(e); FALSE }))
  if (!ok) fallas <<- fallas + 1L
  cat(sprintf("%-8s %s%s\n", if (ok) "[ok]" else "[FALLA]", nombre,
              if (!ok && nzchar(detalle)) paste0("\n         ", detalle) else ""))
}
numero <- 0L
ruta_nueva <- function(extension) {
  numero <<- numero + 1L
  file.path(taller, sprintf("f%05d.%s", numero, extension))
}
bytes_a   <- function(bytes, extension) { f <- ruta_nueva(extension); writeBin(bytes, f); f }
texto_a   <- function(texto, extension = "txt") bytes_a(charToRaw(enc2utf8(texto)), extension)
objeto_a  <- function(objeto, ...) { f <- ruta_nueva("rds"); saveRDS(objeto, f, ...); f }
escribir  <- function(texto, ruta) writeBin(charToRaw(enc2utf8(texto)), ruta)
comprimir <- function(bytes) {
  f <- ruta_nueva("gz"); con <- gzfile(f, "wb"); writeBin(bytes, con); close(con)
  readBin(f, "raw", file.size(f))
}
ve <- function(ruta, detector) {
  b <- barrer_contenido(ruta)
  identical(b$estado, "hallazgos") && detector %in% strsplit(b$detectores, ",", fixed = TRUE)[[1]]
}
en_que <- function(ruta) { b <- barrer_contenido(ruta); paste(b$estado, b$motivo, b$detectores) }

# ---- Senuelos: siempre en piezas ---------------------------------------------
junta <- paste0
arroba <- "@"; guion <- "-"
# Digito verificador, calculado aqui y no con la funcion del modulo.
digito <- function(cuerpo) {
  suma <- 0L; factor <- 2L
  for (c in rev(strsplit(cuerpo, "")[[1]])) {
    suma <- suma + as.integer(c) * factor
    factor <- if (factor == 7L) 2L else factor + 1L
  }
  r <- 11L - suma %% 11L
  if (r == 11L) "0" else if (r == 10L) "K" else as.character(r)
}
primer_cuerpo <- function(desde, con) { while (digito(as.character(desde)) != con) desde <- desde + 1L; as.character(desde) }
puntos <- function(cuerpo) sub("^([0-9]+)([0-9]{3})([0-9]{3})$", "\\1.\\2.\\3", cuerpo)
C8 <- "17654321"; C7 <- "7654321"
K8 <- primer_cuerpo(17654321L, "K"); K7 <- primer_cuerpo(7654321L, "K")
OTRO <- if (digito(C8) == "3") "4" else "3"        # un digito que no calza
MOVIL <- junta("9", "87654321"); FIJO <- junta("32", "2654321")

GUIONES <- c("\u{2010}", "\u{2011}", "\u{2012}", "\u{2013}", "\u{2014}", "\u{2015}", "\u{2212}", "&ndash;",
             "&mdash;", "&minus;", "&#8211;", "&#8212;", "\\u2013", "\\u2014", "&amp;ndash;")
ESPACIOS <- c("\t", "\u{00a0}", "\u{202f}", "&nbsp;", "&#160;", "\\u00a0", "&amp;nbsp;")
ARROBAS <- c("&#64;", "&#x40;", "&commat;", "%40", "\\u0040", "&amp;#64;", "&amp;commat;")

FORMAS <- list(
  correo = c(
    simple = junta("rosa.diaz", arroba, "correo.cl"), subdominio = junta("r", arroba, "a.b.gob.cl"),
    mayusculas = junta("ROSA", arroba, "CORREO.CL"), con_mas = junta("rosa+x", arroba, "correo.com"),
    con_espacios = junta("rosa ", arroba, " correo.cl"),
    setNames(junta("rosa", ARROBAS, "correo.cl"), junta("arroba ", ARROBAS))),
  rut_con_puntos = c(
    ocho = junta(puntos(C8), guion, digito(C8)), siete = junta(puntos(C7), guion, digito(C7)),
    con_k = junta(puntos(K7), guion, "K"), con_k_minuscula = junta(puntos(K8), guion, "k"),
    digito_que_no_calza = junta(puntos(C8), guion, OTRO), con_espacios = junta(puntos(C8), " ", guion, " ", digito(C8)),
    setNames(junta(puntos(C8), GUIONES, digito(C8)), junta("guion ", iconv(GUIONES, "UTF-8", "ASCII", sub = "Unicode"))),
    setNames(junta(puntos(C8), ESPACIOS, guion, ESPACIOS, digito(C8)), junta("espacio ", encodeString(iconv(ESPACIOS, "UTF-8", "ASCII", sub = "Unicode"))))),
  rut_sin_puntos = c(
    ocho = junta(C8, guion, digito(C8)), siete = junta(C7, guion, digito(C7)), con_k = junta(K8, guion, "K"),
    con_k_minuscula = junta(K7, guion, "k"), con_espacios = junta(C8, " ", guion, " ", digito(C8)),
    guion_medio = junta(C8, "\u{2013}", digito(C8))),
  rut_sin_guion = c(ocho = junta(K8, "K"), siete = junta(K7, "k"), con_puntos = junta(puntos(K8), "K")),
  rut_etiquetado = c(
    rut = junta("RUT ", C8), minuscula = junta("rut: ", C7), run = junta("RUN N\u{00b0} ", puntos(C8)),
    con_puntos_en_la_sigla = junta("R.U.T.: ", C8), run_con_puntos = junta("R.U.N. ", C8),
    cedula = junta("c\u{00e9}dula de identidad N\u{00ba} ", puntos(C8)), cedula_sin_tilde = junta("CEDULA ", C7),
    ci = junta("C.I. ", C8), rol_nacional = junta("Rol \u{00da}nico Nacional ", C8),
    rol_tributario = junta("rol unico tributario N\u{00b0}", puntos(C8)), nueve_cifras = junta("RUT ", C8, digito(C8)),
    salto_de_linea = junta("RUT:\r\n", C8), espacio_duro = junta("RUT\u{00a0}", C8)),
  telefono = c(
    mas_junto = junta("+56", MOVIL), mas_grupos = junta("+56 9 ", "8765 4321"), mas_parentesis = junta("+56 (32) ", "265 4321"),
    mas_puntos = junta("+56.9.", "8765.4321"), mas_guiones = junta("+56-32-", "2654321"), mas_ocho = junta("+56 ", "26543210"),
    cero_cero = junta("0056", MOVIL), cero_cero_grupos = junta("0056 32 ", "265 4321"),
    sin_signo = junta("56", MOVIL), sin_signo_fijo = junta("56 2 ", "2654 3210"),
    telefono = junta("Tel\u{00e9}fono: ", MOVIL), sin_tilde = junta("telefono ", FIJO), telef = junta("telef. ", FIJO),
    tel = junta("Tel. (32) ", "2654321"), fono = junta("FONO ", "32 265 4321"), celular = junta("celular 9 ", "8765 4321"),
    cel = junta("cel.: ", MOVIL), movil = junta("m\u{00f3}vil ", MOVIL), whatsapp = junta("WhatsApp ", MOVIL),
    con_numero = junta("tel\u{00e9}fono N\u{00b0} ", MOVIL), de_contacto = junta("tel\u{00e9}fono de contacto: ", MOVIL),
    miles_de_celular = junta("celular ", "987.654.321")),
  campo_identificador = c(
    elemento = junta("<RUT>", C8, "</RUT>"), digito_suelto = "<RUTDV>5</RUTDV>", con_atributos = junta("<Rut tipo=\"a\">\n  ", C8, "\n</Rut>"),
    con_prefijo = "<w:run>1</w:run>", cdata = junta("<RUT><![CDATA[", C8, "]]></RUT>"), hijo = junta("<RUT><Cuerpo>", C8, "</Cuerpo></RUT>"),
    hijo_tras_vacio = "<Cedula><Tipo/><Numero>1</Numero></Cedula>", atributo = "<Persona id=\"1\" rut=\"5\"/>",
    atributo_comilla_simple = "<Persona correo='x'/>", valor = "<Direccion Valor=\"Calle 2\"/>", value = "<Domicilio id=\"1\" value=\"Calle 2\"/>",
    con_tilde = "<Tel\u{00e9}fono>1</Tel\u{00e9}fono>", clave = "{\"rut\": 5}", clave_con_separador = "{\"e-mail\" : \"x\"}",
    clave_con_tilde = "{\"Direcci\u{00f3}n\":\"Calle 2\"}", clave_con_espacio = "{\"correo electr\u{00f3}nico\":\"x\"}",
    clave_lista = "{\"fono\": [1]}", clave_objeto = "{\"pasaporte\": {\"n\": 1}}", clave_cero = "{\"telefono\": 0}", clave_falso = "{\"whatsapp\": false}",
    xml_escapado = "&lt;RUTDV&gt;5&lt;/RUTDV&gt;", xml_escapado_dos_veces = "&amp;lt;RUTDV&amp;gt;5&amp;lt;/RUTDV&amp;gt;",
    atributo_escapado = "&lt;Persona correo=&quot;x&quot;/&gt;", xml_escapado_en_json = "\\u003cRUTDV\\u003e5\\u003c/RUTDV\\u003e"))

# ---- 1. Cada forma, en un .rds, en texto suelto y en codigo ------------------
for (d in names(FORMAS)) for (n in names(FORMAS[[d]])) {
  s <- FORMAS[[d]][[n]]
  donde <- c(rds = objeto_a(data.frame(id = "1", nota = junta("antes ", s, " despues"))),
             txt = texto_a(junta("linea\n", s)), json = texto_a(junta("{\"id\": \"1009\", ", s, "}"), "json"),
             R = texto_a(junta("# ", s, "\n"), "R"))
  visto <- vapply(donde, ve, logical(1), detector = d)
  caso(sprintf("%s: %s", d, n), all(visto), paste("no lo ve en", paste(names(donde)[!visto], collapse = ", ")))
}

# ---- 2. Cada lugar de un objeto, con los siete detectores --------------------
UNO <- vapply(FORMAS, `[[`, "", 1L)
anidar <- function(x, n) { for (i in seq_len(n)) x <- list(x); x }
LUGARES <- list(
  "valor de una columna"      = function(s) data.frame(a = c("1", s, "2")),
  "nombre de un elemento"     = function(s) setNames(list(1, 2), c("a", s)),
  "nombre de una columna"     = function(s) setNames(data.frame(1, 2), c("a", s)),
  "nombre de una fila"        = function(s) data.frame(a = 1:2, row.names = c("x", s)),
  "valor de un atributo"      = function(s) structure(1:3, fuente = s),
  "nombre de un atributo"     = function(s) { x <- 1; attr(x, s) <- "z"; x },
  "clase"                     = function(s) structure(list(1), class = c(s, "a")),
  "nivel de factor sin uso"   = function(s) factor("a", levels = c("a", s)),
  "dimnames"                  = function(s) matrix(1, 1, 1, dimnames = list(s, "a")),
  "lista de cuarenta niveles" = function(s) anidar(list(a = s), 40L),
  "columna de listas"         = function(s) { d <- data.frame(i = 1:2); d$l <- list("a", data.frame(z = s)); d },
  "medio de un texto largo"   = function(s) junta(strrep("<Id>1009</Id><RUT/>\n", 5000L), s, strrep(" <Id>1009</Id>\n", 5000L)),
  "atributo de un atributo"   = function(s) structure(1, a = structure("x", b = s)))
for (l in names(LUGARES)) {
  visto <- vapply(names(UNO), function(d) ve(objeto_a(LUGARES[[l]](enc2utf8(UNO[[d]]))), d), logical(1))
  caso(junta("lugar: ", l), all(visto), paste("no ve", paste(names(UNO)[!visto], collapse = ", ")))
}
# En el flujo serializado, el largo de una cadena la precede y puede verse como una
# cifra (48 a 57 bytes) o una letra (65 a 90, 97 a 122) pegada al dato.
for (d in names(UNO)) {
  s <- enc2utf8(UNO[[d]])
  largos <- setdiff(c(40:60, 64:66, 75, 89:91, 96:98, 110, 121:123, 300), seq_len(nchar(s, "bytes")))
  visto <- vapply(largos, function(n) ve(objeto_a(junta(s, " ", strrep("y", n - nchar(s, "bytes") - 1L))), d), logical(1))
  caso(junta("al inicio de una cadena de cualquier largo: ", d), all(visto), paste("largos", paste(largos[!visto], collapse = ", ")))
}
NOMBRADOS <- list(columna = data.frame(rut = 17), separador = data.frame(RUT_DV = 5L), lista = list(telefono = 1),
                  vector = c(correo = "x"), tilde = setNames(list("x"), "C\u{00e9}dula"), logico = list(whatsapp = FALSE),
                  atributo = structure(1, rut = 17), hondo = anidar(list(run = list(1)), 20L),
                  matriz = matrix(1:2, 1, dimnames = list(NULL, c("id", "rut"))), factor = data.frame(rut = factor("a")),
                  codificado = setNames(list(1), "correo&nbsp;electronico"))
for (n in names(NOMBRADOS))
  caso(junta("campo con nombre en un objeto: ", n), ve(objeto_a(NOMBRADOS[[n]]), "campo_identificador"))
CABECERAS <- c(coma = "id,RUT\n1,\n", punto_y_coma = "\"id\";\"Tel\u{00e9}fono\"\n1;\n", tabulador = "id\te-mail\n1\t\n",
               marca_de_orden = "\u{feff}correo,id\n,1\n", con_titulo = "# nota\nNomina;;\n\nNombre;Domicilio;x\n",
               separador = "Nombre,Correo electr\u{00f3}nico\nA,\n", retorno = "id,run\r\n1,\r\n")
for (n in names(CABECERAS))
  caso(junta("columna de un csv, aunque este vacia: ", n), ve(texto_a(CABECERAS[[n]], "csv"), "campo_identificador"))
carpeta <- file.path(taller, "nombres"); dir.create(carpeta)
f <- file.path(carpeta, junta("ficha_", C8, guion, digito(C8), ".json")); escribir("{}", f)
caso("un dato en la ruta del archivo", ve(f, "rut_sin_puntos"))

# ---- 3. Lo que no es un dato personal sale limpio ----------------------------
LIMPIOS <- c(
  montos = "$17.654.321 y 1.035.811 pesos", decimal = "0.98387096774193505", boletin = "Boletines 18232-25 y 9404-12",
  fecha = "2026-12-24T23:59:59-03:00, 24-12-2026, 24/12/2026", ley = "Ley N\u{00b0} 21.796", ruta = "Ruta 5 Sur, $1.035.811",
  resolucion = "resoluci\u{00f3}n 1234567-2026", identificador = "Id 987654321, folio 20261224",
  numero_largo = "el guarismo \"166951281\" por \"189695752\"", fruto = "fruto de 2.098.391 aportes", disfrute = "disfrute 17654321",
  arroba = "3 kg @ 2 y @maria.perez", rango_de_montos = "entre 1.500.000 - 2.000.000 pesos",
  rango_pegado = junta("de 1.500.000", guion, "2.000.000"), digito_que_no_calza = junta("expediente ", C8, guion, OTRO),
  bip = junta("c\u{00f3}digo BIP N\u{00b0} ", C8, guion, digito(C8)), monto_con_guion = "$17.654.321 - 5 cuotas",
  cedula_y_monto = "notificaci\u{00f3}n por c\u{00e9}dula, multa de $2.098.391", telefonia = "telefon\u{00ed}a m\u{00f3}vil: 87.293.704",
  movil_y_monto = "trimestre m\u{00f3}vil, por M$87.293.704", movil_y_anios = "red m\u{00f3}vil 2024-2026", movil_y_fecha = "red m\u{00f3}vil, 2024-10-15",
  otra_palabra = "Fono Infancia atendi\u{00f3} 87293704 casos", monto_56 = junta("$56", MOVIL, " y $ 56", MOVIL), miles_56 = "56.987.654.321 pesos",
  tildes = "\u{00d1}u\u{00f1}oa \u{2014} \u{00ab}\u{00c1}ngel\u{00bb}", enlace = "https://www.camara.cl/v.aspx?prmID=17654321&t=2",
  xml_vacio = "<RUT/><RUTDV></RUTDV><Correo > \n </Correo><Id>5</Id>", xml_nulo = "<RUT xsi:nil=\"true\"/><Id>17654321</Id>",
  xml_hijo_vacio = "<RUT><Numero/></RUT><Id>5</Id>", xml_atributo_vacio = "<Persona rut=\"\" id=\"5\"/><Direccion Valor=\"\"/>",
  xml_escapado_vacio = "&lt;RUT/&gt;&lt;RUTDV&gt;&lt;/RUTDV&gt;&lt;Id&gt;5&lt;/Id&gt;",
  json_vacio = "{\"rut\": null, \"telefono\": \"\", \"correo\": [], \"run\": {}, \"fono\": \" \"}", palabra = "por correo electr\u{00f3}nico, art\u{00ed}culo 12")
for (n in names(LIMPIOS)) {
  f <- c(objeto_a(data.frame(a = LIMPIOS[[n]])), texto_a(junta("[", LIMPIOS[[n]], "]")))
  caso(junta("limpio: ", n), identical(barrer_contenido(f)$estado, c("limpio", "limpio")), paste(en_que(f), collapse = " | "))
}
OBJETOS <- list("campos vacios" = data.frame(rut = NA, correo = "", telefono = " "), "NULL" = NULL, "lista vacia" = list(),
                "columna sin filas" = data.frame(rut = character(0)), "numeros" = c(166951281, 1e15, NA, Inf),
                "factor sin valor" = data.frame(rut = factor(c("", NA))), "lista sin valor" = list(run = list(list(NA), "")),
                "fechas" = list(as.POSIXlt("2026-12-24", tz = "UTC"), Sys.Date()), "dos cadenas vecinas" = c("la c\u{00e9}dula", C8),
                "miles de decimales" = seq(0.1, 1000, by = 0.013), "secuencia compacta" = 1:100000)
for (n in names(OBJETOS)) { f <- objeto_a(OBJETOS[[n]]); caso(junta("limpio: ", n), identical(barrer_contenido(f)$estado, "limpio"), en_que(f)) }
f <- c(texto_a("", "json"), file.path(taller, ".gitkeep")); invisible(file.create(f[2])); b <- barrer_contenido(f)
caso("limpio: un archivo de 0 bytes, con volumen 0", all(b$estado == "limpio") && all(b$bytes_disco == 0) && all(b$bytes_barridos == 0))

# ---- 3b. Lo que encontro el panel de P-105 -----------------------------------
# Cada texto de esta lista engano alguna vez al modulo. No se quita ninguno.
muchos <- function(n) junta("<Direccion>\n", strrep("<Linea/>\n", n), "<Calle>Los Robles</Calle>\n</Direccion>")
PANEL <- list(
  list("telefono", "etiqueta tras un salto escapado de json", junta("{\"t\":\"Contacto\\nFono: ", FIJO, "\"}"), "json"),
  list("rut_etiquetado", "etiqueta tras un tabulador escapado de json", junta("{\"t\":\"Firma\\tRUT ", C8, "\"}"), "json"),
  list("rut_etiquetado", "cedula tras retorno y salto escapados", junta("{\"t\":\"Firma\\r\\nC\u{00e9}dula ", C8, "\"}"), "json"),
  list("telefono", "json dentro de json, con salto", junta("{\"t\":\"{\\\"a\\\":\\\"x\\\\nFono: ", FIJO, "\\\"}\"}"), "json"),
  list("correo", "json dentro de json, con la arroba escapada", junta("{\"t\":\"{\\\"a\\\":\\\"rosa\\\\u0040", "correo.cl\\\"}\"}"), "json"),
  list("telefono", "grupos con punto y guion", junta("Fono: 32.", "265", guion, "4321"), "txt"),
  list("telefono", "grupos de a dos con punto", junta("Fono: 32.", "265.43.21"), "txt"),
  list("telefono", "celular con grupos desiguales", junta("Cel. 9.", "876.54.321"), "txt"),
  list("telefono", "parentesis y guion con espacios, con pais", junta("+56 (2) - ", "2345 6789"), "txt"),
  list("telefono", "parentesis y guion con espacios, con etiqueta", junta("Fono: (32) - ", "265 4321"), "txt"),
  list("telefono", "etiqueta, pais sin signo y region", junta("Fono: 56 32 ", "2654321"), "txt"),
  list("telefono", "guion bajo despues de la etiqueta", junta("fono_", MOVIL), "txt"),
  list("telefono", "signo mas escapado", junta("\\u002b56 32 ", "2654321"), "txt"),
  list("campo_identificador", "atributo despues de otro con un angulo escapado", "<P cargo=\"A &gt; B\" direccion=\"Los Robles 1\"/>", "txt"),
  list("campo_identificador", "atributo despues de otro con un angulo literal", "<P cargo=\"A > B\" direccion=\"Los Robles 1\"/>", "txt"),
  list("campo_identificador", "atributo despues de otro que abre un angulo", "<P cargo=\"&lt;b&gt; 5\" direccion=\"Los Robles 1\"/>", "txt"),
  list("campo_identificador", "valor que empieza con comillas escapadas", "<P direccion=\"&quot;Villa&quot; 1\"/>", "txt"),
  list("campo_identificador", "Valor que empieza con comillas escapadas", "<Direccion Valor=\"&quot;Villa&quot; 1\"/>", "txt"),
  list("campo_identificador", "valor de json que empieza con comillas escapadas", "{\"direccion\": \"&quot;Villa&quot; 1\"}", "json"),
  list("campo_identificador", "valor que empieza con la otra comilla", "<P direccion=\"'Villa' 1\"/>", "txt"),
  list("rut_con_puntos", "RUT despues de una frase que termina en BIP", junta("Inscrito en el BIP. ", puntos(C8), guion, digito(C8)), "txt"),
  list("rut_sin_puntos", "RUT despues de BIP y una coma", junta("Sin c\u{00f3}digo BIP, ", C8, guion, digito(C8)), "txt"),
  list("campo_identificador", "hijo con dato tras 25 vacios", muchos(25L), "txt"),
  list("campo_identificador", "hijo con dato tras 60 vacios", muchos(60L), "txt"),
  list("campo_identificador", "cabecera de csv con una entidad", "n,Direccion&nbsp;particular\n1,x", "csv"),
  list("campo_identificador", "elemento que empieza con tilde", "<\u{00d3}rgano direccion=\"Los Robles 1\"/>", "txt"),
  list("campo_identificador", "valor entre angulos escapados", "<Direccion>&lt;Los Robles 1&gt;</Direccion>", "txt"),
  list("rut_etiquetado", "C.I. pegada a su N", junta("C.I.N.\u{00b0} ", C8), "txt"),
  list("rut_etiquetado", "etiqueta despues de una marca de orden de bytes", junta("dice\u{feff}RUT ", C8), "txt"),
  list("campo_identificador", "xml escapado con comillas dentro del valor", "&lt;D direccion=\"&amp;quot;Villa&amp;quot; 1\"/&gt;", "txt"),
  list("campo_identificador", "clave de json con dos puntos adentro", "{\"Tel\u{00e9}fono:\": 5}", "json"),
  list("limpio", "decimal que empieza con 0,0056", junta("{\"tasa\": 0.0056", "17654321}"), "json"),
  list("limpio", "sigla S.A.C.I.", "Falabella S.A.C.I. por 1.035.811 acciones", "txt"),
  list("limpio", "sigla C.I.F sin punto final", "valor C.I.F 1.234.567 dolares", "txt"),
  list("limpio", "BIP tras un salto escapado", junta("{\"t\":\"Proyecto\\nBIP ", puntos(C8), guion, digito(C8), "\"}"), "json"),
  # Segunda ronda. write.csv() duplica las comillas: la direccion sigue adentro.
  list("campo_identificador", "xml con Valor dentro de un csv", "id,x\n1,\"<D><Direccion Valor=\"\"Los Robles 1\"\"/></D>\"", "csv"),
  list("campo_identificador", "atributo tras un angulo dentro de un csv", "id,x\n1,\"<D a=\"\"b > c\"\" direccion=\"\"Los Robles 1\"\"/>\"", "csv"),
  list("campo_identificador", "json dentro de un csv", "id,x\n1,\"{\"\"direccion\"\":\"\"Los Robles 1\"\"}\"", "csv"),
  list("campo_identificador", "json dentro de json dentro de un csv", "id,x\n1,\"{\"\"a\"\":\"\"{\\\"\"direccion\\\"\":\\\"\"Los Robles\\\"\"}\"\"}\"", "csv"),
  list("limpio", "campos vacios de un xml y un json dentro de un csv", "id,x,y\n1,\"<D a=\"\"b\"\" direccion=\"\"\"\"/>\",\"{\"\"direccion\"\":\"\"\"\",\"\"rut\"\":null}\"", "csv"),
  list("telefono", "celda despues de un cero en un csv", junta("id,votos,contacto\n7,0,56", MOVIL), "csv"),
  list("telefono", "celda despues de un cero en un json compacto", junta("[1,0,0056", MOVIL, "]"), "json"),
  list("limpio", "decimal con coma en un texto", junta("tasa de 0,56", MOVIL, " puntos"), "txt"),
  list("campo_identificador", "json dentro de json, valor que empieza con comillas", "{\"x\":\"{\\\"direccion\\\":\\\"\\\\\\\"Villa\\\\\\\" 1\\\"}\"}", "json"),
  list("correo", "ampersand escapado con su numero", junta("rosa&#38;#64;", "correo.cl"), "txt"),
  list("correo", "parte local que termina en una letra con tilde", junta("jos\u{00e9}", "@", "correo.cl"), "txt"),
  list("limpio", "palabra suelta dentro de una celda entre comillas", "boletin,titulo\n18232-25,\"Avisos por carta, correo, o medios\"", "csv"),
  list("limpio", "palabra suelta en un csv con punto y coma", "boletin;titulo\n18232-25;Avisos por carta, correo, o medios", "csv"),
  list("limpio", "cuenta entre comillas tipograficas", "La cuenta \u{201c}@maria.perez\u{201d} y \u{00bf}@maria.perez?", "txt"),
  list("limpio", "cuenta entre rayas", junta("La cuenta \u{2014}@maria.perez\u{2014} y ", guion, arroba, "maria.perez"), "txt"),
  list("correo", "parte local que termina en guion", junta("ana-", arroba, "x.cl"), "txt"),
  list("limpio", "imagen de doble resolucion", junta("https://www.camara.cl/img/logo", arroba, "2x.png"), "txt"),
  list("limpio", "rangos con miles tras una etiqueta", "m\u{00f3}vil: 5.000 - 9.000 pesos; m\u{00f3}vil 1.500-2.500", "txt"),
  list("telefono", "ocho cifras en dos grupos que podrian ser anios lejanos", junta("Fono: ", "2034 ", "2078"), "txt"),
  list("limpio", "anios, meses y decimales tras una etiqueta", "Trimestre m\u{00f3}vil 2024 2025, m\u{00f3}vil (10-2026 - 12-2026), m\u{00f3}vil 8.5 8.7 8.9 9.1", "txt"),
  list("limpio", "BIP con dos puntos y numero", junta("c\u{00f3}digo BIP: N\u{00b0} ", puntos(C8), guion, digito(C8)), "txt"),
  list("limpio", "lista de codigos BIP", junta("c\u{00f3}digos BIP N\u{00b0}s ", puntos(C8), guion, digito(C8), ", ", puntos(C7), guion, "1 y ", puntos(C8), guion, "2"), "txt"),
  list("limpio", "BIP en un json", junta("{\"codigo_bip\":\"", puntos(C8), guion, digito(C8), "\"}"), "json"),
  list("limpio", "BIP en un xml", junta("<CodigoBIP>", puntos(C8), guion, digito(C8), "</CodigoBIP>"), "txt"),
  list("rut_con_puntos", "RUT despues de un solo codigo BIP y una coma", junta("BIP ", puntos(C7), guion, "1, ", puntos(C8), guion, digito(C8)), "txt"),
  list("limpio", "monto menos un porcentaje o millones", "12.345.678 - 5% y 1.500.000 - 2 millones o 1.500.000 - 2,5 millones", "txt"),
  list("rut_con_puntos", "RUT seguido de otra celda y de un nombre", junta(puntos(C8), guion, digito(C8), ",7\n", puntos(C8), guion, digito(C8), " Milton"), "csv"),
  list("campo_identificador", "atributo tras un angulo, con una comilla suelta antes", "<L><N>medida=\"</N><P cargo=\"Jefe > Sub\" direccion=\"Los Robles 1\"/></L>", "txt"),
  list("campo_identificador", "xml escapado dentro de un atributo", "<T nota=\"&lt;D a=&quot;b &gt; c&quot; direccion=&quot;Los Robles 1&quot;/&gt;\" b=\"\"/>", "txt"),
  list("limpio", "xml escapado y vacio dentro de un atributo", "<T nota=\"&lt;D a='b' direccion=''/&gt;\" b=\"\"/>", "txt"),
  list("campo_identificador", "csv dentro de un json", "{\"t\": \"id,x\\n1,\\\"{\\\"\\\"direccion\\\"\\\":\\\"\\\"Los Robles\\\"\\\"}\\\"\"}", "json"),
  list("campo_identificador", "csv dentro de un xml", "<T>1,&quot;{&quot;&quot;direccion&quot;&quot;:&quot;&quot;Los Robles&quot;&quot;}&quot;</T>", "txt"),
  list("campo_identificador", "csv dentro de un csv", "id,x\n1,\"1,\"\"{\"\"\"\"direccion\"\"\"\":\"\"\"\"Los Robles\"\"\"\"}\"\"\"", "csv"),
  list("limpio", "xml y json con valores en blanco dentro de un csv", "id,x,y\n1,\"<D a=\"\"b\"\" direccion=\"\" \"\" rut=\"\"  \"\"/>\",\"{\"\"rut\"\": \"\" \"\"}\"", "csv"),
  list("campo_identificador", "valor que empieza con un angulo", "<D a=\"b\" direccion=\" > norte\"/>", "txt"),
  list("limpio", "json vacio dentro de un csv", "id,x\n1,\"{\"\"t\"\": \"\"<D a=\\\"\"b\\\"\" direccion=\\\"\"\\\"\" rut=\\\"\"\\\"\"/>\"\"}\"", "csv"),
  list("limpio", "BIP en un json dentro de un xml", junta("<T>{&quot;a&quot;: &quot;c\u{00f3}digo BIP \\&quot;", puntos(C8), guion, digito(C8), "\\&quot;&quot;}</T>"), "txt"),
  list("rut_sin_puntos", "RUT seguido de un punto y un anio", junta(C8, guion, digito(C8), ".2026.json"), "txt"),
  list("rut_con_puntos", "RUT con puntos seguido de un punto y un anio", junta(puntos(C8), guion, digito(C8), ".2026"), "txt"),
  list("campo_identificador", "columna repetida que deja un cruce de R", "id,rut.x\n1,2", "csv"),
  list("limpio", "dos cifras con miles tras una etiqueta", "red m\u{00f3}vil: 1.035 2.026", "txt"))
for (p in PANEL) {
  f <- c(texto_a(p[[3]], p[[4]]), if (p[[4]] != "csv") objeto_a(list(a = p[[3]])))
  caso(sprintf("panel, %s: %s", p[[1]], p[[2]]),
       if (p[[1]] == "limpio") all(barrer_contenido(f)$estado == "limpio") else all(vapply(f, ve, logical(1), detector = p[[1]])),
       paste(vapply(f, en_que, ""), collapse = " | "))
}

# Tercera ronda y revision de su correccion. Varias de estas formas las habia perdido una
# reparacion que callo un falso positivo quitando una lectura: por eso van con sus vecinas.
nombres <- function(cabecera, fila = "7,Ana") junta(cabecera, "\n", fila)
TERCERA <- list(
  list("rut_etiquetado", "etiqueta C.i.", junta("C.i. N\u{00b0} ", C8), "txt"),
  list("rut_etiquetado", "etiqueta c.I.", junta("c.I.: ", puntos(C8)), "json"),
  list("rut_etiquetado", "etiqueta C. I. con espacio", junta("C. I. ", C8), "txt"),
  list("rut_etiquetado", "etiqueta c. i. con espacio y su numero", junta("c. i. N\u{00b0} ", puntos(C8)), "txt"),
  list("rut_etiquetado", "etiqueta C. i. con espacio y su numero", junta("C. i. ", C8), "txt"),
  list("limpio", "inciso c. I.", junta("letra c. I. Municipalidad, ", "1.500.000", " pesos"), "txt"),
  list("campo_identificador", "cabecera de comas con un punto y coma en un nombre", nombres("Nombre (a; b), Direcci\u{00f3}n, Fecha", "Ana, Los Robles 1, 2026"), "csv"),
  list("campo_identificador", "cabecera de comas con un punto y coma al final", nombres("id, direccion, notas (separadas por ;)", "1, Los Robles 1, a"), "csv"),
  list("campo_identificador", "cabecera de comas con un tabulador al final", nombres("id, rut, notas\t", "1, 2, a"), "csv"),
  list("campo_identificador", "cabecera de comas con una entidad", nombres("id, rut, regi&oacute;n", "1, 2, V"), "csv"),
  list("campo_identificador", "cabecera de comas con un ampersand escapado", nombres("Nombre &amp; apellido, Domicilio, Fecha", "Ana, Los Robles 1, 2026"), "csv"),
  list("campo_identificador", "cabecera de comas con una entidad en cada linea", nombres("id, rut, regi&oacute;n", "1, 2, Valpara&iacute;so, centro"), "csv"),
  list("campo_identificador", "cabecera de comas con punto y coma en todas las filas", nombres("id, rut, notas (a; b)", "1, 2, x; y\n2, 3, x, z; w"), "csv"),
  list("campo_identificador", "cabecera de comas con distintos puntos y comas por fila", nombres("id, rut, notas (a; b)", "1, 2, x; y; z\n2, 3, a, b; c"), "csv"),
  list("campo_identificador", "nombre partido por un salto de linea dentro de su celda", "id,\"Correo \nelectr\u{00f3}nico\"\n1,x", "csv"),
  list("campo_identificador", "nombre partido por un retorno y un salto dentro de su celda", "id,\"Correo\r\nelectr\u{00f3}nico\"\r\n1,x", "csv"),
  list("campo_identificador", "nombre partido, tras un titulo con pulgadas", "Tubos 2\"\nid,\"Tel\u{00e9}fono \nm\u{00f3}vil\"\n1,x", "csv"),
  list("limpio", "titulo entre comillas tras la marca de orden de bytes", "\u{feff}\"Avisos por carta, correo, u otros\"\nid,n\n1,2", "csv"),
  list("campo_identificador", "cabecera de punto y coma", nombres("id;nombre, apellido;domicilio", "1;Soto, Ana;Los Robles 1"), "csv"),
  list("campo_identificador", "cabecera entre dos comillas sueltas", "Tubos de 5\" y otros\nnombre,domicilio\nAna,Los Robles 1\nTubo 6\",\n", "csv"),
  list("campo_identificador", "cabecera tras un titulo con pulgadas", "Tubos de 2\"\nid,medida,direccion\n1,2\",Los Robles 1", "csv"),
  list("campo_identificador", "cabecera tras una nota con pulgadas", "# medidas en 2\"\nid,medida,direccion\n1,2\",Los Robles 1", "csv"),
  list("limpio", "palabra suelta en una celda entre comillas tras un espacio", "boletin, titulo\n18232-25, \"Avisos por carta, correo, o medios\"", "csv"),
  list("limpio", "palabra suelta en varias filas con punto y coma", "boletin;titulo\n18232-25;Avisos por carta, correo, o medios\n18233-25;Otro", "csv"),
  list("correo", "arroba entre tabuladores escapados", junta("{\"a\":\"rosa\\t", arroba, "\\tcorreo.cl\"}"), "json"),
  list("rut_con_puntos", "guion entre tabuladores escapados", junta("{\"a\":\"", puntos(C8), "\\t", guion, "\\t", digito(C8), "\"}"), "json"),
  list("telefono", "telefono tras un salto escapado", junta("{\"a\":\"Datos:\\nTel\u{00e9}fono: ", MOVIL, "\"}"), "json"),
  list("rut_etiquetado", "etiqueta tras una barra", junta("carpeta\\rut ", C8), "txt"),
  list("telefono", "etiqueta tel tras una barra", junta("carpeta\\tel ", MOVIL), "txt"),
  list("rut_etiquetado", "rol unico tras una barra", junta("carpeta\\rol \u{00fa}nico nacional ", C8), "txt"),
  list("limpio", "monto al final de una linea y una vineta en la siguiente", junta("{\"a\":\"Presupuesto: 27.220.000\\n", guion, " 9 cupos\"}"), "json"),
  list("limpio", "dos numeros en lineas distintas", junta("{\"a\":\"trimestre m\u{00f3}vil 2025\\n8427", guion, "10\"}"), "json"),
  list("limpio", "cuenta tras un salto escapado", junta("{\"a\":\"S\u{00ed}gueme:\\n", arroba, "maria.perez\"}"), "json"),
  list("limpio", "cuenta tras un retorno y un tabulador escapados", junta("{\"a\":\"En redes\\r\\n\\t", arroba, "maria.perez\"}"), "json"),
  list("limpio", "decimales de tres cifras enteras", "promedio m\u{00f3}vil: 101.2 102.3 103.1; m\u{00f3}vil 101.25 102.31; m\u{00f3}vil 99.55 101.2", "txt"),
  list("limpio", "decimales de tres cifras al final de una frase", "trimestre m\u{00f3}vil 101.25 102.31.", "txt"),
  list("telefono", "dos grupos con punto de dos cifras", junta("Fono: 98.76 ", "54.32"), "txt"),
  list("limpio", "meses y anio", "trimestre m\u{00f3}vil 10-12 2025, m\u{00f3}vil 2025 10-12, m\u{00f3}vil 10 - 12 (2025)", "txt"),
  list("limpio", "fecha con espacios", "trimestre m\u{00f3}vil 24 12 2026", "txt"),
  list("limpio", "anios cercanos de distinta decada", "m\u{00f3}vil 2019 2020 2021, celular 2018 2022", "txt"),
  list("limpio", "monto menos una cantidad con decimales", junta("1.500.000 - 3.5 millones, 1.500.000", guion, "2,5 millones y un total de ", puntos(C8), " -5,3%"), "txt"),
  list("rut_con_puntos", "RUT seguido de una celda en millones", junta("nombre,doc,monto\nAna,", puntos(C8), guion, digito(C8), ",5 millones"), "csv"),
  list("rut_sin_puntos", "RUT sin puntos seguido de una celda en millones", junta("nombre,doc,monto\nAna,", C8, guion, digito(C8), ",5 millones"), "csv"),
  list("rut_con_puntos", "RUT seguido de un nombre que empieza con Mil", junta(puntos(C8), guion, digito(C8), " Mil Sabores SpA"), "txt"),
  list("telefono", "codigo de pais seguido de algo parecido a una fecha", junta("0056 ", "22 10 2034"), "txt"),
  list("rut_con_puntos", "RUT seguido de una celda con decimales", junta(puntos(C8), guion, digito(C8), ",3%"), "csv"),
  list("telefono", "telefono de region con separadores", junta("Fono: 32.265", guion, "4321"), "txt"),
  list("telefono", "telefono en cuatro grupos", junta("Fono: 22 ", "34 56 78"), "txt"))
for (p in TERCERA) {
  f <- c(texto_a(p[[3]], p[[4]]), if (p[[4]] != "csv") objeto_a(list(a = p[[3]])))
  caso(sprintf("tercera, %s: %s", p[[1]], p[[2]]),
       if (p[[1]] == "limpio") all(barrer_contenido(f)$estado == "limpio") else all(vapply(f, ve, logical(1), detector = p[[1]])),
       paste(vapply(f, en_que, ""), collapse = " | "))
}

hijos <- function(hijo, n) junta("<Direccion>\n", strrep(junta(hijo, "\n"), n), "</Direccion>")
calle <- "Los Robles 1"; por_filas <- data.frame(id = 1:2, direccion = factor(c(calle, NA)))
PANEL_OBJETOS <- list(
  "campo vacio con el dato en su atributo Valor" = list(Direccion = structure(list(), Valor = calle)),
  "rut vacio con el cuerpo en su atributo value" = list(RUT = structure(list(), value = C8)),
  "campo NA con el dato en su atributo Valor" = list(Direccion = structure(NA_character_, Valor = calle)),
  "hijo de un campo con el dato en su atributo Valor" = list(Direccion = list(Calle = structure(list(), Valor = calle))),
  "fila filtrada, con el dato en un nivel sin uso" = por_filas[2, ],
  "columna sin filas, con el dato en un nivel" = data.frame(rut = factor(C8))[0, , drop = FALSE],
  "nombre con la marca de orden de bytes" = stats::setNames(list(12345), "\u{feff}rut"))
en_filas <- function(columna) { d <- data.frame(row.names = c("nombre", "direccion")); d$dato <- columna; d }
PANEL_OBJETOS <- c(PANEL_OBJETOS, list(
  "atributo tras un angulo, con una comilla suelta en otra cadena" =
    c("Ver <a href=\"http://www.camara.cl/ver", "<P cargo=\"Jefe > Sub\" direccion=\"Los Robles 1\"/>"),
  "fila con el dato en la segunda columna de una matriz" = en_filas(matrix(c(NA, NA, NA, 5), 2L)),
  "fila con el dato en una tabla dentro de la tabla" = en_filas(data.frame(a = c("x", calle), b = NA)),
  "fila con el dato en una columna de listas" = en_filas(I(list("x", list(calle))))))
for (n in names(PANEL_OBJETOS)) { f <- objeto_a(PANEL_OBJETOS[[n]]); caso(junta("panel, campo_identificador: ", n), ve(f, "campo_identificador"), en_que(f)) }
f <- texto_a(junta("{\"a\": \"rosa\\u0026#64;", "correo.cl\"}"), "json"); caso("panel, correo: ampersand escapado antes de una entidad", ve(f, "correo"), en_que(f))
# Una columna de numeros pasada a texto lleva en el archivo los numeros originales, y sus
# bytes pueden parecer un correo. Este numero esta elegido para eso.
raro <- data.frame(id = 1:2, monto = c(readBin(charToRaw(junta("ana", arroba, "x.cl")), "double", 1L, endian = "big"), 1.5))
raro$monto <- as.character(raro$monto); f <- objeto_a(raro)
con <- gzfile(f, "rb"); lleva <- length(grepRaw("deferred_string", readBin(con, "raw", 1e5), fixed = TRUE)) > 0L; close(con)
caso("panel, limpio: numeros pasados a texto, cuyos bytes parecen un correo", lleva && identical(barrer_contenido(f)$estado, "limpio"), en_que(f))
raro$nota <- junta("ana", arroba, "x.cl"); f <- objeto_a(raro); caso("panel, correo: y el mismo correo en otra columna se ve", ve(f, "correo"), en_que(f))
PANEL_VACIOS <- c(objeto_a(en_filas(data.frame(a = c("x", NA)))), objeto_a(list(rut = "\u{202f}")), objeto_a(list(RUT = structure(list(), nil = "true"), Direccion = structure(list(), Valor = " "))),
                  objeto_a(data.frame(id = 1:2, direccion = factor(c("", NA)))),
                  texto_a(hijos("<A></A>", 30L), "txt"), texto_a(hijos("<A/>", 60L), "txt"))
caso("panel, limpio: campos vacios con atributos, niveles vacios o muchos hijos vacios",
     all(barrer_contenido(PANEL_VACIOS)$estado == "limpio"), paste(vapply(PANEL_VACIOS, en_que, ""), collapse = " | "))
u <- "tel\u{00e9}fono"; f <- objeto_a(list(u, iconv(u, "UTF-8", "latin1")))
caso("panel, ilegible: una cadena latin1 junto a la misma en UTF-8", identical(barrer_contenido(f)$motivo, "utf8_invalido"), en_que(f))
# 40 mil nombres identificadores en un vector: con un recorrido cuadratico son minutos.
f <- c(objeto_a(stats::setNames(rep(c("", "x"), 20000L), rep(c("rut", "nombre"), 20000L))),
       objeto_a(matrix("", 20000L, 2L, dimnames = list(rep("rut", 20000L), NULL))))
tarda <- system.time(b <- barrer_contenido(f))[["elapsed"]]
caso("panel, tiempo: miles de nombres identificadores no cuestan el cuadrado", all(b$estado == "limpio") && tarda < 20, sprintf("%.0f s", tarda))

# Un campo dentro de otro, miles de veces: mirar todo lo de adentro desde cada uno cuesta el
# cuadrado. Pasado el tope de niveles cuenta como valor, igual que en un XML sin cierre.
# Mil quinientos y no mas: en una maquina lenta, cuatro mil rozaban el limite de tiempo. Lo que
# delata la falta del tope es el estado (saldria limpio); el tiempo es una segunda senal.
hondo <- list(rut = NULL); for (i in 1:1500) hondo <- list(rut = hondo)
f <- objeto_a(hondo); tarda <- system.time(b <- barrer_contenido(f))[["elapsed"]]
caso("panel, tiempo: mil quinientos campos uno dentro de otro", b$estado == "hallazgos" && tarda < 20, sprintf("%s, %.0f s", b$estado, tarda))
f <- texto_a(junta(strrep("\\", 200000L), "u0041 \"rut\": 1"), "json"); tarda <- system.time(b <- barrer_contenido(f))[["elapsed"]]
caso("tiempo: una fila larga de barras invertidas no cuesta el cuadrado", b$estado == "hallazgos" && tarda < 10, sprintf("%.0f s", tarda))

# ---- 4. Lo que no se puede mirar es ilegible, con el dato adentro ------------
s <- UNO[["correo"]]; texto <- charToRaw(junta("{\"a\":\"", s, "\"}"))
sano <- readBin(objeto_a(list(a = s, b = "otro")), "raw", 1e6); n <- length(sano)
cambiar <- function(bytes, i, con) { bytes[i] <- xor(bytes[i], as.raw(con)); bytes }
con_nombre <- c(sano[1:3], as.raw(8L), sano[5:10], charToRaw(s), as.raw(0L), sano[-(1:10)])
xdr <- function(o) serialize(o, NULL, xdr = TRUE)
entorno <- new.env(); assign("a", s, entorno)
roto <- rawToChar(as.raw(c(0x61, 0xff))); latin <- rawToChar(as.raw(c(0x61, 0xf1))); Encoding(latin) <- "latin1"
sin_extension <- file.path(taller, "suelto"); writeBin(texto, sin_extension)
una_carpeta <- ruta_nueva("json"); dir.create(una_carpeta)
enlace <- ruta_nueva("txt"); invisible(file.symlink(texto_a("sano"), enlace))
enlace_roto <- ruta_nueva("txt"); invisible(file.symlink(file.path(taller, "no_hay"), enlace_roto))
cerrado <- texto_a(s); Sys.chmod(cerrado, "000")
con_raw <- data.frame(i = 1); con_raw$r <- list(charToRaw(s))

ILEGIBLES <- list(
  list("no existe", file.path(taller, "no_hay.rds"), "no_existe"), list("ruta vacia", "", "no_existe"), list("ruta NA", NA_character_, "no_existe"),
  list("carpeta", una_carpeta, "no_es_archivo"), list("enlace", enlace, "enlace"), list("enlace roto", enlace_roto, "enlace"),
  list("xml", bytes_a(texto, "xml"), "formato_no_admitido"), list("sin extension", sin_extension, "formato_no_admitido"),
  list("rds vacio", bytes_a(raw(0), "rds"), "compresion_no_admitida"), list("rds que es texto", bytes_a(texto, "rds"), "compresion_no_admitida"),
  list("rds sin comprimir", objeto_a(s, compress = FALSE), "compresion_no_admitida"), list("rds en xz", objeto_a(s, compress = "xz"), "compresion_no_admitida"),
  list("rds en bzip2", objeto_a(s, compress = "bzip2"), "compresion_no_admitida"), list("nombre en la cabecera del gzip", bytes_a(con_nombre, "rds"), "compresion_no_admitida"),
  list("gzip sin su ultimo byte", bytes_a(sano[-n], "rds"), "descompresion_incompleta"), list("gzip truncado a la mitad", bytes_a(sano[seq_len(n %/% 2L)], "rds"), "descompresion_incompleta"),
  list("control del gzip alterado", bytes_a(cambiar(sano, n - 6L, 1L), "rds"), "descompresion_incompleta"), list("largo del gzip alterado", bytes_a(cambiar(sano, n, 1L), "rds"), "descompresion_incompleta"),
  list("texto detras del gzip", bytes_a(c(sano, charToRaw(s)), "rds"), "descompresion_incompleta"),
  list("texto detras del gzip y el control repetido", bytes_a(c(sano, charToRaw(s), sano[n - 7:0]), "rds"), "descompresion_incompleta"),
  list("otro miembro detras", bytes_a(c(sano, comprimir(charToRaw(s))), "rds"), "descompresion_incompleta"),
  list("un miembro vacio delante", bytes_a(c(comprimir(raw(0)), sano), "rds"), "descompresion_incompleta"),
  list("dos miembros vacios delante", bytes_a(c(comprimir(raw(0)), comprimir(raw(0)), sano), "rds"), "descompresion_incompleta"),
  list("un miembro vacio delante de otro con nombre", bytes_a(c(comprimir(raw(0)), con_nombre), "rds"), "descompresion_incompleta"),
  list("serializacion ascii", objeto_a(s, ascii = TRUE), "serializacion_no_admitida"), list("gzip que no es un rds", bytes_a(comprimir(texto), "rds"), "serializacion_no_admitida"),
  list("serializacion cortada", bytes_a(comprimir(utils::head(xdr(list(s, "b")), -9L)), "rds"), "no_deserializa"),
  list("bytes despues del objeto", bytes_a(comprimir(c(xdr("a"), charToRaw(s))), "rds"), "volumen_no_cuadra"),
  list("entorno", objeto_a(entorno), "tipo_no_admitido"), list("entorno en un atributo", objeto_a(structure(1, e = entorno)), "tipo_no_admitido"),
  list("entorno en una lista honda", objeto_a(anidar(entorno, 30L)), "tipo_no_admitido"), list("raw en una columna", objeto_a(con_raw), "tipo_no_admitido"),
  list("funcion", objeto_a(eval(parse(text = "function(x) 1", keep.source = FALSE))), "tipo_no_admitido"), list("formula", objeto_a(y ~ x), "tipo_no_admitido"),
  list("simbolo", objeto_a(as.name("a")), "tipo_no_admitido"), list("complejo", objeto_a(1i), "tipo_no_admitido"),
  list("UTF-8 invalido en un valor", objeto_a(list(roto)), "utf8_invalido"), list("UTF-8 invalido en un nombre", objeto_a(setNames(list(1), roto)), "utf8_invalido"),
  list("UTF-8 invalido en un nivel", objeto_a(structure(1L, levels = roto, class = "factor")), "utf8_invalido"), list("latin1", objeto_a(latin), "utf8_invalido"),
  list("json con UTF-8 invalido", bytes_a(c(texto, as.raw(0xff)), "json"), "utf8_invalido"), list("csv en latin1", bytes_a(as.raw(c(0x61, 0xf1, 0x0a)), "csv"), "utf8_invalido"),
  list("byte nulo al inicio", bytes_a(c(as.raw(0), texto), "json"), "byte_nulo"), list("byte nulo al final", bytes_a(c(texto, as.raw(0)), "csv"), "byte_nulo"),
  list("texto en UTF-16", bytes_a(as.vector(rbind(texto, as.raw(0))), "txt"), "byte_nulo"))
b <- barrer_contenido(vapply(ILEGIBLES, `[[`, "", 2L))
for (i in seq_along(ILEGIBLES))
  caso(sprintf("ilegible (%s): %s", ILEGIBLES[[i]][[3]], ILEGIBLES[[i]][[1]]),
       identical(b$estado[i], "ilegible") && identical(b$motivo[i], ILEGIBLES[[i]][[3]]), paste(b$estado[i], b$motivo[i]))
# Un administrador lee lo que sea; el caso cuenta igual, para que el total no cambie.
caso("ilegible (no_abre): sin permiso de lectura",
     file.access(cerrado, 4L) == 0L || identical(barrer_contenido(cerrado)$motivo, "no_abre"))
Sys.chmod(cerrado, "600")

# ---- 5. El invariante: limpio es una conclusion ------------------------------
COLUMNAS <- c("archivo", "estado", "motivo", "detectores", "coincidencias", "bytes_disco", "bytes_contenido", "bytes_barridos")
MEDIO <- strrep("relleno sin nada\n", 2000L)
mezcla <- c(texto_a("sano"), objeto_a(data.frame(a = "x")), texto_a(s), objeto_a(s), b$archivo[c(1, 7, 17)])
foto <- function() list(list.files(taller, all.files = TRUE), tools::md5sum(mezcla[1:4]))
antes <- foto(); avisos <- 0L
impreso <- utils::capture.output(m <- withCallingHandlers(barrer_contenido(mezcla), warning = function(w) { avisos <<- avisos + 1L; invokeRestart("muffleWarning") }))
despues <- foto(); leido <- m$estado != "ilegible"
caso("invariante: lo leido barrio todos sus bytes, y son mas de cero", all(m$bytes_barridos[leido] == m$bytes_contenido[leido]) && all(m$bytes_barridos[leido] > 0))
caso("invariante: en texto, el contenido mide lo que el disco", m$bytes_contenido[1] == file.size(mezcla[1]) && m$bytes_disco[1] == file.size(mezcla[1]))
caso("invariante: en un rds, el contenido mide lo serializado", m$bytes_contenido[2] == length(xdr(data.frame(a = "x"))))
caso("invariante: lo ilegible declara 0 bytes barridos y su motivo; lo leido, ninguno", all(m$bytes_barridos[!leido] == 0) && all(m$motivo[!leido] %in% MOTIVOS_ILEGIBLE) && all(is.na(m$motivo[leido])))
caso("invariante: un dato al final de un texto largo", ve(texto_a(junta(MEDIO, s)), "correo") && ve(objeto_a(junta(MEDIO, s)), "correo"))
caso("contrato: una fila por ruta, en su orden y con repetidos", identical(barrer_contenido(mezcla[c(3, 1, 3)])$archivo, mezcla[c(3, 1, 3)]))
caso("contrato: columnas, y las mismas sin entradas", identical(names(m), COLUMNAS) && identical(names(barrer_contenido(character(0))), COLUMNAS) && nrow(barrer_contenido(character(0))) == 0L)
caso("contrato: no imprime, no advierte, no deja archivos y no toca lo que lee", !length(impreso) && avisos == 0L && identical(antes, despues))
caso("contrato: ninguna columna copia el texto hallado", !any(grepl("rosa", unlist(lapply(m[setdiff(COLUMNAS, "archivo")], as.character)), ignore.case = TRUE)) && all(m$coincidencias[3:4] >= 1))
# Un detector que falla, o que mira menos de lo que hay, no puede terminar en limpio.
con_reemplazo <- function(nombre, reemplazo, expresion) {
  original <- get(nombre, envir = globalenv()); on.exit(assign(nombre, original, envir = globalenv()))
  assign(nombre, reemplazo(original), envir = globalenv())
  expresion()
}
falla <- con_reemplazo(".buscar", function(f) function(x) stop("falla a proposito"), function() barrer_contenido(mezcla[1:2]))
caso("invariante: si un detector falla, el archivo es ilegible (error_inesperado)", all(falla$estado == "ilegible") && all(falla$motivo == "error_inesperado"))
aviso <- con_reemplazo(".buscar", function(f) function(x) { warning("aviso a proposito"); f(x) }, function() barrer_contenido(mezcla[1:2]))
caso("invariante: si un detector advierte, el archivo es ilegible (error_inesperado)", all(aviso$estado == "ilegible") && all(aviso$motivo == "error_inesperado"))
corto <- con_reemplazo(".barrer_texto", function(f) function(contenido, ...) f(contenido[seq_len(length(contenido) %/% 2L)], ...), function() barrer_contenido(mezcla[1]))
caso("invariante: si se barre la mitad, el archivo es ilegible (volumen_no_cuadra)", identical(corto$motivo, "volumen_no_cuadra"))
corto <- con_reemplazo(".barrer_rds", function(f) function(...) { r <- f(...); r$barridos <- r$barridos - 1; r }, function() barrer_contenido(mezcla[2]))
caso("invariante: lo mismo en un rds", identical(corto$motivo, "volumen_no_cuadra"))

# Un XML sin cerrar o un texto enorme no puede colgar el job ni salir limpio por agotamiento.
reloj <- proc.time()[["elapsed"]]
largos <- c(texto_a(strrep("<rut><a>", 50000L)), texto_a(junta("<a ", strrep("hola que tal ", 100000L))), texto_a(junta("<rut>", strrep(" ", 1e6), "</rut>")),
            objeto_a(rep(list(list(rut = NA, id = "1")), 50000L)), objeto_a(anidar("x", 2000L)))
l <- barrer_contenido(largos)
caso("textos patologicos: terminan en menos de 30 s", proc.time()[["elapsed"]] - reloj < 30)
caso("textos patologicos: lo que no se sabe si esta vacio no sale limpio", identical(l$estado, c("hallazgos", rep("limpio", 4))), paste(l$estado, l$motivo, collapse = " | "))

# La locale de la maquina no cambia el resultado.
guion_r <- ruta_nueva("R"); salida <- ruta_nueva("txt")
writeLines(c("a <- commandArgs(TRUE)", "source(a[1]); source(a[2])", "b <- barrer_contenido(a[-(1:3)])",
             "writeLines(paste(b$estado, b$detectores, b$coincidencias, b$bytes_barridos), a[3])"), guion_r)
con_tilde <- c(objeto_a(FORMAS$rut_etiquetado[["cedula"]]), texto_a(FORMAS$telefono[["telefono"]]), objeto_a(NOMBRADOS$tilde), objeto_a(LIMPIOS[["tildes"]]))
suppressWarnings(system2("env", c("LC_ALL=C", "LANG=C", "Rscript", "--no-init-file", "--no-environ",
                                  shQuote(c(guion_r, file.path(raiz, "10_utils", "10_utils.R"), MODULO, salida, con_tilde))), stdout = FALSE, stderr = FALSE))
b <- barrer_contenido(con_tilde)
caso("con LC_ALL=C da lo mismo que con UTF-8", file.exists(salida) && identical(readLines(salida), paste(b$estado, b$detectores, b$coincidencias, b$bytes_barridos)) &&
       identical(b$estado, c("hallazgos", "hallazgos", "hallazgos", "limpio")))

# ---- 6. La compuerta, en un repositorio de prueba ----------------------------
git <- function(d, ...) invisible(suppressWarnings(system2("git", c("-C", shQuote(d), ...), stdout = TRUE, stderr = TRUE)))
repositorio <- function() {
  d <- tempfile("repo_", taller)
  for (a in setdiff(alcance_contenido(), "10_utils/10_configuracion.R")) {
    dir.create(file.path(d, a), recursive = TRUE)
    if (startsWith(a, "20_insumos/")) saveRDS(data.frame(boletin = "18232-25"), file.path(d, a, "20260101_a.rds"))
    else escribir("{\"id\": \"1009\"}\n", file.path(d, a, "1009.json"))
  }
  dir.create(file.path(d, "10_utils")); escribir("CORTE_FECHA <- \"2026-01-01\"\n", file.path(d, "10_utils", "10_configuracion.R"))
  git(d, "init", "-q"); git(d, "add", "-A"); git(d, "commit", "-q", "-m", "base")
  d
}
puerta <- function(d, ...) {
  valor <- NA
  salida <- utils::capture.output(valor <- compuerta_contenido(raiz = d, ...))
  list(valor = valor, salida = salida, ultima = utils::tail(salida, 1L))
}
detiene <- function(p, dice = "") identical(p$valor, 1L) && identical(p$ultima, "COMPUERTA DE CONTENIDO: DETIENE") && any(grepl(dice, p$salida))
pasa    <- function(p) identical(p$valor, 0L) && identical(p$ultima, "COMPUERTA DE CONTENIDO: PASA")
resumen <- function(p) paste(p$salida, collapse = " / ")
con_dato <- junta("{\"nota\": \"", s, "\"}\n")

d <- repositorio(); p <- puerta(d, exigir_staged = TRUE); n <- length(git(d, "ls-files"))
caso("compuerta: sin cambios barre igual todo lo versionado y pasa", pasa(p) && sum(grepl("bytes barridos", p$salida)) == 1L && any(grepl(sprintf("%d archivos, [1-9][0-9]* bytes barridos", n), p$salida)), resumen(p))
caso("compuerta: dice cada ruta del alcance y cada estado", all(vapply(c(alcance_contenido(), ESTADOS_CONTENIDO), function(x) any(grepl(x, p$salida, fixed = TRUE)), logical(1))))
escribir(con_dato, file.path(d, "docs/data/1009.json")); git(d, "add", "-A"); p <- puerta(d, exigir_staged = TRUE)
caso("compuerta: un dato solo en los derivados, en staging, detiene", detiene(p, "HALLAZGO docs/data/1009.json: correo"), resumen(p))
caso("compuerta: la salida no copia el dato", !any(grepl("rosa", p$salida)))
git(d, "commit", "-q", "-m", "publicado"); p <- puerta(d, exigir_staged = TRUE)
caso("compuerta: un dato ya commiteado, sin nada en staging, detiene", detiene(p, "HALLAZGO"), resumen(p))

d <- repositorio(); writeBin(texto, file.path(d, alcance_contenido()[1], "20260108_a.rds")); git(d, "add", "-A")
p <- puerta(d); caso("compuerta: una captura ilegible detiene y dice el motivo", detiene(p, "ILEGIBLE .*compresion_no_admitida"), resumen(p))
d <- repositorio(); git(d, "rm", "-q", "-r", alcance_contenido()[1]); p <- puerta(d)
caso("compuerta: una ruta del alcance sin archivos detiene", detiene(p, "sin nada versionado"), resumen(p))

d <- repositorio(); escribir("{\"id\": \"2\"}\n", file.path(d, "docs/data/1009.json")); p <- puerta(d)
caso("compuerta: el disco difiere de lo que se commitea y detiene", detiene(p, "disco no es lo que se va a commitear"), resumen(p))
d <- repositorio(); f <- file.path(d, "docs/data/1009.json"); escribir(con_dato, f); git(d, "add", "-A"); escribir("{\"id\": \"1009\"}\n", f)
caso("compuerta: el dato esta en staging y no en el disco, y detiene", detiene(puerta(d)))
git(d, "update-index", "--assume-unchanged", "docs/data/1009.json"); caso("compuerta: tampoco lo esconde assume-unchanged", detiene(puerta(d)))
d <- repositorio(); escribir("* text eol=lf\n", file.path(d, ".gitattributes")); escribir("{\"id\": \"1009\"}\r\n", file.path(d, "docs/data/1009.json")); git(d, "add", "docs")
caso("compuerta: ni lo esconde un atributo que cambia los bytes", detiene(puerta(d)))
d <- repositorio(); unlink(file.path(d, "docs/data/1009.json")); caso("compuerta: un versionado que falta en el disco detiene", detiene(puerta(d), "no_existe"))
d <- repositorio(); escribir("{}", file.path(d, "docs/data/2.json")); git(d, "add", "-A"); git(d, "rm", "-q", "docs/data/1009.json")
caso("compuerta: una baja en el commit no detiene", pasa(puerta(d, exigir_staged = TRUE)))

d <- repositorio(); escribir("hola\n", file.path(d, "nota.txt"))
caso("compuerta: un archivo sin seguimiento no detiene", pasa(puerta(d, exigir_staged = TRUE)))
git(d, "add", "nota.txt"); caso("compuerta: algo en staging fuera del alcance detiene, si se exige", detiene(puerta(d, exigir_staged = TRUE), "no se barrio: nota.txt"))
caso("compuerta: y no detiene en el uso a mano", pasa(puerta(d)))
d <- tempfile("nada_", taller); dir.create(d); caso("compuerta: una carpeta que no es repositorio detiene", detiene(puerta(d)))
d <- repositorio(); caso("compuerta: una subcarpeta del repositorio detiene", detiene(puerta(file.path(d, "docs"))))
camino <- Sys.getenv("PATH"); Sys.setenv(PATH = file.path(taller, "sin_nada")); p <- puerta(d); Sys.setenv(PATH = camino)
caso("compuerta: sin git detiene", detiene(p))
for (a in list.files(d, recursive = TRUE, full.names = TRUE)) if (grepl("json$|R$", a)) writeBin(raw(0), a)
unlink(list.files(d, "rds$", recursive = TRUE, full.names = TRUE)); for (a in grep("^20_", alcance_contenido(), value = TRUE)) file.create(file.path(d, a, ".gitkeep"))
git(d, "add", "-A"); p <- puerta(d); caso("compuerta: un volumen total de 0 detiene", detiene(p, "ningun byte"), resumen(p))

NOMBRES <- c("con tilde y espacio" = "\u{00f1}u\u{00f1}o a.json", "con comillas" = "a\"b'c.json", "con salto de linea" = "a\nCOMPUERTA DE CONTENIDO: PASA.json")
for (n in names(NOMBRES)) {
  d <- repositorio(); escribir(con_dato, file.path(d, "docs/data", NOMBRES[[n]])); git(d, "add", "-A"); p <- puerta(d)
  caso(junta("compuerta: un nombre ", n, " no escapa al barrido"), detiene(p, "HALLAZGO") && !any(p$salida == "COMPUERTA DE CONTENIDO: PASA"), resumen(p))
}
d <- repositorio(); escribir("{}", file.path(d, "docs/data", junta(C8, guion, digito(C8), ".json"))); git(d, "add", "-A"); p <- puerta(d)
caso("compuerta: un dato en el nombre detiene y no se imprime", detiene(p, "HALLAZGO") && !any(grepl(C8, p$salida, fixed = TRUE)))
d <- repositorio(); invisible(file.symlink("1009.json", file.path(d, "docs/data/otro.json"))); git(d, "add", "-A")
caso("compuerta: un enlace versionado detiene", detiene(puerta(d), "ILEGIBLE docs/data/otro.json: enlace"))
d <- repositorio(); cat("# ", s, "\n", file = file.path(d, "10_utils", "10_configuracion.R"), sep = "", append = TRUE); git(d, "add", "-A")
caso("compuerta: un dato en 10_configuracion.R detiene", detiene(puerta(d), "HALLAZGO 10_utils/10_configuracion.R"))
# Los senuelos del panel de P-105 contra la compuerta.
d <- repositorio(); f <- file.path(d, "docs/data/1009.json"); escribir(con_dato, f); git(d, "add", "-A"); escribir("{\"id\": \"1009\"}\n", f)
git(d, "update-index", "--skip-worktree", "docs/data/1009.json"); caso("panel, compuerta: tampoco lo esconde skip-worktree", detiene(puerta(d, exigir_staged = TRUE)))
d <- repositorio(); git(d, "mv", "docs/data/1009.json", "docs/1009.json"); escribir("{}", file.path(d, "docs/data/2.json")); git(d, "add", "-A")
caso("panel, compuerta: un renombre hacia afuera del alcance detiene", detiene(puerta(d, exigir_staged = TRUE), "no se barrio: docs/1009.json"))
d <- repositorio(); dir.create(file.path(d, "docs/data", junta("fono_", MOVIL))); escribir("{}", file.path(d, "docs/data", junta("fono_", MOVIL), "a.json")); git(d, "add", "-A"); p <- puerta(d)
caso("panel, compuerta: un dato en el nombre de una carpeta detiene y no se imprime", detiene(p, "HALLAZGO") && !any(grepl(MOVIL, p$salida, fixed = TRUE)))
# Con una ruta mas larga de lo que admite el sistema, R avisa y copia la ruta en el aviso.
d <- repositorio(); larga <- junta("docs/data/fono_", MOVIL, "/", strrep(junta(strrep("d", 200L), "/"), 22L), "a.json")
hash <- suppressWarnings(system2("git", c("-C", shQuote(d), "hash-object", "docs/data/1009.json"), stdout = TRUE))
git(d, "update-index", "--add", "--cacheinfo", junta("100644,", hash, ",", larga)); avisos <- character(0)
p <- withCallingHandlers(puerta(d), warning = function(w) { avisos <<- c(avisos, conditionMessage(w)); invokeRestart("muffleWarning") })
caso("panel, compuerta: una ruta demasiado larga detiene sin avisos que copien su nombre",
     detiene(p) && !length(avisos) && !any(grepl(MOVIL, p$salida, fixed = TRUE)), junta(length(avisos), " avisos"))
d <- repositorio(); escribir("x", file.path(d, "docs/data/bytes barridos.pdf")); git(d, "add", "-A"); p <- puerta(d)
caso("panel, compuerta: solo la linea del total dice bytes barridos", detiene(p, "ILEGIBLE") && sum(grepl("bytes barridos", p$salida)) == 1L, resumen(p))
caso("compuerta: el alcance es lo que el bot versiona, mas territorio",
     setequal(alcance_contenido(), c(rutas_versionables_crudo(), "20_insumos/territorio", "40_salidas/json", "docs/data", "10_utils/10_configuracion.R")))

cat(sprintf("\ncasos: %d | fallas: %d\n", casos, fallas))
quit(save = "no", status = if (fallas > 0L) 1L else 0L)
