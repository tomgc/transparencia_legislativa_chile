# =============================================================================
# 10_barrido_contenido.R
# -----------------------------------------------------------------------------
# Mira el contenido de lo que el refresh publica y detiene la publicacion si
# encuentra un dato personal o si no pudo mirar algo entero (P-105, D72).
#
# QUE CUBRE: un RUT, un correo, un telefono o un campo que los identifica
# (direccion, cedula, pasaporte), en claro, en cualquier archivo que el bot
# versiona y en cualquier lugar de ese archivo: valores, nombres, atributos,
# niveles de factor, listas anidadas, texto XML o JSON, y la ruta del archivo.
#
# QUE NO CUBRE, y conviene saberlo antes de confiar en un PASA:
#   - nombres de personas y fechas de nacimiento (la fuente publica las de
#     autoridades en ejercicio);
#   - un numero suelto sin etiqueta ni campo que diga que es;
#   - un RUT sin puntos ni etiqueta cuyo digito verificador no calza;
#   - una etiqueta en una celda y su numero en otra;
#   - las formas que no estan en los patrones de mas abajo (por ejemplo, un RUT
#     con espacios en vez de puntos, o un campo con otro nombre);
#   - la cabecera de un .csv cuyas lineas van enteras entre comillas: es una sola celda;
#   - la etiqueta `C. i.`, con espacio, si no le sigue su numero: puede ser un inciso;
#   - el valor de un elemento XML que empieza con un byte de control, que XML 1.0 no
#     admite;
#   - un dato escondido a proposito (base64, cifrado, partido en dos archivos).
#     No es una defensa contra quien quiere burlarla: tampoco contra variables
#     GIT_* que apunten a otro repositorio;
#   - una ruta que difiere del alcance solo en mayusculas (docs/Data).
# QUE DETIENE DE MAS, a proposito: un monto, un guion y una cifra sin `%` ni `millones`
# (`1.500.000 - 5 cupos`), y en un JSON, `\run` y `\tel` seguidos de un numero largo, donde no
# se sabe si la barra es un escape. Detener cuesta una revision; publicar no se deshace.
# Un .rds alterado a mano puede tumbar a R al deserializarlo. Es un defecto de R: la
# compuerta muere sin decir PASA y el paso del workflow falla igual.
#
# EL INVARIANTE: limpio es una conclusion y no el valor por omision. Todo archivo
# nace `ilegible` y solo pasa si los bytes que recorrieron los detectores son
# todos los de su contenido. El intento anterior declaraba limpio lo que no habia
# podido leer.
#
# Uso: cargar antes 10_utils/10_utils.R (de ahi sale rutas_versionables_crudo()).
# Cargar este archivo solo define nombres. R base, sin paquetes.
# =============================================================================

# ---- Vocabularios -----------------------------------------------------------
ESTADOS_CONTENIDO <- c("limpio", "hallazgos", "ilegible")

MOTIVOS_ILEGIBLE <- c(
  "no_existe", "no_es_archivo", "enlace", "no_abre", "formato_no_admitido",
  "compresion_no_admitida", "descompresion_incompleta", "serializacion_no_admitida",
  "no_deserializa", "tipo_no_admitido", "utf8_invalido", "byte_nulo",
  "volumen_no_cuadra", "error_inesperado")

DETECTORES_CONTENIDO <- c(
  correo              = "direccion de correo electronico",
  rut_con_puntos      = "RUT con puntos y guion",
  rut_sin_puntos      = "RUT sin puntos, con guion y digito verificador que calza",
  rut_sin_guion       = "RUT terminado en K pegada, si K es su digito verificador",
  rut_etiquetado      = "numero precedido por una etiqueta de RUT o cedula",
  telefono            = "telefono con codigo de pais o con etiqueta",
  campo_identificador = "campo con nombre identificador y valor no vacio")

CAMPOS_IDENTIFICADORES <- c(
  "rut", "rutdv", "rutnumero", "rutcompleto", "run", "rundv", "runcompleto",
  "cedula", "cedulaidentidad", "pasaporte", "correo", "correoelectronico", "email",
  "mail", "telefono", "telefonomovil", "fono", "celular", "movil", "whatsapp",
  "direccion", "direccionparticular", "domicilio")

# Lista cerrada: lo que no se sabe mirar, no pasa.
.EXTENSIONES_TEXTO <- c("json", "csv", "txt", "r")
.TIPOS_ADMITIDOS   <- c("NULL", "logical", "integer", "double", "character", "list")
.MODOS_ARCHIVO_GIT <- c("100644", "100755")   # archivos corrientes: ni enlaces ni submodulos

.TROZO_LECTURA     <- 16L * 1024L^2
.LINEAS_CABECERA   <- 10L      # lineas de un csv donde puede estar la cabecera
.ATRIBUTOS_NOMBRE  <- c("names", "row.names", "dimnames")
.ATRIBUTOS_VALOR   <- c("valor", "value")      # donde la fuente pone el dato de un elemento
.TIPOS_DIFERIDOS   <- list(double = c(codigo = 14L, ancho = 8L), integer = c(codigo = 13L, ancho = 4L))
.MAX_NIVELES_CAMPO <- 200L     # listas anidadas que se miran dentro de un campo
.MAX_NOMBRES_CAUSA <- 20L      # archivos que se nombran en una causa de detencion

# ---- Patrones ---------------------------------------------------------------
# Se buscan sobre bytes (useBytes), para que el resultado no dependa de la locale.
# Por eso las tildes van como escapes de sus bytes UTF-8 y no se usan \s, \w ni \b,
# que dependen de ella. Todos corren sobre el texto ya normalizado.
.VOCAL <- c(
  a = "(?:a|\\xc3[\\xa1\\x81]|a\\xcc\\x81)",
  e = "(?:e|\\xc3[\\xa9\\x89]|e\\xcc\\x81)",
  i = "(?:i|\\xc3[\\xad\\x8d]|i\\xcc\\x81)",
  o = "(?:o|\\xc3[\\xb3\\x93]|o\\xcc\\x81)",
  u = "(?:u|\\xc3[\\xba\\x9a\\xbc\\x9c]|u\\xcc\\x81)")

# Una palabra escrita en ASCII, con cada vocal en todas sus formas y, si se pide,
# un separador opcional entre letras (RUT_DV es rutdv).
.palabra <- function(texto, separador = "") {
  letras <- strsplit(texto, "", fixed = TRUE)[[1]]
  vocal  <- letras %in% names(.VOCAL)
  letras[vocal] <- .VOCAL[letras[vocal]]
  paste(letras, collapse = separador)
}
.una_de <- function(palabras, separador = "")
  paste0("(?:", paste(vapply(palabras, .palabra, "", separador = separador), collapse = "|"), ")")

# Limites de palabra: letras ASCII y letras latinas con tilde (bytes C3 80 a C3 BF,
# menos los signos de multiplicar y dividir).
.LETRA_TILDE <- "\\xc3[\\x80-\\x96\\x98-\\xb6\\xb8-\\xbf]"
# En un JSON el salto de linea va como `\n`: esa letra no es parte de la palabra que
# sigue.
.TRAS_ESCAPE <- "(?<=\\\\[nrt])"
.INICIO <- paste0("(?:", .TRAS_ESCAPE, "|(?<![A-Za-z])(?<!", .LETRA_TILDE, ")(?<!\\xcc\\x81))")
.FIN    <- paste0("(?![A-Za-z]|", .LETRA_TILDE, "|\\xcc\\x81)")
.BLANCO  <- "(?:[ \\r\\n]|\\\\[nrt])"
.BLANCOS <- paste0(.BLANCO, "*+")
.ORDINAL <- "\\xc2[\\xb0\\xba]"                # signo de grado y ordinal masculino

# Un monto lleva `$` delante, con o sin espacio.
.SIN_PESOS <- "(?<!\\$)(?<!\\$ )(?<!\\$  )"
# Despues del digito verificador no sigue otra cifra o letra, ni un grupo de miles:
# `1.500.000 - 2.000.000` es un rango de montos.
.FIN_DV    <- "(?![0-9A-Za-z])(?!\\.[0-9]{3}(?![0-9]))"
# Tampoco una cantidad: `1.500.000 - 2,5 millones`, o `1.500.000 -5,3%` si el guion lleva un
# espacio delante (sin el, un RUT y un porcentaje pueden ser dos celdas seguidas).
.DV <- paste0("(?: -(?! ?[0-9](?:[.,][0-9]+)? ?%)|-)(?! ?[0-9](?:[.,][0-9]+)? ?(?:mil|miles|mill", .VOCAL[["o"]], "n|millones)", .FIN, ") ?[0-9K]")
# Si el digito calza, una cantidad con el guion pegado puede ser la celda que sigue a un RUT,
# o un nombre que empieza con `Mil`: ahi solo se excluye con el guion entre espacios.
.DV_CALZA <- paste0("(?: - (?! ?[0-9](?:[.,][0-9]+)? ?(?:%|(?:mil|miles|mill", .VOCAL[["o"]], "n|millones)", .FIN, "))|-| -|- )[0-9K]")
# Un codigo BIP (inversion publica) tiene la forma de un RUT: se consume entero. Sin punto
# ni coma en medio: ahi termina una frase y lo que sigue puede ser un RUT. Una lista de
# codigos solo se consume entera si el texto la anuncia en plural.
.HUECO_BIP <- paste0("(?:[ \\r\\n:(\"'>=_]|\\\\[nrt\"]|\\\\?&quot;|N(?:\\.? ?", .ORDINAL, "s?|ros?\\.?|",
                     .VOCAL[["u"]], "meros?))*+")
.NUMERO_BIP <- "[0-9]{1,2}(?:\\.?[0-9]{3}){2} ?- ?[0-9K]"
.CODIGO_BIP <- paste0(
  "(?:", .TRAS_ESCAPE, "|(?<![A-Za-z]))(?:C", .VOCAL[["o"]], "digos[ _-]?BIPs?", .HUECO_BIP, .NUMERO_BIP,
  "(?:(?: ?[,;] ?| [ye] |, [ye] )", .NUMERO_BIP, ")*|(?:C", .VOCAL[["o"]], "digo[ _-]?)?BIPs?", .HUECO_BIP,
  .NUMERO_BIP, ")(*SKIP)(*F)|")

# `C.I.` es una etiqueta; `S.A.C.I.` y `C.I.F.`, siglas mas largas, y `letra c. I. ...`, un
# inciso, salvo que le siga su numero. La N puede ser de numero.
.CI_NUMERO <- "c\\. i(?=[^A-Za-z0-9<>$\\x80-\\xff]{0,8}+(?:[0-9]|N(?:\\.? ?\\xc2[\\xb0\\xba]|ro|[u\\xc3])))"
.CI <- paste0("(?<![^A-Za-z][A-Za-z]\\.)(?<!^[A-Za-z]\\.)(?:c\\.i|(?-i:C\\. I)|", .CI_NUMERO, ")(?!\\.[A-MO-Za-mo-z](?![A-Za-z]))")
.ETIQUETA_RUT <- paste0(
  .INICIO, "(?:R\\.? ?U\\.? ?[TN]s?|", .palabra("cedula"), "s?|", .CI, "|",
  "Rol", .BLANCO, "+", .palabra("unico"), .BLANCO, "+(?:Nacional|Tributario))", .FIN)
# El hueco no lleva cifras, `<`, `>`, `$` ni bytes de control salvo fin de linea.
.HUECO_RUT <- "[^0-9<>$\\x00-\\x09\\x0b\\x0c\\x0e-\\x1f\\x7f]{0,40}"
.NUMERO_RUT <- paste0("(?:[0-9]{1,3}\\.[0-9]{3}\\.[0-9]{3}[0-9]?(?![0-9])(?!\\.[0-9]{3})|",
                      "[0-9]{7,9}(?![0-9]))")

.SEP_FONO <- "[ .()-]{0,5}"                    # cabe `) - `
.ANIO  <- "(?:19|20)[0-9]{2}"
.ANIO_CERCANO <- "(?:199[0-9]|20[0-2][0-9]|203[0-5])"
.MES   <- "(?:0?[1-9]|1[0-2])"
.DIA   <- "(?:0?[1-9]|[12][0-9]|3[01])"
# Lo que tiene ocho o nueve cifras con separadores y no es un telefono. Dos anios sin guion
# tienen que ser de la misma decada o estar entre 1990 y 2035: `2034 2078` puede ser un
# telefono.
.NO_FECHA <- paste0(
  "(?!", .ANIO, " ?- ?", .ANIO, "(?![0-9]))",
  "(?!(?<decada>(?:19|20)[0-9])[0-9] +\\g{decada}[0-9](?![0-9]))",
  "(?!", .MES, "[./-]", .ANIO, "[ ()-]+", .MES, "[./-]", .ANIO, "(?![0-9]))",
  "(?!", .ANIO, "[./-]", .MES, "[./-]", .DIA, "(?![0-9]))",
  "(?!", .DIA, "[./-]", .MES, "[./-]", .ANIO, "(?![0-9]))")
# Solo tras una etiqueta (`trimestre movil 10-12 2025`): con codigo de pais no hay fecha.
.NO_FECHA_ETIQUETA <- paste0(
  "(?!", .ANIO_CERCANO, " +", .ANIO_CERCANO, "(?![0-9]))",
  "(?!", .MES, " ?[/-] ?", .MES, " +\\(?", .ANIO, "(?![0-9]))",
  "(?!", .ANIO, " +\\(?", .MES, " ?[/-] ?", .MES, "(?![0-9]))",
  "(?!", .DIA, " +", .MES, " +", .ANIO, "(?![0-9]))")
# Un numero con puntos de miles: el numero entero, no su comienzo (`32.265-4321` es un
# telefono). Nueve cifras que empiezan con 2 o 9 si pueden serlo. Tampoco una fila o un
# rango de cifras con miles, ni una fila de decimales.
.NO_MILES <- paste0(
  "(?![0-9]{1,3}(?:\\.[0-9]{3}){2}(?![0-9]|[.-][0-9])(?<![29][0-9]{2}\\.[0-9]{3}\\.[0-9]{3}))",
  "(?![0-9]{1,3}(?:\\.[0-9]{3}){3})",
  "(?![0-9]{1,3}\\.[0-9]{3}(?:[ -]+[0-9]{1,3}\\.[0-9]{3})+(?![0-9]))",
  "(?![0-9]{1,2}\\.[0-9]{1,2}(?: +[0-9]{1,2}\\.[0-9]{1,2}){2,}(?![0-9]))",
  # Con una parte entera de tres cifras, bastan dos: `101.25 102.31`.
  "(?!(?=[0-9. ]*[0-9]{3}\\.[0-9]{1,2}(?![0-9]))[0-9]{1,3}\\.[0-9]{1,2}(?: +[0-9]{1,3}\\.[0-9]{1,2})+(?![0-9]|\\.[0-9]))")
# `0.56...` y `32.0056...` son decimales, y ` 0,56...` tambien. `1,56...` y `7,0,56...` son
# celdas de un csv o de un json compacto.
.NO_DECIMAL <- "(?<![0-9])(?<![0-9]\\.)(?<![^0-9,\\[\\r\\n]0,)"
.ETIQUETA_FONO <- paste0(
  .INICIO, "(?:tel(?:", .VOCAL[["e"]], "f(?:", .VOCAL[["o"]], "nos?)?)?|fonos?|cel(?:ular(?:es)?)?|m",
  .VOCAL[["o"]], "vil(?:es)?|whats ?app)", .FIN)
# Hueco corto y cerrado: con otra palabra en medio no hay telefono.
.HUECO_FONO <- paste0(
  "(?=[^0-9]{0,40}[0-9])(?:[ \\r\\n:.,;()'\"=/#_-]|\\\\[nrt\"/]|&(?:quot|apos);|N(?:\\.? ?", .ORDINAL, "|ro|",
  .VOCAL[["u"]], "mero)|", .ORDINAL, "|m", .VOCAL[["o"]],
  "vil|celular|fijo|de contacto|particular)*+")

.PATRONES <- c(
  # Antes de la arroba, una letra (tambien con tilde) y no cualquier byte ni un guion solo:
  # `"@maria.perez"` es una cuenta, tambien entre rayas. Y `@2x.png` termina el nombre de
  # una imagen.
  correo = paste0("(?:[A-Za-z0-9_+]|[\\xc3-\\xdf][\\x80-\\xbf])-{0,20}(?:@| @ )(?!2x\\.(?:png|jpe?g|gif|webp|svg))",
                  "(?:[A-Za-z0-9\\x80-\\xff][A-Za-z0-9\\x80-\\xff_-]*+\\.)+[A-Za-z]{2}"),
  rut_con_puntos = paste0("(?i)", .CODIGO_BIP, .SIN_PESOS,
                          "(?<![0-9])[0-9]{1,2}\\.[0-9]{3}\\.[0-9]{3}", .DV, .FIN_DV),
  rut_sin_puntos = paste0("(?i)", .CODIGO_BIP, .SIN_PESOS, "(?<![0-9])[0-9]{7,8}", .DV_CALZA, .FIN_DV),
  rut_sin_guion  = paste0("(?<![0-9])(?:[0-9]{7,8}|[0-9]{1,2}\\.[0-9]{3}\\.[0-9]{3})[Kk]", .FIN_DV),
  rut_etiquetado = paste0("(?i)", .ETIQUETA_RUT, .HUECO_RUT, .NUMERO_RUT),
  telefono_mas   = paste0(.SIN_PESOS, "\\+56(?:", .SEP_FONO, "[0-9]){8,9}(?![0-9])"),
  telefono_cero  = paste0(.SIN_PESOS, .NO_DECIMAL, "0056", .SEP_FONO, .NO_FECHA,
                          "[0-9](?:", .SEP_FONO, "[0-9]){7,8}(?![0-9])"),
  telefono_56    = paste0(.SIN_PESOS, .NO_DECIMAL, "56[ -]{0,3}", .NO_FECHA,
                          "[29](?:[ -]{0,3}[0-9]){8}(?![0-9])"),
  # Con etiqueta, el codigo de pais puede ir sin signo y con cualquier region.
  telefono_etiqueta = paste0("(?i)", .ETIQUETA_FONO, .HUECO_FONO, .NO_FECHA, .NO_FECHA_ETIQUETA, .NO_MILES,
                             "(?:56", .SEP_FONO, ")?[0-9](?:", .SEP_FONO, "[0-9]){7,8}(?![0-9])"))
# Un RUT con puntos seguido de algo que parece una cantidad: lo que .DV excluyo y puede ser la
# celda siguiente. Se busca solo si el texto trae esa forma, y exige el digito.
.CANTIDAD_TRAS_RUT <- "(?i)\\.[0-9]{3} ?- ?[0-9](?:[.,][0-9]+)? ?(?:%|mil)"
.RUT_Y_CANTIDAD <- paste0("(?i)", .CODIGO_BIP, .SIN_PESOS,
                          "(?<![0-9])[0-9]{1,2}\\.[0-9]{3}\\.[0-9]{3}", .DV_CALZA, .FIN_DV)
# Los que solo son un hallazgo si el digito verificador corresponde.
.EXIGEN_DV <- c("rut_sin_puntos", "rut_sin_guion")

# Campos en texto. El nombre admite un separador entre letras; en XML no puede ser
# un espacio, porque ahi empieza un atributo.
.CAMPO_XML   <- .una_de(CAMPOS_IDENTIFICADORES, "[_.-]?")
.CAMPO_LIBRE <- .una_de(CAMPOS_IDENTIFICADORES, "[_. -]?")
.PREFIJO_XML <- "(?:[A-Za-z_][A-Za-z0-9_.-]*:)?"
# Comilla (escapada o no) que abre un valor con algo adentro. Que la siga otra comilla no
# prueba que este vacio, porque el valor puede empezar con una: despues de las comillas tiene
# que venir lo que sigue a un atributo, que es otro atributo o el fin de la etiqueta.
.FIN_ATRIBUTO <- paste0(.BLANCOS, "(?:[/?]?(?:>|&gt;)|[A-Za-z_:\\x80-\\xff][A-Za-z0-9_:.\\x80-\\xff-]*+[ \\r\\n]*=|",
                        "[\\x00-\\x1f]|\\z)")
.COMILLA_CON_VALOR <- paste0("\\\\?[\"']", .BLANCOS, "(?!(?:\\\\?[\"']", .BLANCOS, ")++", .FIN_ATRIBUTO, ")")
# Lo que hay entre el nombre de una etiqueta y uno de sus atributos: los atributos
# anteriores enteros, con sus comillas, porque un valor puede llevar un angulo.
.HASTA_ATRIBUTO <- paste0("(?:[^<>\"'=]*+=[ \\r\\n]*+(?:\\\\?(?:\"[^\"]*+\"|'[^']*+')|[^ \\r\\n<>\"'=]++)){0,100}?",
                          "[^<>\"'=]{0,200}?", .BLANCO)
.ATRIBUTO_VALOR <- paste0("(?:[^<>]*[ \\r\\n]|", .HASTA_ATRIBUTO, ")(?:valor|value)[ \\r\\n]*=[ \\r\\n]*",
                          .COMILLA_CON_VALOR)
.ATRIBUTO_CAMPO <- paste0(.PREFIJO_XML, .CAMPO_XML, "[ \\r\\n]*=[ \\r\\n]*", .COMILLA_CON_VALOR)
.PATRONES_CAMPO <- c(
  # Elemento con texto, CDATA, un comentario o un hijo con valor. El tramo del medio
  # salta los blancos y los hijos vacios sin pasar del cierre del propio elemento. Lleva
  # tope para que un XML sin cerrar no cueste el cuadrado de su largo; si el tope se
  # agota sin llegar al cierre, no se sabe que hay adentro y cuenta como valor.
  elemento = paste0(
    "(?i)<(", .PREFIJO_XML, .CAMPO_XML, ")(?:[ \\r\\n][^<>]*)?(?<!/)>",
    "(?&vacio){0,200}+", .BLANCOS, "(?:[^< \\x00-\\x1f]|<(?!\\\\?/\\1[ \\r\\n>]))",
    # Aparte y con nombre, para que el tope no repita 200 veces el patron compilado.
    "(?(DEFINE)(?<vacio>", .BLANCOS, "(?:<!\\[CDATA\\[", .BLANCOS, "\\]\\]>|",
    "<(?!\\\\?/\\1[ \\r\\n>])(?!!)(?!", .ATRIBUTO_VALOR, ")[^<>]*>)))"),
  elemento_valor = paste0("(?i)<", .PREFIJO_XML, .CAMPO_XML, "(?=[ \\r\\n])", .ATRIBUTO_VALOR),
  # Solo cuenta dentro de una etiqueta: lo comprueba .dentro_de_etiqueta().
  atributo = paste0("(?i)(?:[ \\r\\n]|", .TRAS_ESCAPE, ")", .ATRIBUTO_CAMPO),
  # El mismo, cuando un atributo anterior trae un angulo en su valor.
  atributo_tras_angulo = paste0("(?i)<[A-Za-z_:\\x80-\\xff][A-Za-z0-9_:.\\x80-\\xff-]*+", .HASTA_ATRIBUTO,
                                .ATRIBUTO_CAMPO),
  clave = paste0(
    "(?i)\\\\?\"[ '_.-]*", .CAMPO_LIBRE, "[ '_.:*-]*\\\\?\"[ \\r\\n]*:[ \\r\\n]*+(?=[^ \\x00-\\x1f])",
    # Una cadena vacia termina donde termina un valor; si no, empieza con una comilla.
    "(?!null(?![A-Za-z0-9_])|\\\\?\"", .BLANCOS, "(?:\\\\?\"", .BLANCOS, ")++(?:[],}<&\"'\\x00-\\x1f]|\\z)|",
    "\\[[ \\r\\n]*\\]|\\{[ \\r\\n]*\\})"))
# Un nombre suelto (columna, elemento de lista, atributo de R, celda de cabecera). merge() y
# make.unique() le agregan `.x`, `.y` o un numero.
.PATRON_NOMBRE <- paste0("(?i)^[ \"'_.-]*", .CAMPO_LIBRE, "(?:\\.(?:x|y|[0-9]{1,3}))?[ \"'_.:*-]*$")

# Formas que valen lo mismo que un signo corriente. Cada fila: lo que se busca y el
# signo que queda. `(?i)` porque una entidad hexadecimal admite las dos cajas.
.referencia <- function(decimal, hexadecimal, nombres = NULL)
  paste0("(?i)&(?:#0*(?:", decimal, ")|#x0*(?:", hexadecimal, ")",
         if (length(nombres)) paste0("|", paste(nombres, collapse = "|")), ");")
.ENTIDADES <- list(
  # La fuente escapa el `&` otra vez: `&amp;#64;` es `&#64;`.
  c("(?i)&(?:(?:amp|#0*38|#x0*26);)+(?=(?:#[0-9]+|#[xX][0-9A-Fa-f]+|[A-Za-z]+);)", "&"),
  c(.referencia("64", "40", "commat"), "@"),
  c(.referencia("45|820[89]|821[0-3]|8722", "2d|201[0-5]|2212",
                c("ndash", "mdash", "minus", "hyphen", "dash", "horbar")), "-"),
  c(.referencia("9|10|13|32|160|8239", "9|a|d|20|a0|202f", "nbsp"), " "),
  c(.referencia("43", "2b", "plus"), "+"),
  c(.referencia("233|201", "e9|c9", "eacute"), "\xc3\xa9"),
  c(.referencia("243|211", "f3|d3", "oacute"), "\xc3\xb3"),
  c(.referencia("250|218", "fa|da", "uacute"), "\xc3\xba"),
  c(.referencia("176|186", "b0|ba", c("deg", "ordm")), "\xc2\xb0"),
  # Los signos con que se arma un XML quedan con su nombre: ver .variantes().
  c(.referencia("60", "3c"), "&lt;"), c(.referencia("62", "3e"), "&gt;"),
  c(.referencia("34", "22"), "&quot;"), c(.referencia("39", "27"), "&apos;"),
  # Cualquier otra: sus cifras no son del texto.
  c("&#[xX]?[0-9A-Fa-f]+;", "?"))
.ESCAPES_U <- list(
  c("(?i)\\\\u0040", "@"), c("(?i)\\\\u002b", "+"), c("(?i)\\\\u(?:201[0-5]|2212|002d)", "-"),
  c("(?i)\\\\u(?:00a0|202f|0020|0009|000a|000d)", " "),
  c("(?i)\\\\u00[ec]9", "\xc3\xa9"), c("(?i)\\\\u00[fd]3", "\xc3\xb3"),
  c("(?i)\\\\u00[fd]a", "\xc3\xba"), c("(?i)\\\\u00b[0a]", "\xc2\xb0"), c("\\\\u0301", "\xcc\x81"),
  c("(?i)\\\\u003c", "&lt;"), c("(?i)\\\\u003e", "&gt;"),
  c("\\\\u0022", "&quot;"), c("\\\\u0027", "&apos;"), c("(?i)\\\\ufeff", " "),
  c("\\\\u[0-9A-Fa-f]{4}", "?"))
.MARCAS_XML <- list(c("(?i)&lt;", "<"), c("(?i)&gt;", ">"), c("(?i)&quot;", "\""), c("(?i)&apos;", "'"))
# Un csv duplica las comillas de sus celdas. Se reconoce porque a un par, donde empieza un
# valor o una clave, no le sigue el fin de una cadena vacia.
.COMILLAS_DOBLES <- paste0("[=:{,\\[][ \\r\\n]*+(?:\\\\?(?:\"\")++|(?:\\\\\"\\\\\")++)",
                           "(?!&gt;)[^\\\\\" />?,:;}\\])\\x00-\\x1f]")
.MAX_CSV_ANIDADOS <- 3L
.CELDA_ENTRE_COMILLAS <- "(?:(?<![^,;\\t\\r\\n])|(?<=[,;\\t] ))\"(?:[^\"]++|\"\")*+\"(?![^,;\\t\\r\\n])"
.GUIONES_UTF8  <- "\\xe2(?:\\x80[\\x90-\\x95]|\\x88\\x92)"
.SIN_ETIQUETA <- paste0("(?!r\\.? ?u\\.? ?[tn]|rol|t", .VOCAL[["e"]], "l)")
.ESCAPES_BLANCO <- list(c(paste0("(?i)\\\\", .SIN_ETIQUETA, "(?-i:r)"), "\r"), c(paste0("(?i)\\\\", .SIN_ETIQUETA, "(?-i:t)"), " "))
.ESPACIOS_UTF8 <- "\\xc2\\xa0|\\xe2\\x80\\xaf"

# ---- Busqueda en texto ------------------------------------------------------
.sustituir <- function(x, reglas) {
  for (r in reglas) x <- gsub(r[1], r[2], x, perl = TRUE, useBytes = TRUE)
  x
}

.contiene <- function(x, literal) any(grepl(literal, x, fixed = TRUE, useBytes = TRUE))

.normalizar <- function(x) {
  # La marca de orden de bytes no es parte del nombre al que queda pegada. Va un espacio y
  # no nada, para no pegar lo que ella separa.
  if (.contiene(x, "\xef\xbb\xbf")) x <- gsub("\xef\xbb\xbf", " ", x, fixed = TRUE, useBytes = TRUE)
  # Un JSON dentro de otro trae mas de una barra. Los patrones miran una sola: contarlas
  # desde cada posicion costaria el cuadrado de su largo.
  if (.contiene(x, "\\\\")) x <- gsub("\\\\{2,}", "\\\\", x, perl = TRUE, useBytes = TRUE)
  # Un salto de linea o un tabulador escritos en un JSON son un blanco, salvo que con su letra
  # empiece una etiqueta: ahi no se sabe si es un escape o una barra, y se deja como esta.
  # Un salto queda como salto y no como espacio: separa el monto de una linea de la vineta
  # de la siguiente.
  if (.contiene(x, "\\")) {
    x <- gsub("\\n", "\n", x, fixed = TRUE, useBytes = TRUE)
    x <- .sustituir(x, .ESCAPES_BLANCO)
  }
  # Un `&` escapado abre una entidad: va antes que ellas.
  if (.contiene(x, "u0026")) x <- gsub("\\\\u0026", "&", x, perl = TRUE, useBytes = TRUE)
  if (.contiene(x, "&"))    x <- .sustituir(x, .ENTIDADES)
  if (.contiene(x, "\\u"))  x <- .sustituir(x, .ESCAPES_U)
  if (.contiene(x, "%40"))  x <- gsub("%40", "@", x, fixed = TRUE, useBytes = TRUE)
  if (.contiene(x, "\t"))   x <- gsub("\t", " ", x, fixed = TRUE, useBytes = TRUE)
  if (.contiene(x, "\xe2")) x <- gsub(.GUIONES_UTF8, "-", x, perl = TRUE, useBytes = TRUE)
  if (.contiene(x, "\xc2\xa0") || .contiene(x, "\xe2\x80\xaf"))
    x <- gsub(.ESPACIOS_UTF8, " ", x, perl = TRUE, useBytes = TRUE)
  x
}

# Digito verificador de un RUT (modulo 11).
.dv_correcto <- function(texto) {
  limpio <- toupper(gsub("[^0-9Kk]", "", texto, useBytes = TRUE))
  vapply(limpio, function(r) {
    n <- nchar(r)
    cifras <- rev(as.integer(strsplit(substr(r, 1L, n - 1L), "", fixed = TRUE)[[1]]))
    resto  <- 11L - sum(cifras * rep_len(2:7, length(cifras))) %% 11L
    identical(substr(r, n, n), c(as.character(0:9), "K", "0")[resto + 1L])
  }, logical(1), USE.NAMES = FALSE)
}

.ubicar <- function(patron, x) {
  p <- gregexpr(patron, x, perl = TRUE, useBytes = TRUE)[[1]]
  if (p[1] == -1L) return(list(desde = integer(0), hasta = integer(0)))
  list(desde = as.integer(p), hasta = as.integer(p) + attr(p, "match.length") - 1L)
}

.extraer <- function(patron, x, vale = NULL) {
  Encoding(x) <- "bytes"
  p <- .ubicar(patron, x)
  if (!length(p$desde)) return(character(0))
  hallado <- substring(x, p$desde, p$hasta)
  if (is.null(vale)) hallado else hallado[vale(x, p$desde)]
}

# Si cada posicion cae dentro de una etiqueta: el ultimo signo de angulo antes de ella
# la abre. Un patron que lo buscara hacia atras agota a PCRE con un texto largo.
.dentro_de_etiqueta <- function(x, posiciones) {
  angulos <- .ubicar("[<>]", x)$desde
  ultimo  <- c(NA, angulos)[findInterval(posiciones, angulos) + 1L]
  !is.na(ultimo) & grepl("^<[A-Za-z_?\\x80-\\xff]", substring(x, ultimo, ultimo + 1L), perl = TRUE, useBytes = TRUE)
}

# El mismo texto con las comillas que duplica un csv ya simples.
.sin_comillas_dobles <- function(x) {
  for (k in seq_len(.MAX_CSV_ANIDADOS)) {
    if (!grepl(.COMILLAS_DOBLES, x, perl = TRUE, useBytes = TRUE)) break
    x <- gsub("(\\\\?\")\\1", "\\1", x, perl = TRUE, useBytes = TRUE)
  }
  x
}

# Las lecturas de un texto donde puede haber un campo: tal cual, con sus angulos abiertos y
# tambien con sus comillas, porque un XML dentro de otro viene escapado, y cada una con las
# comillas de un csv simples. Ninguna reemplaza a otra.
.variantes <- function(x) {
  Encoding(x) <- "bytes"
  if (.contiene(x, "&")) x <- unique(c(x, .sustituir(x, .MARCAS_XML[1:2]), .sustituir(x, .MARCAS_XML)))
  unique(c(x, vapply(x, .sin_comillas_dobles, "", USE.NAMES = FALSE)))
}

.buscar_campo <- function(forma, variantes) {
  vale <- if (forma == "atributo") .dentro_de_etiqueta
  hallado <- lapply(variantes, .extraer, patron = .PATRONES_CAMPO[[forma]], vale = vale)
  hallado[[which.max(lengths(hallado))]]
}

# Lo que encuentra cada detector en un texto. Devuelve los textos hallados, que no
# salen nunca de este archivo: hacia afuera solo va cuantos son.
.buscar <- function(x) {
  x <- .normalizar(x)
  hallado <- lapply(.PATRONES, .extraer, x = x)
  for (d in .EXIGEN_DV) hallado[[d]] <- hallado[[d]][.dv_correcto(hallado[[d]])]
  if (grepl(.CANTIDAD_TRAS_RUT, x, perl = TRUE, useBytes = TRUE)) {
    otros <- setdiff(.extraer(.RUT_Y_CANTIDAD, x), hallado$rut_con_puntos)
    hallado$rut_con_puntos <- c(hallado$rut_con_puntos, otros[.dv_correcto(otros)])
  }
  fono  <- startsWith(names(hallado), "telefono_")
  campo <- lapply(names(.PATRONES_CAMPO), .buscar_campo, variantes = .variantes(x))
  c(hallado[!fono], list(telefono = unlist(hallado[fono], use.names = FALSE),
                         campo_identificador = unlist(campo, use.names = FALSE)))
}

.contar <- function(hallado) lengths(hallado)[names(DETECTORES_CONTENIDO)]

.es_nombre_identificador <- function(x) {
  x <- .normalizar(x)
  grepl(.PATRON_NOMBRE, x, perl = TRUE, useBytes = TRUE)
}

# ---- Lectura: del disco a los bytes del contenido ---------------------------
# Lo que no se puede mirar corta el recorrido con su motivo, en vez de seguir con
# un contenido a medias. barrer_contenido() lo convierte en `ilegible`.
.ilegible <- function(motivo)
  stop(structure(class = c("contenido_ilegible", "error", "condition"),
                 list(message = motivo, call = NULL, motivo = motivo)))

.formato <- function(ruta) {
  nombre <- basename(ruta)
  if (identical(nombre, ".gitkeep")) return("texto")
  if (!grepl(".", nombre, fixed = TRUE, useBytes = TRUE)) return("no_admitido")
  extension <- tolower(sub("^.*\\.", "", nombre, useBytes = TRUE))
  if (extension == "rds") "rds" else if (extension %in% .EXTENSIONES_TEXTO) "texto" else "no_admitido"
}

.leer_disco <- function(ruta) {
  if (is.na(ruta) || !nzchar(ruta)) .ilegible("no_existe")
  if (!Sys.readlink(ruta) %in% c("", NA)) .ilegible("enlace")
  if (!file.exists(ruta)) .ilegible("no_existe")
  if (dir.exists(ruta)) .ilegible("no_es_archivo")
  if (file.access(ruta, 4L) != 0L) .ilegible("no_abre")
  if (.formato(ruta) == "no_admitido") .ilegible("formato_no_admitido")
  declarado <- file.size(ruta)
  bytes <- tryCatch(readBin(ruta, "raw", declarado + 1), error = function(e) .ilegible("no_abre"),
                    warning = function(w) .ilegible("no_abre"))
  if (length(bytes) != declarado) .ilegible("volumen_no_cuadra")
  bytes
}

.leer_trozos <- function(con) {
  trozos <- list()
  repeat {
    trozo <- readBin(con, "raw", .TROZO_LECTURA)
    if (length(trozo) == 0L) break
    trozos[[length(trozos) + 1L]] <- trozo
  }
  if (length(trozos)) do.call(c, trozos) else raw(0)
}

# NULL si gzfile() se queja: con un gzip danado avisa, falla o las dos cosas.
.descomprimir_archivo <- function(ruta) {
  con <- gzfile(ruta, "rb"); on.exit(close(con))
  tryCatch(.leer_trozos(con), error = function(e) NULL, warning = function(w) NULL)
}

# Los ocho bytes finales (control y largo) que tendria este contenido comprimido.
.control_gzip <- function(contenido) {
  tmp <- tempfile("barrido_"); on.exit(unlink(tmp))
  con <- gzfile(tmp, "wb", compression = 1L)
  tryCatch(writeBin(contenido, con), finally = close(con))
  utils::tail(readBin(tmp, "raw", file.size(tmp)), 8L)
}

# Descomprime y prueba que el gzip termina donde termina el archivo. Que gzfile() lea
# sin error no lo prueba: ignora lo que sigue al ultimo miembro y une varios en uno.
# Ninguna de las comprobaciones basta sola. memDecompress() esta descartada: con un
# gzip truncado agranda el bufer hasta agotar la memoria de la maquina.
.descomprimir <- function(bytes, ruta) {
  # Cuarto byte en 0: sin nombre ni comentario, donde cabria un dato que nadie mira.
  if (length(bytes) < 4L || !identical(bytes[1:4], as.raw(c(0x1f, 0x8b, 0x08, 0x00))))
    .ilegible("compresion_no_admitida")
  contenido <- .descomprimir_archivo(ruta)
  if (is.null(contenido)) .ilegible("descompresion_incompleta")
  # 1. El control y el largo del final son los de este contenido.
  if (!identical(utils::tail(bytes, 8L), .control_gzip(contenido))) .ilegible("descompresion_incompleta")
  # 2. Sin su ultimo byte deja de descomprimir: ese byte era parte del gzip.
  tmp <- tempfile("barrido_"); on.exit(unlink(tmp))
  writeBin(bytes[-length(bytes)], tmp)
  if (!is.null(.descomprimir_archivo(tmp))) .ilegible("descompresion_incompleta")
  # 3. El primer miembro solo ya es todo el contenido. Va al final porque gzcon()
  #    escribe en la consola cuando el control no calza, y aqui ya se sabe que calza.
  con <- gzcon(rawConnection(bytes)); on.exit(close(con), add = TRUE)
  if (length(.leer_trozos(con)) != length(contenido)) .ilegible("descompresion_incompleta")
  # 4. No hay un miembro vacio antes del que se leyo: el unico que la primera no ve, y en
  #    las versiones de R donde gzcon() tambien une los miembros, tampoco la tercera. Un
  #    miembro vacio termina en ocho ceros (control y largo) y le sigue otra cabecera.
  if (length(grepRaw(c(raw(8L), as.raw(c(0x1f, 0x8b, 0x08))), bytes, fixed = TRUE)))
    .ilegible("descompresion_incompleta")
  contenido
}

# El objeto sale de los mismos bytes que recorren los detectores, no de otra lectura.
.deserializar <- function(contenido) {
  if (length(contenido) < 2L || !identical(contenido[1:2], charToRaw("X\n")))
    .ilegible("serializacion_no_admitida")
  con <- rawConnection(contenido); on.exit(close(con))
  objeto <- tryCatch(list(unserialize(con)), error = function(e) .ilegible("no_deserializa"),
                     warning = function(w) .ilegible("no_deserializa"))
  # readRDS() acepta sin avisar lo que sobra despues del objeto.
  if (length(readBin(con, "raw", 1L)) > 0L) .ilegible("volumen_no_cuadra")
  objeto[[1]]
}

# Codificacion nativa que declara la cabecera (serializacion 3): R convierte con ella
# las cadenas sin marca, y entonces lo que se mira no es lo que hay en el archivo.
.nativa_es_utf8 <- function(contenido) {
  entero <- function(desde) readBin(contenido[desde:(desde + 3L)], "integer", 1L, 4L, endian = "big")
  if (entero(3L) < 3L) return(TRUE)
  nativa <- rawToChar(contenido[19:(18L + entero(15L))])
  toupper(nativa) %in% c("UTF-8", "UTF8", "ASCII", "US-ASCII", "ANSI_X3.4-1968")
}

# ---- Recorrido del objeto ---------------------------------------------------
# Valores de un vector como texto; NA donde no hay dato.
.valores <- function(x) {
  niveles <- attr(x, "levels", exact = TRUE)
  # typeof() y no is.integer(), que a un factor le dice que no.
  x <- if (typeof(x) == "integer" && is.character(niveles)) niveles[as.integer(x)] else as.vector(unclass(x))
  if (is.character(x)) {
    Encoding(x) <- "bytes"
    x[!is.na(x) & !grepl("[^ \t\r\n]", gsub(.ESPACIOS_UTF8, " ", x, perl = TRUE, useBytes = TRUE),
                         useBytes = TRUE)] <- NA
  }
  x
}

# Un nivel de factor sin uso tambien esta en el archivo: queda al filtrar filas.
.vector_con_dato <- function(x) {
  niveles <- attr(x, "levels", exact = TRUE)
  any(!is.na(.valores(x))) || (is.character(niveles) && any(!is.na(.valores(niveles))))
}

# Hay algun dato en estos valores, a cualquier profundidad. Un XML pasado a lista de R
# trae sus atributos como atributos: `<Direccion Valor="..."/>` es una lista vacia. Pasado
# el tope no se sabe que hay mas adentro y cuenta como valor; sin tope, un campo dentro de
# otro miles de veces costaria el cuadrado.
.tiene_valor <- function(valores) {
  nivel <- 0L
  while (length(valores)) {
    nivel <- nivel + 1L
    if (nivel > .MAX_NIVELES_CAMPO) return(TRUE)
    es_lista <- vapply(valores, is.list, logical(1))
    if (any(vapply(valores[!es_lista], .vector_con_dato, logical(1)))) return(TRUE)
    en_atributos <- lapply(valores, function(v) {
      a <- attributes(v)
      a[tolower(names(a)) %in% .ATRIBUTOS_VALOR]
    })
    valores <- c(unlist(lapply(valores[es_lista], unclass), recursive = FALSE, use.names = FALSE),
                 unlist(en_atributos, recursive = FALSE, use.names = FALSE))
  }
  FALSE
}

# Cuales de estas filas tienen algun dato en una columna, que puede ser a su vez una matriz
# o una tabla.
.filas_con_valor <- function(columna, filas) {
  if (is.list(columna) && !is.null(attr(columna, "row.names", exact = TRUE)))
    return(Reduce(`|`, lapply(unclass(columna), .filas_con_valor, filas = filas), logical(length(filas))))
  hay <- if (is.list(columna)) vapply(seq_along(columna), function(i) .tiene_valor(unclass(columna)[i]), logical(1))
         else !is.na(.valores(columna))
  dimensiones <- dim(columna)
  if (length(dimensiones) > 1L) hay <- rowSums(matrix(hay, nrow = dimensiones[1])) > 0
  hay[filas] %in% TRUE
}

# Cuantos nombres identificadores con valor tiene un nodo: elementos, columnas y
# filas de una tabla o matriz, y sus propios atributos. `sospechosos` son los nombres
# que ya se sabe que identifican.
.campos_del_nodo <- function(nodo, atributos, sospechosos) {
  n <- 0L
  de_interes <- function(nombres) if (is.character(nombres)) which(nombres %in% sospechosos) else integer(0)
  datos <- unclass(nodo)
  # Los valores se sacan una vez y no por cada nombre: seria cuadratico.
  con_valor <- if (is.list(datos)) function(i) vapply(i, function(j) .tiene_valor(datos[j]), logical(1))
               else { hay <- !is.na(.valores(nodo)); function(i) hay[i] }
  for (i in de_interes(names(atributos))) n <- n + .tiene_valor(atributos[i])
  n <- n + sum(con_valor(de_interes(atributos[["names"]])))
  filas <- de_interes(atributos[["row.names"]])
  if (length(filas))
    n <- n + sum(Reduce(`|`, lapply(datos, .filas_con_valor, filas = filas), logical(length(filas))))
  for (k in seq_along(atributos[["dimnames"]])) {
    nombrados <- de_interes(atributos[["dimnames"]][[k]])
    if (!length(nombrados)) next
    posicion <- as.vector(slice.index(array(0L, atributos[["dim"]]), k))
    celdas   <- which(posicion %in% nombrados)
    n <- n + length(unique(posicion[celdas][con_valor(celdas)]))
  }
  n
}

# Recorre el objeto por niveles y no por recursion: una lista de 300 mil elementos o
# de miles de niveles se recorre igual. Devuelve todas las cadenas, los vectores
# numericos y de cadenas, y cuantos campos identificadores tienen valor.
.recorrer <- function(objeto) {
  nivel <- list(objeto); textos <- list(); numeros <- list(); cadenas <- list(); campos <- 0L
  while (length(nivel)) {
    tipos <- vapply(nivel, typeof, "")
    if (!all(tipos %in% .TIPOS_ADMITIDOS) || any(vapply(nivel, isS4, logical(1))))
      .ilegible("tipo_no_admitido")
    con_atributos <- !vapply(nivel, function(x) is.null(attributes(x)), logical(1))
    atributos <- lapply(nivel[con_atributos], attributes)
    nombres <- unique(unlist(c(lapply(atributos, names),
                               lapply(atributos, function(a) {
                                 a <- a[.ATRIBUTOS_NOMBRE]
                                 a[!vapply(a, is.numeric, logical(1))]
                               })), use.names = FALSE))
    textos[[length(textos) + 1L]] <- c(
      unlist(lapply(nivel[tipos == "character"], as.vector), use.names = FALSE),
      unlist(lapply(atributos, names), use.names = FALSE))
    numeros[[length(numeros) + 1L]] <- nivel[tipos %in% c("integer", "double")]
    cadenas[[length(cadenas) + 1L]] <- nivel[tipos == "character"]
    if (length(nombres)) {
      # Antes de buscar en los nombres hay que saber que son texto valido.
      if (!all(validUTF8(nombres))) .ilegible("utf8_invalido")
      sospechosos <- nombres[.es_nombre_identificador(nombres)]
      if (length(sospechosos))
        campos <- campos + sum(mapply(.campos_del_nodo, nivel[con_atributos], atributos,
                                      MoreArgs = list(sospechosos = sospechosos)))
    }
    nivel <- c(unlist(lapply(nivel[tipos == "list"], unclass), recursive = FALSE, use.names = FALSE),
               unlist(atributos, recursive = FALSE, use.names = FALSE))
  }
  textos <- as.character(unlist(textos, use.names = FALSE))
  # Antes de unique(), que toma por iguales la misma palabra en latin1 y en UTF-8.
  if (any(Encoding(textos) == "latin1")) .ilegible("utf8_invalido")
  textos <- unique(textos)
  list(textos = textos[!is.na(textos)], numeros = unlist(numeros, recursive = FALSE, use.names = FALSE),
       cadenas = unlist(cadenas, recursive = FALSE, use.names = FALSE), campos = as.integer(campos))
}

# ---- Los dos caminos de un .rds ---------------------------------------------
# Bytes como un solo texto: los nulos, que una cadena de R no admite, pasan a ser otro
# byte de control. El largo no cambia.
.como_texto <- function(bytes) {
  bytes[bytes == as.raw(0L)] <- as.raw(1L)
  rawToChar(bytes)
}

# En el flujo serializado, los cuatro bytes anteriores a una cadena son su largo, y uno
# de ellos puede verse como una cifra o una letra pegada al texto. Los neutraliza.
.sin_largos <- function(contenido) {
  n <- length(contenido)
  p <- which(contenido == as.raw(9L)); p <- p[p > 4L & p <= n - 4L]
  p <- p[contenido[p - 3L] == as.raw(0L) & contenido[p - 2L] %in% as.raw(c(0L, 4L)) &
           contenido[p - 1L] %in% as.raw(c(0x00, 0x20, 0x40, 0x80))]
  contenido[c(p + 1L, p + 2L, p + 3L, p + 4L)] <- as.raw(1L)
  contenido
}

# Los bytes de los vectores numericos, como van en el archivo. Un numero cualquiera
# puede formar por azar algo con cara de correo.
.bytes_numericos <- function(numeros) {
  unlist(lapply(numeros, function(x) {
    x <- as.vector(unclass(x))
    c(as.raw(1L), writeBin(length(x), raw(), endian = "big"), writeBin(x, raw(), endian = "big"))
  }), use.names = FALSE)
}

# Los numeros que R deja detras de una columna pasada a texto con as.character(): el
# objeto muestra las cadenas, pero el archivo guarda los numeros de origen. Se ubican por su
# cabecera (tipo y largo) y se aceptan solo si, pasados a texto, son esas mismas cadenas.
.numeros_diferidos <- function(contenido, cadenas) {
  if (!length(grepRaw("deferred_string", contenido, fixed = TRUE))) return(list())
  hallados <- list()
  for (n in unique(lengths(cadenas))) for (tipo in names(.TIPOS_DIFERIDOS)) for (con_atributos in 0:1) {
    ancho    <- .TIPOS_DIFERIDOS[[tipo]][["ancho"]]
    cabecera <- c(as.raw(c(0L, 0L, 2L * con_atributos, .TIPOS_DIFERIDOS[[tipo]][["codigo"]])),
                  writeBin(n, raw(), endian = "big"))
    for (p in grepRaw(cabecera, contenido, fixed = TRUE, all = TRUE)) {
      if (n == 0L || p + 7 + n * ancho > length(contenido)) next
      numeros <- readBin(contenido[seq_len(n * ancho) + p + 7L], tipo, n, ancho, endian = "big")
      iguales <- function(textos) isTRUE(all.equal(suppressWarnings(as.numeric(textos)), as.numeric(numeros)))
      if (any(vapply(cadenas[lengths(cadenas) == n], iguales, logical(1))))
        hallados[[length(hallados) + 1L]] <- numeros
    }
  }
  hallados
}

# (a) los bytes del contenido completo y (b) las cadenas del objeto, unidas por un byte
# de control que ningun patron cruza. (a) sostiene la igualdad de bytes; (b) da los
# limites exactos de cada cadena. Lo que solo aparece en (a) se vuelve a mirar sin los
# largos y sin lo que venga de un numero: si queda, es un hallazgo.
.barrer_rds <- function(contenido) {
  objeto <- .deserializar(contenido)
  partes <- .recorrer(objeto)
  textos <- partes$textos
  if (!all(validUTF8(textos)) ||
      (!.nativa_es_utf8(contenido) && any(grepl("[^\\x01-\\x7f]", textos, perl = TRUE, useBytes = TRUE))))
    .ilegible("utf8_invalido")
  Encoding(textos) <- "bytes"
  flujo <- .como_texto(contenido)
  n_flujo   <- .contar(.buscar(flujo))
  n_cadenas <- .contar(.buscar(paste(c(textos, ""), collapse = "\001")))
  if (any(n_flujo > 0L & n_cadenas == 0L)) {
    en_flujo <- .buscar(.como_texto(.sin_largos(contenido)))
    numeros <- c(partes$numeros, .numeros_diferidos(contenido, partes$cadenas))
    en_numeros <- if (length(numeros)) .buscar(.como_texto(.bytes_numericos(numeros)))
    solo <- names(DETECTORES_CONTENIDO)[n_flujo > 0L & n_cadenas == 0L]
    n_flujo[solo] <- vapply(solo, function(d) sum(!en_flujo[[d]] %in% en_numeros[[d]]), integer(1))
  }
  conteo <- pmax(n_flujo, n_cadenas)
  conteo[["campo_identificador"]] <- conteo[["campo_identificador"]] + partes$campos
  list(conteo = conteo, barridos = nchar(flujo, "bytes"))
}

# ---- Texto ------------------------------------------------------------------
# Una planilla suele traer un titulo encima de la cabecera: se miran las primeras
# lineas, y basta que una celda sea un nombre identificador, aunque no haya datos.
.columnas_identificadoras <- function(contenido) {
  # Dentro de una celda entre comillas, un separador o un salto de linea son parte de ella.
  # La comilla abre al comienzo de una celda y cierra al final: `2"` son pulgadas.
  if (identical(contenido[1:3], as.raw(c(0xef, 0xbb, 0xbf)))) contenido <- contenido[-(1:3)]
  celdas <- .ubicar(.CELDA_ENTRE_COMILLAS, rawToChar(contenido))
  if (length(celdas$desde)) {
    adentro <- integer(length(contenido) + 1L)
    adentro[celdas$desde] <- 1L
    adentro[celdas$hasta + 1L] <- adentro[celdas$hasta + 1L] - 1L
    contenido[cumsum(adentro)[seq_along(contenido)] == 1L & contenido %in% charToRaw(",;\t\r\n")] <- charToRaw(" ")
  }
  texto  <- rawToChar(contenido)
  lineas <- strsplit(sub("^\xef\xbb\xbf", "", texto, useBytes = TRUE), "\r\n|\n|\r", useBytes = TRUE)[[1]]
  lineas <- lineas[grepl("[^ \t]", lineas, useBytes = TRUE) & !startsWith(lineas, "#")]
  lineas <- utils::head(lineas, .LINEAS_CABECERA)
  # Donde separa `;` o el tabulador, una coma con espacio es puntuacion. Separa el que se
  # repite igual en las lineas y no convive con comas en la primera, que es la cabecera:
  # `nombre, domicilio, notas (a; b)` es de comas.
  # El `;` de una entidad no cuenta.
  veces <- function(patron) lengths(regmatches(sin_entidades, gregexpr(patron, sin_entidades, useBytes = TRUE)))
  sin_entidades <- gsub("&#?[A-Za-z0-9]+;", "", lineas, useBytes = TRUE)
  otro <- veces("[;\t]"); coma <- veces(", "); con_otro <- otro > 0L
  if (sum(con_otro) > 1L && mean(con_otro) > 0.5 && length(unique(otro[con_otro])) == 1L &&
      length(unique(coma[con_otro])) > 1L && coma[con_otro][1L] == 0L)
    lineas[con_otro] <- gsub(", ", "  ", lineas[con_otro], fixed = TRUE, useBytes = TRUE)
  # Una entidad termina en `;`, que tambien separa celdas: se mira tal cual y ya abierta.
  # Un salto de linea dentro de una celda deja varios espacios, y un nombre admite uno.
  contar <- function(l) sum(.es_nombre_identificador(
    gsub(" {2,}", " ", unlist(strsplit(l, "[,;\t]", useBytes = TRUE)), useBytes = TRUE)))
  max(contar(lineas), contar(.sustituir(.sustituir(lineas, .ENTIDADES), .MARCAS_XML)))
}

.barrer_texto <- function(contenido, es_csv) {
  if (any(contenido == as.raw(0L))) .ilegible("byte_nulo")
  texto <- rawToChar(contenido)
  if (!validUTF8(texto)) .ilegible("utf8_invalido")
  conteo <- .contar(.buscar(texto))
  if (es_csv)
    conteo[["campo_identificador"]] <- conteo[["campo_identificador"]] + .columnas_identificadoras(contenido)
  list(conteo = conteo, barridos = nchar(texto, "bytes"))
}

# ---- Barrido ----------------------------------------------------------------
# `nombre` es la ruta que se revisa como texto: la compuerta pasa la relativa, porque
# la carpeta donde alguien clono el repositorio no se publica.
.barrer_archivo <- function(ruta, nombre) {
  fila <- list(estado = "ilegible", motivo = "error_inesperado", detectores = "", coincidencias = 0L,
               bytes_disco = NA_real_, bytes_contenido = 0, bytes_barridos = 0)
  cerrar <- function(condicion) {
    if (inherits(condicion, "contenido_ilegible")) fila$motivo <<- condicion$motivo
    fila
  }
  tryCatch({
    if (!is.na(ruta) && file.exists(ruta) && !dir.exists(ruta)) fila$bytes_disco <- file.size(ruta)
    bytes <- .leer_disco(ruta)
    es_rds <- .formato(ruta) == "rds"
    contenido <- if (es_rds) .descomprimir(bytes, ruta) else bytes
    fila$bytes_contenido <- length(contenido)
    r <- if (es_rds) .barrer_rds(contenido) else
      .barrer_texto(contenido, grepl("\\.csv$", ruta, ignore.case = TRUE, useBytes = TRUE))
    if (r$barridos != length(contenido) || (r$barridos == 0 && length(bytes) > 0L))
      .ilegible("volumen_no_cuadra")
    conteo <- r$conteo + .contar(.buscar(nombre))
    fila$motivo         <- NA_character_
    fila$bytes_barridos <- r$barridos
    fila$detectores     <- paste(names(conteo)[conteo > 0L], collapse = ",")
    fila$coincidencias  <- sum(conteo)
    fila$estado         <- if (sum(conteo) > 0L) "hallazgos" else "limpio"
    fila
  }, error = cerrar, warning = cerrar)
}

.barrer <- function(rutas, nombres) {
  rutas <- as.character(rutas)
  filas <- Map(.barrer_archivo, rutas, nombres)
  columna <- function(nm, tipo) vapply(filas, function(f) as.vector(f[[nm]], typeof(tipo)), tipo, USE.NAMES = FALSE)
  data.frame(archivo = rutas, estado = columna("estado", ""), motivo = columna("motivo", ""),
             detectores = columna("detectores", ""), coincidencias = columna("coincidencias", 0L),
             bytes_disco = columna("bytes_disco", 0), bytes_contenido = columna("bytes_contenido", 0),
             bytes_barridos = columna("bytes_barridos", 0), stringsAsFactors = FALSE)
}

# Una fila por ruta, en su orden y con repetidos. No imprime, no advierte, no aborta y
# no toca lo que lee.
barrer_contenido <- function(rutas) .barrer(rutas, rutas)

# ---- Compuerta --------------------------------------------------------------
# Todo lo que el bot versiona, mas territorio, que se deposita a mano.
alcance_contenido <- function()
  c(rutas_versionables_crudo(), "20_insumos/territorio", "40_salidas/json", "docs/data",
    "10_utils/10_configuracion.R")

# Corre git y devuelve sus registros, separados por un byte nulo: asi un nombre con
# tilde, espacio, comillas o salto de linea llega entero. Detiene si git falla.
.git <- function(raiz, argumentos, entrada = NULL, separador = 0L) {
  salida <- tempfile("barrido_"); archivo_entrada <- ""
  on.exit(unlink(c(salida, if (nzchar(archivo_entrada)) archivo_entrada)))
  if (!is.null(entrada)) {
    archivo_entrada <- tempfile("barrido_")
    writeLines(entrada, archivo_entrada, useBytes = TRUE)
  }
  estado <- suppressWarnings(system2("git", c("-C", shQuote(raiz), argumentos), stdout = salida,
                                     stderr = FALSE, stdin = archivo_entrada))
  if (!identical(as.integer(estado), 0L)) stop("git no responde")
  bytes <- readBin(salida, "raw", file.size(salida))
  fin <- which(bytes == as.raw(separador))
  ini <- c(1L, fin[-length(fin)] + 1L)
  vapply(seq_along(fin), function(k) rawToChar(bytes[seq_len(fin[k] - ini[k]) + ini[k] - 1L]), "")
}

# Lo versionado en el alcance: modo, hash y ruta de cada archivo del indice.
.listar_versionado <- function(raiz) {
  if (any(nzchar(.git(raiz, c("rev-parse", "--show-prefix"), separador = 10L))))
    stop("no es la raiz de un repositorio")
  registros <- .git(raiz, c("ls-files", "-z", "--stage", "--", shQuote(alcance_contenido())))
  corte  <- regexpr("\t", registros, fixed = TRUE, useBytes = TRUE)
  campos <- strsplit(substr(registros, 1L, corte - 1L), " ", fixed = TRUE)
  Encoding(registros) <- "bytes"
  ruta <- substring(registros, corte + 1L)
  Encoding(ruta) <- "unknown"
  data.frame(modo = vapply(campos, `[`, "", 1L), hash = vapply(campos, `[`, "", 2L),
             etapa = vapply(campos, `[`, "", 3L), ruta = ruta, stringsAsFactors = FALSE)
}

# Si el disco tiene, byte a byte, lo que el indice va a publicar. Se compara el hash sin
# filtros: `git diff` calla lo que esconden un atributo, un filtro o assume-unchanged.
.disco_igual_al_indice <- function(raiz, versionado) {
  ruta <- file.path(raiz, versionado$ruta)
  comparable <- versionado$modo %in% .MODOS_ARCHIVO_GIT & versionado$etapa == "0" & file.exists(ruta) &
    !dir.exists(ruta) & file.access(ruta, 4L) == 0L & !grepl("\n", ruta, fixed = TRUE, useBytes = TRUE)
  igual <- logical(nrow(versionado))
  if (any(comparable)) {
    hash <- .git(raiz, c("hash-object", "--no-filters", "--stdin-paths"),
                 entrada = versionado$ruta[comparable], separador = 10L)
    igual[comparable] <- hash == versionado$hash[comparable]
  }
  igual
}

# El registro del job es publico: un nombre con un dato adentro no se copia, y uno con
# bytes de control no puede fabricar una linea del registro.
.nombre_publicable <- function(rutas) vapply(rutas, function(r) {
  if (sum(.contar(.buscar(r))) > 0L)
    return(sprintf("(nombre omitido: trae un dato personal; %d bytes)", nchar(r, "bytes")))
  # Quien lee el registro busca la linea del total por esta frase: solo la dice ella.
  r <- gsub("bytes barridos", "bytes_barridos", r, fixed = TRUE, useBytes = TRUE)
  gsub("[\001-\037\177]", "?", r, useBytes = TRUE)
}, "", USE.NAMES = FALSE)

# Los primeros de una lista de nombres, y cuantos mas hay.
.enumerar <- function(nombres) {
  mas <- length(nombres) - .MAX_NOMBRES_CAUSA
  paste0(paste(utils::head(nombres, .MAX_NOMBRES_CAUSA), collapse = ", "),
         if (mas > 0L) sprintf(" y %d mas", mas))
}

# Imprime lo que miro y devuelve las causas de detencion (ninguna: pasa).
.revisar_versionado <- function(raiz, exigir_staged) {
  raiz       <- path.expand(raiz)
  versionado <- .listar_versionado(raiz)
  resultado  <- .barrer(file.path(raiz, versionado$ruta), versionado$ruta)
  nombre     <- .nombre_publicable(versionado$ruta)
  alcance    <- alcance_contenido()
  por_ruta   <- vapply(alcance, function(a)
    sum(versionado$ruta == a | startsWith(versionado$ruta, paste0(a, "/"))), integer(1))
  volumen    <- sum(resultado$bytes_barridos)

  cat("Barrido del contenido versionado:\n")
  cat(sprintf("  %-32s %d\n", alcance, por_ruta), sep = "")
  cat(sprintf("Total: %d archivos, %.0f bytes barridos.\n", nrow(resultado), volumen))
  for (e in ESTADOS_CONTENIDO) cat(sprintf("  %-32s %d\n", e, sum(resultado$estado == e)))
  h <- resultado$estado == "hallazgos"; i <- resultado$estado == "ilegible"
  if (any(h)) cat(sprintf("HALLAZGO %s: %s (%d)\n", nombre[h], resultado$detectores[h],
                          resultado$coincidencias[h]), sep = "")
  if (any(i)) cat(sprintf("ILEGIBLE %s: %s\n", nombre[i], resultado$motivo[i]), sep = "")

  causas <- character(0)
  sumar  <- function(si, texto) if (any(si)) causas <<- c(causas, texto)
  sumar(h, sprintf("%d con un dato personal", sum(h)))
  sumar(i, sprintf("%d que no se pudieron mirar enteros", sum(i)))
  sumar(por_ruta == 0L, paste("rutas del alcance sin nada versionado:",
                              paste(alcance[por_ruta == 0L], collapse = ", ")))
  distinto <- !.disco_igual_al_indice(raiz, versionado)
  sumar(distinto, paste("el disco no es lo que se va a commitear en:", .enumerar(nombre[distinto])))
  if (exigir_staged) {
    staged <- .git(raiz, c("diff", "--cached", "--name-only", "-z", "--no-renames", "--no-relative",
                           "--ignore-submodules=none", "--diff-filter=d"))
    ajeno <- setdiff(staged, versionado$ruta)
    sumar(length(ajeno) > 0L, paste("en el commit hay algo que no se barrio:",
                                    .enumerar(.nombre_publicable(ajeno))))
  }
  sumar(nrow(resultado) != nrow(versionado) || !all(resultado$estado %in% ESTADOS_CONTENIDO),
        "el resultado no tiene una fila por archivo")
  sumar(volumen == 0, "no se barrio ningun byte")
  causas
}

# Barre todo lo versionado del alcance, haya cambiado o no. 0L pasa, 1L detiene. Con
# `exigir_staged`, ademas, nada puede ir en el commit sin haber pasado por aqui.
compuerta_contenido <- function(raiz = ".", exigir_staged = FALSE) {
  # El mensaje de un error o de un aviso puede citar lo que se estaba leyendo: no se imprimen.
  causas <- tryCatch(suppressWarnings(.revisar_versionado(raiz, exigir_staged)), error = function(e)
    "git no responde, la carpeta no es la raiz de un repositorio o la revision no termino")
  for (causa in causas) cat("Causa: ", causa, ".\n", sep = "")
  detiene <- length(causas) > 0L
  cat("COMPUERTA DE CONTENIDO: ", if (detiene) "DETIENE" else "PASA", "\n", sep = "")
  invisible(if (detiene) 1L else 0L)
}
