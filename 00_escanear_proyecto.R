# =============================================================================
# 00_escanear_proyecto.R (v6)
# -----------------------------------------------------------------------------
# Propósito: Generar snapshot de la estructura del proyecto (raíz de código).
#            Output dual: .txt para histórico local, .md para adjuntar a chat.
#            Mantiene solo los 2 snapshots sellados más recientes (poda
#            atómica, ver POLITICA_PROYECTO.md sección 7.4).
# Alcance:   SOLO la raíz de código. Jamás escanea la raíz de datos externa
#            (OneDrive): el snapshot se versiona en Git y mapear el data root
#            filtraría nombres de archivos con información sensible.
# Disparadores:
#   1. Al abrir sesión nueva.
#   2. Después de reorganizar estructura.
#   3. Antes de cerrar sesión.
#   4. Cuando un agente pierde referencia de dónde están los archivos.
# Output (en 50_documentacion/estructura/):
#   - YYYYMMDD_HHMMSS_estructura.txt / .md   (snapshots sellados, retención 2)
#   - estructura_actual.txt / .md            (aliases, nunca se podan)
#
# v4: instala la guarda de locale (POLITICA §5.2bis). Este script es un punto
#     de entrada propio: no pasa por 10_utils/10_configuracion.R y sin embargo
#     escribe texto acentuado ("Raíz", "Fecha", "CONTEO POR EXTENSIÓN", los
#     glifos del árbol). Corrido desde un shell sin locale escribía el snapshot
#     con todo eso escapado, sin error visible, que es exactamente la condición
#     que §5.2bis prohíbe.
#
# v5: la línea Raíz de las salidas lleva solo el nombre de la carpeta del
#     proyecto (basename), no la ruta absoluta de la estación: el snapshot
#     se versiona y la ruta traía la carpeta personal (B-17 de
#     slep_ficha_establecimiento).
#
# v6 (2026-12-07, encargo 20261204_e4a1_versionado_kit): lista solo lo que
#     git da por versionable (`git ls-files -c -o --exclude-standard`) y
#     que existe en el disco; antes recorría el disco y el snapshot, que se
#     versiona, nombraba archivos ignorados (B4 del criterio único de
#     versionado, POLITICA_PROYECTO.md §3). Cada
#     snapshot trae una línea de marca `Fuente` después de `Total`; la poda
#     conserva los dos sellos más recientes con marca y poda todo sellado
#     sin ella. Fuera de un árbol de trabajo de git, o sin git en el PATH,
#     aborta con stop() antes de escribir nada.
# =============================================================================

# ---- Auto-instalación -------------------------------------------------------
paquetes_requeridos <- c("fs", "rprojroot")
paquetes_faltantes <- paquetes_requeridos[
  !sapply(paquetes_requeridos, requireNamespace, quietly = TRUE)
]
if (length(paquetes_faltantes) > 0) install.packages(paquetes_faltantes)

library(fs)

# ---- Anclaje del root -------------------------------------------------------
ROOT <- rprojroot::find_root(
  criterion = rprojroot::has_file(".here") |
              rprojroot::is_rstudio_project |
              rprojroot::is_git_root
)

# ---- Guarda de locale (POLITICA §5.2bis) ------------------------------------
# Va aquí y no más abajo: después del anclaje, porque necesita ROOT, y antes de
# cualquier lectura o escritura, porque un bootstrap posterior protegería los
# literales de este archivo pero no los usos anteriores a él.
# Se usa file.path(ROOT, ...) y no here::here() a propósito: este script puede
# invocarse con el working directory fuera del proyecto, y ROOT ya está anclado
# por rprojroot dos líneas más arriba.
ruta_guarda <- file.path(ROOT, "10_utils", "10_locale.R")

if (!file.exists(ruta_guarda)) {
  stop(
    "[ locale ] ABORTADO en 00_escanear_proyecto.R: el proyecto no tiene la\n",
    "  guarda de locale en 10_utils/10_locale.R.\n",
    "  Ruta buscada: ", ruta_guarda, "\n",
    "  Consecuencia de seguir: el snapshot se escribiría con todo el texto\n",
    "  acentuado escapado como <c3><a1> (Raíz, Fecha, los glifos del árbol),\n",
    "  sin error visible.\n",
    "  Remedio: copiar herramientas_dev/plantillas/10_locale.R a\n",
    "  10_utils/10_locale.R e invocar asegurar_locale_utf8() como primera\n",
    "  línea ejecutable de 10_utils/10_configuracion.R (POLITICA §5.2bis).",
    call. = FALSE
  )
}

source(ruta_guarda)
asegurar_locale_utf8("00_escanear_proyecto.R")

# ---- Precondición: git (v6) -------------------------------------------------
# La lista de archivos sale de git; sin git, o con ROOT fuera de un árbol de
# trabajo, no hay lista confiable. Aborta con stop() (no quit(): el scaffold
# carga este script con source()) y antes de crear carpeta o archivo alguno.
if (!nzchar(Sys.which("git"))) {
  stop(
    "[ escaner ] ABORTADO en 00_escanear_proyecto.R: no hay git en el PATH.\n",
    "  La v6 lista solo lo que git da por versionable.",
    call. = FALSE
  )
}
dentro_de_git <- suppressWarnings(system2(
  "git", c("-C", shQuote(ROOT), "rev-parse", "--is-inside-work-tree"),
  stdout = TRUE, stderr = FALSE
))
if (!(length(dentro_de_git) == 1L && identical(as.vector(dentro_de_git), "true"))) {
  stop(
    "[ escaner ] ABORTADO en 00_escanear_proyecto.R: la raiz del proyecto no\n",
    "  esta dentro de un repositorio git. Correr el escaner despues de git init.",
    call. = FALSE
  )
}

# ---- Configuración ----------------------------------------------------------
# POLITICA §7.2: node_modules/, packrat/ y venv/ se excluyen junto con las de
# siempre. Incluirlos infla el conteo hasta volverlo inútil (evidencia medida:
# 461 archivos declarados donde slep_aprendizajes_ep tiene 289).
EXCLUIR <- c(".git", "renv", ".Rproj.user", ".quarto",
             "node_modules", "packrat", "venv")
INCLUIR_ARCHIVO <- FALSE      # Cambiar a TRUE para incluir _archivo/ en el escaneo.
RETENCION_SNAPSHOTS <- 2      # Timestamps sellados a conservar (cada uno = par .txt/.md).

# Regex de exclusión con límites de componente de ruta: evita falsos positivos
# (ej. ".git" como subcadena dentro de otros nombres) y escapa los puntos.
REGEX_EXCLUIR <- sprintf(
  "(^|/)(%s)(/|$)",
  paste(gsub("\\.", "\\\\.", EXCLUIR), collapse = "|")
)
REGEX_ARCHIVO <- "(^|/)_archivo(/|$)"
REGEX_SNAPSHOT_SELLADO <- "^\\d{8}_\\d{6}_estructura\\.(txt|md)$"

# Marca de la v6: una línea idéntica en todo snapshot, justo después de la
# línea Total. Va sin tilde a propósito: es una cadena de búsqueda fija (la
# leen la poda de este script y plantillas/98_alinear_gitignore.R).
MARCA_TXT <- " Fuente: git ls-files -c -o --exclude-standard (escaner v6)"
MARCA_MD <- "- **Fuente:** `git ls-files -c -o --exclude-standard` (escaner v6)"

# ---- Función: archivos versionables (v6) -----------------------------------
# Rutas relativas a ruta_base que git da por versionables (en el índice o sin
# rastrear y no ignoradas), que existen en el disco como archivo regular y
# que no tienen un componente en EXCLUIR, un componente que empieza por "."
# (como dir_ls(all = FALSE) en la v5) ni, si INCLUIR_ARCHIVO es FALSE,
# _archivo/. La salida de git va separada por NUL y se lee por bytes.
listar_versionables <- function(ruta_base) {
  salida <- tempfile("escaner_ls_")
  on.exit(unlink(salida), add = TRUE)
  estado <- suppressWarnings(system2(
    "git", c("-C", shQuote(ruta_base), "-c", "core.quotePath=false",
             "ls-files", "-z", "-c", "-o", "--exclude-standard"),
    stdout = salida, stderr = FALSE
  ))
  if (!identical(as.integer(estado), 0L)) {
    stop("[ escaner ] ABORTADO en 00_escanear_proyecto.R: git ls-files fallo ",
         "(codigo ", estado, ").", call. = FALSE)
  }
  crudo <- readBin(salida, "raw", n = max(file.info(salida)$size, 0))
  if (length(crudo) == 0L) return(character(0))
  fin <- which(crudo == as.raw(0L))
  ini <- c(1L, utils::head(fin, -1L) + 1L)
  rutas <- vapply(seq_along(fin), function(i) {
    if (fin[i] <= ini[i]) return("")
    rawToChar(crudo[ini[i]:(fin[i] - 1L)])
  }, character(1))
  Encoding(rutas) <- "UTF-8"
  rutas <- unique(rutas[nzchar(rutas)])

  componentes <- strsplit(rutas, "/", fixed = TRUE)
  fuera <- vapply(componentes, function(p) {
    any(p %in% EXCLUIR) || any(startsWith(p, ".")) ||
      (!INCLUIR_ARCHIVO && any(p == "_archivo"))
  }, logical(1))
  rutas <- rutas[!fuera]
  rutas[file_test("-f", file.path(ruta_base, rutas))]
}

# ---- Función: carpetas de la lista (v6) ------------------------------------
# Las carpetas que contienen al menos un archivo listado, a cualquier
# profundidad, sin contar la raíz.
carpetas_de <- function(rutas) {
  todas <- character(0)
  d <- unique(dirname(rutas))
  d <- d[d != "."]
  while (length(d) > 0L) {
    todas <- union(todas, d)
    d <- unique(dirname(d))
    d <- d[d != "."]
  }
  todas
}

# ---- Función: formatear tamaño legible -------------------------------------
formato_tamano <- function(bytes) {
  if (is.na(bytes) || bytes == 0) return("0B")
  unidades <- c("B", "K", "M", "G")
  exp <- min(floor(log(bytes, 1024)), length(unidades) - 1)
  sprintf("%.2f%s", bytes / (1024 ^ exp), unidades[exp + 1])
}

# ---- Función: construir árbol recursivo ------------------------------------
# v6: el árbol sale de la lista de listar_versionables() (rutas relativas a
# ruta_base), no del disco; una carpeta aparece si contiene algún archivo
# listado.
construir_arbol <- function(rutas, ruta_base, prefijo = "") {
  es_dir <- grepl("/", rutas, fixed = TRUE)
  primero <- sub("/.*$", "", rutas)

  # Ordenar: carpetas primero, luego archivos, alfabéticamente dentro de cada grupo.
  carpetas <- sort(unique(primero[es_dir]))
  archivos <- sort(rutas[!es_dir])

  lineas <- character()
  for (carpeta in carpetas) {
    lineas <- c(lineas, paste0(prefijo, "├── ", carpeta, "/"))
    hijas <- sub("^[^/]*/", "", rutas[es_dir & primero == carpeta])
    sub_lineas <- construir_arbol(hijas, path(ruta_base, carpeta), paste0(prefijo, "│   "))
    lineas <- c(lineas, sub_lineas)
  }
  for (nombre in archivos) {
    tamano <- formato_tamano(file_info(path(ruta_base, nombre))$size)
    lineas <- c(lineas, sprintf("%s├── %s    [%s]", prefijo, nombre, tamano))
  }
  lineas
}

# ---- Función: conteo por extensión -----------------------------------------
conteo_extensiones <- function(rutas) {
  exts <- tools::file_ext(rutas)
  exts[exts == ""] <- "(sin extensión)"
  sort(table(exts), decreasing = TRUE)
}

# ---- Función: generar contenido en formato dado ---------------------------
generar_contenido <- function(ruta_base, formato = "txt") {
  fecha <- format(Sys.time(), "%Y-%m-%d %H:%M:%S")
  # v6: una sola lista, la de git, para el árbol, el total y el conteo.
  todos_archivos <- listar_versionables(ruta_base)
  todas_carpetas <- carpetas_de(todos_archivos)
  arbol <- construir_arbol(todos_archivos, ruta_base)
  extensiones <- conteo_extensiones(todos_archivos)

  if (formato == "md") {
    # Versión Markdown — optimizada para adjuntar a chat.
    out <- c(
      "# Estructura del proyecto",
      "",
      paste0("- **Raíz:** `", basename(ruta_base), "`"),
      paste0("- **Fecha:** ", fecha),
      paste0("- **Total:** ", length(todas_carpetas), " carpetas, ",
             length(todos_archivos), " archivos"),
      MARCA_MD,
      "",
      "## Árbol",
      "",
      "```",
      arbol,
      "```",
      "",
      "## Conteo por extensión",
      "",
      "| Extensión | Cantidad |",
      "|-----------|----------|"
    )
    for (i in seq_along(extensiones)) {
      out <- c(out, sprintf("| `.%s` | %d |", names(extensiones)[i], extensiones[i]))
    }
  } else {
    # Versión TXT — histórico local.
    out <- c(
      strrep("=", 60),
      " ESTRUCTURA DEL PROYECTO",
      paste0(" Raíz: ", basename(ruta_base)),
      paste0(" Fecha: ", fecha),
      paste0(" Total: ", length(todas_carpetas), " carpetas, ",
             length(todos_archivos), " archivos"),
      MARCA_TXT,
      strrep("=", 60),
      "",
      arbol,
      "",
      strrep("=", 60),
      " CONTEO POR EXTENSIÓN",
      strrep("=", 60),
      ""
    )
    for (i in seq_along(extensiones)) {
      out <- c(out, sprintf("  .%-15s %3d", names(extensiones)[i], extensiones[i]))
    }
  }
  out
}

# ---- Función: poda atómica de snapshots sellados ---------------------------
# Conserva solo los RETENCION_SNAPSHOTS timestamps más recientes (cada uno con
# su par .txt/.md). Los aliases estructura_actual.* no calzan con el patrón y
# por lo tanto nunca se podan. Cualquier archivo fuera del patrón no se toca.
# v6: solo cuentan los sellos cuyos dos archivos traen la marca; todo sellado
# sin la marca (o de un sello incompleto) se poda, sea cual sea su sello.
trae_marca <- function(archivo) {
  marca <- if (grepl("\\.md$", archivo)) MARCA_MD else MARCA_TXT
  any(readLines(archivo, warn = FALSE, encoding = "UTF-8") == marca)
}

podar_snapshots <- function(carpeta_destino) {
  archivos <- dir_ls(carpeta_destino, type = "file")
  sellados <- archivos[grepl(REGEX_SNAPSHOT_SELLADO, basename(archivos))]
  if (length(sellados) == 0) return(invisible(0L))

  ts_de_cada <- substr(basename(sellados), 1, 15)       # "YYYYMMDD_HHMMSS"
  con_marca <- vapply(sellados, trae_marca, logical(1))
  ts_unicos <- unique(ts_de_cada)
  ts_marcados <- ts_unicos[vapply(ts_unicos, function(t) {
    del_sello <- ts_de_cada == t
    sum(del_sello) == 2L && all(con_marca[del_sello])
  }, logical(1))]
  ts_conservar <- utils::head(sort(ts_marcados, decreasing = TRUE), RETENCION_SNAPSHOTS)

  a_borrar <- sellados[!ts_de_cada %in% ts_conservar]
  if (length(a_borrar) == 0) return(invisible(0L))
  file_delete(a_borrar)
  for (f in a_borrar) cat(sprintf("  Podado:   %s\n", f))
  invisible(length(a_borrar))
}

# ---- Ejecución principal ----------------------------------------------------
ejecutar_escaneo <- function() {
  carpeta_destino <- path(ROOT, "50_documentacion", "estructura")
  dir_create(carpeta_destino)

  ts <- format(Sys.time(), "%Y%m%d_%H%M%S")

  # 1) Escribir snapshots sellados y 2) actualizar aliases.
  #    Si cualquier escritura falla, el error aborta ANTES de la poda:
  #    una corrida fallida nunca destruye el histórico existente.
  for (fmt in c("txt", "md")) {
    contenido <- generar_contenido(ROOT, formato = fmt)

    archivo_snapshot <- path(carpeta_destino,
                             sprintf("%s_estructura.%s", ts, fmt))
    writeLines(contenido, archivo_snapshot)

    archivo_actual <- path(carpeta_destino, sprintf("estructura_actual.%s", fmt))
    writeLines(contenido, archivo_actual)

    cat(sprintf("  Generado: %s\n", archivo_snapshot))
    cat(sprintf("  Generado: %s\n", archivo_actual))
  }

  # 3) Solo después de escritura exitosa: podar el excedente.
  podar_snapshots(carpeta_destino)

  invisible(TRUE)
}

# Ejecutar al hacer source().
ejecutar_escaneo()
