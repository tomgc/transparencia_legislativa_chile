# =============================================================================
# 50_diferencial_p105.R - Que gana y que pierde una version del barrido
# -----------------------------------------------------------------------------
# La escribe la sesion redactora y no se edita durante el encargo. Genera miles de
# textos y cabeceras de csv, los pasa por el modulo nuevo y por los anteriores, y
# cuenta lo que alguna version anterior detectaba y la nueva no. La tercera ronda del
# panel encontro tres defectos que habia abierto la reparacion de la segunda: esto es
# lo que habria mostrado esa perdida.
#
# Uso, desde la raiz del proyecto:
#   Rscript --no-init-file <este archivo> <modulo nuevo> <modulo anterior> [<otro>...]
# Una perdida es prevista si el texto lleva una de las formas de PREVISTAS: las que
# la especificacion pide limpias. Salida: una linea por perdida no prevista y el resumen.
# =============================================================================
source("10_utils/10_locale.R"); asegurar_locale_utf8(); source("10_utils/10_utils.R")
cargar <- function(ruta) { e <- new.env(parent = globalenv()); sys.source(ruta, e); e }
rutas <- commandArgs(TRUE); stopifnot(length(rutas) >= 2L, file.exists(rutas))
modulos <- lapply(rutas, cargar)
ve_texto <- function(m, x) m$.contar(m$.buscar(x)) > 0L
# Las cabeceras van por barrer_contenido() y un archivo de verdad: la funcion interna que las
# mira cambio de argumentos entre versiones.
ve_csv   <- function(m, x) {
  f <- tempfile(fileext = ".csv"); on.exit(unlink(f)); writeBin(charToRaw(enc2utf8(x)), f)
  b <- m$barrer_contenido(f); stopifnot(b$estado != "ilegible")
  c(cabecera = grepl("campo_identificador", b$detectores, fixed = TRUE))
}

# Todo dato va en piezas: este archivo no trae ninguno escrito.
g <- "-"; a <- "@"; c8 <- "17654321"; p8 <- "17.654.321"
dv <- function(n) { d <- rev(as.integer(strsplit(n, "")[[1]])); r <- 11L - sum(d * rep_len(2:7, length(d))) %% 11L; c(0:9, "K", "0")[r + 1L] }
cruzar <- function(...) Reduce(function(x, y) c(outer(x, y, paste0)), list(...))
rut <- cruzar(
  c("RUT", "rut", "Rut", "R.U.T.", "RUN", "r.u.n.", "C\u00e9dula de identidad", "c\u00e9dula", "C.I.", "c.i.", "C.i.", "c.I.", "C. I.", "c. i.", "C. i.", "Rol \u00danico Nacional", "S.A.C.I.", "letra c. I.", "BIP", "c\u00f3digo BIP", "fruto", ""),
  c(" ", ": ", " N\u00b0 ", "\\n", "\\t", "\n", ", ", " (", "=\"", "|"),
  c(c8, p8, paste0(c8, g, dv(c8)), paste0(p8, g, dv(c8)), paste0(p8, " ", g, " ", dv(c8)), paste0(p8, "\\t", g, "\\t", dv(c8)), paste0(c8, "K"), "1.500.000", "$1.500.000", "123456", "2026"))
fono <- cruzar(
  c("Fono", "Tel\u00e9fono", "Tel.", "TEL", "Celular", "Cel.", "m\u00f3vil", "Movil", "trimestre m\u00f3vil", "promedio m\u00f3vil:", "WhatsApp", "telefon\u00eda", "Fax", ""),
  c(" ", ": ", " N\u00b0 ", "\\n", ", ", " ("),
  c("22345678", "2234 5678", "2 2345 6789", "912345678", "9 1234 5678", paste0("+56 9 ", "1234 5678"), paste0("+569", "12345678"), paste0("0056 32 ", "2345678"), paste0("569", "12345678"),
    "(32) 234 5678", "32-2345678", "32.265-4321", "2034 2078", "2234 2078", "98.76.54.32", "22 34 56 78", "22 13 56 78", "45 12 2026", "1.234.567", "223.456.789", "12.345 67.890", "2024-2026", "24/12/2026",
    "2018 2022", "2019 2020 2021", "10-12 2025", "2025 10-12", "10 - 12 (2025)", "24 12 2026", "101.2 102.3 103.1", "101.25 102.31", "99.55 101.2"))
correo <- cruzar(c("", "S\u00edgueme:", "S\u00edgueme:\\n", "x\\t", "\\r\\n", "de "), c("", "maria.perez", "ana", "jos\u00e9", "ana-", "ana\\t", "ana "), paste0(a, c("", " ", "\\t")), c("ejemplo.cl", "maria.perez", "2x.png", "x.cl"))
monto <- cruzar(c("1.500.000", p8, "$1.500.000"), c(" - ", "-", " -", "- "), c("2.000.000", "2 millones", "2,5 millones", "3.5 millones", "5%", "5,3%", "5,3", "5 cupos", "5", "5;7", "5,7", "K", "5 mil", "5 mill\u00f3n", "5.2026", "3 mil", "3,5 millones", "3.5 millones", "3 Mil Sabores", "3\\nMil Sabores", "3%", "3,5%"))
barra <- c("C:\\rut\\archivo 12345678", "docs\\telefono 912345678", "Se pide\\run monto de 1.500.000", "hola\\tel 912345678", "x\\nombre", "\\tRUT 12345678", "\\nFono 912345678", "\\\\nRUT: 12.345.678", "a\\rut: 12345678")
base <- unique(c(rut, fono, correo, monto, barra))
textos <- c(base, sprintf("{\"a\":\"%s\",\"b\":1}", base), sprintf("<a x=\"1\">%s</a>", base), paste0("El texto ", base, " sigue."))

campo <- c("rut", "Direcci\u00f3n", "correo electr\u00f3nico", "nombre")
fila <- function(v, s) paste(v, collapse = s)
csv <- unlist(lapply(campo, function(k) unlist(lapply(c(",", ", ", ";", "; ", "\t"), function(s) c(
  sapply(c("", "id;x", "T\u00edtulo de la planilla", "Tubos de 5\"", "# nota en 2\"", "Uno, dos y tres"), function(t)
    paste(c(if (nzchar(t)) t, fila(c("id", k, "notas"), s), fila(c("1", "x", "y"), s), fila(c("2", "3\"", "z"), s)), collapse = "\n")),
  sapply(c("notas (a; b)", "regi&oacute;n", "a &amp; b", "notas\t", "\"notas, otras\"", "medida 2\""), function(n)
    paste(c(fila(c("id", k, n), s), fila(c("1", "x", "y"), s), fila(c("2", "w", "z"), s)), collapse = "\n")),
  sapply(c("notas (a; b)", "regi&oacute;n"), function(n)
    paste(c(fila(c("id", k, n), s), fila(c("1", "x", "y; z"), s), fila(c("2", "a", "b, c; d"), s)), collapse = "\n")),
  paste0("id", s, "\"", sub("[ ]", " \n", k), " \"", s, "n\n1", s, "x", s, "y"), paste0("id", s, "\"", sub("[ ]", "\r\n", k), "\"", s, "n\r\n1", s, "x", s, "y"),
  paste0("\"id\"", s, "\"", k, "\"", s, "\"n\"\n1", s, "\"a", s, "b\"", s, "c"))))))

# Lo que tiene que salir limpio: anios, meses, fechas y decimales tras una etiqueta de telefono;
# un monto menos una cantidad (si el digito no calza: el del RUT de prueba es 3); una cuenta tras un salto escapado; un inciso; una imagen; un BIP.
PREVISTAS <- paste0("(", paste(c("2018 2022", "2019 2020 2021", "10-12 2025", "2025 10-12", "10 - 12 \\(2025\\)", "24 12 2026",
  "101\\.2 102\\.3 103\\.1", "101\\.25 102\\.31", "99\\.55 101\\.2", "[0-9] ?- ?[012456789](?:[.,][0-9])? ?mil",
  "[0-9] - ?[012456789](?:,[0-9])?%", "[0-9] - 3(?:[.,][0-9])? ?(?:[Mm]il|%)",
  "1\\.500\\.000 ?- ?3(?:[.,][0-9])? ?(?:[Mm]il)", "1\\.500\\.000 -3(?:,[0-9])?%",
  "\\\\[nt]@", "letra c\\. I\\.", "2x\\.png", "BIP[^0-9]"), collapse = "|"), ")")
stopifnot(dv(c8) == "3", dv("1500000") != "3")
# Un modulo anterior que no ve ninguna cabecera no se esta comparando: es un cero falso.
stopifnot(all(vapply(modulos, function(m) sum(vapply(csv, function(x) ve_csv(m, x), NA)) > length(csv) / 3, NA)))
perdidas <- ganancias <- previstas <- de_csv <- 0L
for (tipo in c("texto", "csv")) {
  ve <- if (tipo == "texto") ve_texto else ve_csv
  for (x in if (tipo == "texto") textos else csv) {
    nuevo <- ve(modulos[[1]], x); antes <- Reduce(`|`, lapply(modulos[-1], ve, x))
    if (any(nuevo & !antes)) ganancias <- ganancias + 1L
    if (any(antes & !nuevo)) {
      if (tipo == "texto" && grepl(PREVISTAS, x, perl = TRUE)) previstas <- previstas + 1L else {
        perdidas <- perdidas + 1L; if (tipo == "csv") de_csv <- de_csv + 1L; if (perdidas <= 200L) cat("PERDIDA", tipo, encodeString(x), paste(names(which(antes & !nuevo)), collapse = "+"), "\n") }
    }
  }
}
cat(sprintf("textos %d | cabeceras %d | perdidas previstas %d | perdidas no previstas %d (%d en cabeceras) | ganancias %d\n", length(textos), length(csv), previstas, perdidas, de_csv, ganancias))
quit(save = "no", status = if (perdidas > 0L) 1L else 0L)
