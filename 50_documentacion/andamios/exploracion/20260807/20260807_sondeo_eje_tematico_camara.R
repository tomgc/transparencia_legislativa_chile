# =============================================================================
# 20260807_sondeo_eje_tematico_camara.R
# -----------------------------------------------------------------------------
# ANDAMIO DE AUDITORIA (solo lectura sobre el proyecto). Reproduce integramente
# el sondeo de red que respondio la pregunta del EJE TEMATICO del encargo
# 50_documentacion/andamios/50_encargo_auditoria_fuentes_camara_senado.md:
#
#   1. Catalogo de materias: existe, cardinalidad, estabilidad, jerarquia.
#   2. Proyecto -> materia: hay otra via ademas de retornarProyectoLey?
#   3. El hueco: el nodo <Materias> falta o viene vacio?
#   4. Tramitacion y estado: existe operacion de etapas con fechas?
#
# NO toca ningun script del pipeline, ningun JSON publicado ni 20_insumos/camara/.
# Escribe SOLO en 20_insumos/exploracion/20260807/.
#
# Todo identificador usado es REAL: sale de 40_salidas/intermedios/*.rds o lo
# devolvio la propia API en esta corrida. Ninguno fabricado.
#
# Uso:  Rscript 20_insumos/exploracion/20260807/20260807_sondeo_eje_tematico_camara.R
# =============================================================================

ROOT <- rprojroot::find_root(rprojroot::has_file(".here"))
source(file.path(ROOT, "10_utils", "10_utils.R"))
source(file.path(ROOT, "10_utils", "10_configuracion.R"))
suppressPackageStartupMessages(library(dplyr))

DIR  <- file.path(ROOT, "20_insumos", "exploracion", "20260807")
BASE <- "https://opendata.camara.cl/camaradiputados/WServices/"
PAUSA <- 0.3  # cortesia con la API publica

fs::dir_create(DIR)

sep <- function(t) cat("\n", strrep("=", 78), "\n ", t, "\n", strrep("=", 78), "\n", sep = "")

# ---- Una llamada = un GET + un archivo crudo cacheado ------------------------
# Sin reintento en bucle: si falla, se registra y se sigue (regla de amabilidad).
llamar <- function(operacion, params, archivo) {
  r <- tryCatch(
    httr::GET(paste0(BASE, operacion), query = params, httr::timeout(120),
              httr::user_agent("transparencia_legislativa_chile (R; auditoria fuentes publicas)")),
    error = function(e) e)
  if (inherits(r, "error")) {
    cat(sprintf("  [ERROR RED] %s -> %s\n", archivo, conditionMessage(r))); return(NULL)
  }
  b  <- httr::content(r, as = "raw")
  writeBin(b, file.path(DIR, archivo))
  st <- httr::status_code(r)
  cat(sprintf("  [HTTP %s] %-52s %d bytes\n", st, archivo, length(b)))
  Sys.sleep(PAUSA)
  if (st != 200) return(list(status = st, doc = NULL))
  d <- tryCatch({ x <- xml2::read_xml(b); xml2::xml_ns_strip(x); x }, error = function(e) NULL)
  list(status = st, doc = d)
}

# =============================================================================
# 0. DESCRIPTOR DEL SERVICIO
#    ?WSDL devuelve HTTP 500 en los tres servicios listables (2026-08-07); el
#    sustituto de descriptor es el listado .asmx y las paginas .asmx?op=<op>,
#    que traen el esquema de request y de response de cada operacion.
# =============================================================================
sep("0. Descriptores: listados .asmx, WSDL y paginas ?op=")
for (svc in c("WSLegislativo", "WSComunes", "WSSala", "WSDiputado")) {
  llamar(paste0(svc, ".asmx"),      list(), sprintf("listado_%s.html", svc))
  llamar(paste0(svc, ".asmx?WSDL"), list(), sprintf("wsdl_%s.xml", svc))
}
ops_legislativo <- local({
  h <- xml2::read_html(file.path(DIR, "listado_WSLegislativo.html"))
  href <- xml2::xml_attr(xml2::xml_find_all(h, "//a"), "href")
  sort(trimws(sub(".*\\?op=", "", href[grepl("\\?op=", href)])))
})
cat("\noperaciones declaradas por el listado de WSLegislativo:", length(ops_legislativo), "\n")
for (o in ops_legislativo) {
  llamar(paste0("WSLegislativo.asmx?op=", o), list(), sprintf("op_WSLegislativo_%s.html", o))
}

# =============================================================================
# 1. CATALOGO DE MATERIAS
# =============================================================================
sep("1. Catalogo de materias (WSLegislativo.asmx/retornarMaterias, sin parametros)")
r <- llamar("WSLegislativo.asmx/retornarMaterias", list(), "camara_retornarMaterias.xml")
if (!is.null(r$doc)) {
  root <- xml2::xml_root(r$doc)
  ms  <- xml2::xml_find_all(root, "//Materia")
  ids <- xml2::xml_text(xml2::xml_find_all(root, "//Materia/Id"))
  nom <- xml2::xml_text(xml2::xml_find_all(root, "//Materia/Nombre"))
  cat(sprintf("raiz=%s | Materia=%d | Id unicos=%d | Nombre unicos=%d | Id enteros=%d | rango=%s-%s\n",
              xml2::xml_name(root), length(ms), length(unique(ids)), length(unique(trimws(nom))),
              sum(grepl("^[0-9]+$", ids)), min(as.integer(ids)), max(as.integer(ids))))
  cat("formas de nodo Materia observadas:\n")
  print(table(vapply(ms, function(m) paste(xml2::xml_name(xml2::xml_children(m)), collapse = ","), character(1))))
  cat("atributos por nodo Materia (0 = sin jerarquia declarada por atributo):\n")
  print(table(vapply(ms, function(m) length(xml2::xml_attrs(m)), integer(1))))
  saveRDS(data.frame(id = ids, nombre = nom), file.path(DIR, "derivado_catalogo_materias.rds"))

  # Comparacion contra la muestra previa (no es evidencia vigente: se contrasta)
  mp <- file.path(ROOT, "50_documentacion/andamios/muestras/catalogo_materias.xml")
  if (file.exists(mp)) {
    dm <- xml2::read_xml(mp); xml2::xml_ns_strip(dm)
    idm <- xml2::xml_text(xml2::xml_find_all(dm, "//Materia/Id"))
    cat(sprintf("\nmuestra previa: %d Materia | vivo: %d | solo en muestra: %d | solo en vivo: %d\n",
                length(idm), length(ids), length(setdiff(idm, ids)), length(setdiff(ids, idm))))
  }
}

# =============================================================================
# 2 y 3. PROYECTO -> MATERIA POR DOS VIAS, Y FORMA DEL HUECO
#    17 boletines REALES de 40_salidas/intermedios/proyectos_detalle.rds:
#    los 5 con n_materias > 0 (todos los que hay) y 12 con n_materias == 0
#    (muestra sistematica sobre el orden por numero de boletin, seed declarada).
# =============================================================================
sep("2-3. Proyecto -> materia por dos vias, sobre 17 boletines reales")
pd <- readRDS(file.path(ROOT, "40_salidas", "intermedios", "proyectos_detalle.rds"))
con5 <- pd$boletin[pd$n_materias > 0]
set.seed(20260807)
sin <- pd[pd$n_materias == 0, ]
sin <- sin[order(as.integer(sub("-.*", "", sin$boletin))), ]
sin12 <- sin$boletin[round(seq(1, nrow(sin), length.out = 12))]
bols <- c(sin12, con5)
cat("boletines probados (reales, de proyectos_detalle.rds):", paste(bols, collapse = ", "), "\n\n")

sl <- function(b) gsub("[^0-9]", "_", b)
medir <- function(rr) {
  if (is.null(rr) || is.null(rr$doc)) return(list(nodo = NA, n = NA, hijos = NA, nvot = NA, naut = NA))
  ro <- xml2::xml_root(rr$doc)
  list(nodo  = length(xml2::xml_find_all(ro, "//Materias")) > 0,
       n     = length(xml2::xml_find_all(ro, "//Materias/Materia")),
       hijos = paste(xml2::xml_name(xml2::xml_children(ro)), collapse = ","),
       nvot  = length(xml2::xml_find_all(ro, "//Votaciones/VotacionProyectoLey")),
       naut  = length(xml2::xml_find_all(ro, "//Autores/ParlamentarioAutor")))
}
comp <- lapply(bols, function(b) {
  r1 <- llamar("WSLegislativo.asmx/retornarProyectoLey",
               list(prmNumeroBoletin = b), sprintf("pl_%s.xml", sl(b)))
  r2 <- llamar("WSLegislativo.asmx/retornarVotacionesXProyectoLey",
               list(prmNumeroBoletin = b), sprintf("vxpl_%s.xml", sl(b)))
  a <- medir(r1); c2 <- medir(r2)
  data.frame(boletin = b,
             pl_nodo_Materias = a$nodo,  pl_n_materia = a$n,
             vx_nodo_Materias = c2$nodo, vx_n_materia = c2$n,
             pl_n_votacion = a$nvot, pl_n_autor = a$naut,
             md5_identicos = unname(tools::md5sum(file.path(DIR, sprintf("pl_%s.xml", sl(b))))) ==
                             unname(tools::md5sum(file.path(DIR, sprintf("vxpl_%s.xml", sl(b))))))
}) |> bind_rows()
print(comp)
cat(sprintf("\nnodo <Materias> presente: PL %d/%d, VX %d/%d\n",
            sum(comp$pl_nodo_Materias), nrow(comp), sum(comp$vx_nodo_Materias), nrow(comp)))
cat(sprintf("con >=1 <Materia>: PL %d/%d, VX %d/%d | respuestas identicas byte a byte: %d/%d\n",
            sum(comp$pl_n_materia > 0), nrow(comp), sum(comp$vx_n_materia > 0), nrow(comp),
            sum(comp$md5_identicos), nrow(comp)))
cat("\nforma exacta del nodo vacio (primer boletin sin materias):\n")
d0 <- xml2::read_xml(file.path(DIR, sprintf("pl_%s.xml", sl(sin12[1])))); xml2::xml_ns_strip(d0)
cat("  ", as.character(xml2::xml_find_first(d0, "//Materias")), "\n")

# Vias descartadas: el listado anual y la busqueda por Id interno
sep("2-bis. Vias alternativas descartadas")
for (anio in c(ANIO_PROCESO)) {
  rr <- llamar("WSLegislativo.asmx/retornarMocionesXAnno", list(prmAnno = anio),
               sprintf("camara_retornarMocionesXAnno_%d.xml", anio))
  if (!is.null(rr$doc)) {
    ps <- xml2::xml_find_all(rr$doc, "//ProyectoLey")
    cat(sprintf("retornarMocionesXAnno(%d): %d ProyectoLey | con nodo <Materias>: %d | hijos del 1o: %s\n",
                anio, length(ps),
                sum(vapply(ps, function(p) length(xml2::xml_find_all(p, "./Materias")) > 0, logical(1))),
                paste(xml2::xml_name(xml2::xml_children(ps[[1]])), collapse = ",")))
  }
}
# Id interno REAL de un proyecto (lo devolvio la API arriba, campo ProyectoLey/Id)
id_real <- local({ d <- xml2::read_xml(file.path(DIR, sprintf("pl_%s.xml", sl(con5[1]))))
                   xml2::xml_ns_strip(d); texto_nodo(xml2::xml_root(d), "./Id") })
rr <- llamar("WSLegislativo.asmx/retornarProyectoLey", list(prmNumeroBoletin = id_real),
             sprintf("pl_por_id_%s.xml", id_real))
if (!is.null(rr$doc))
  cat(sprintf("retornarProyectoLey con el Id interno '%s' en prmNumeroBoletin -> %d hijos en la raiz\n",
              id_real, length(xml2::xml_children(xml2::xml_root(rr$doc)))))

# =============================================================================
# 2-ter. FRONTERA TEMPORAL DE LA INDEXACION DE MATERIAS
#    Cohortes anuales. Los boletines los devuelve la propia API (listado anual);
#    muestra aleatoria simple con seed declarada.
# =============================================================================
sep("2-ter. Cobertura de materias por anno de ingreso (cohortes)")
set.seed(20260807)
coh <- list(); k <- 0
for (a in c(2016, 2018, 2020, 2021, 2022, 2024, 2026)) {
  N <- if (a %in% c(2016, 2021, 2026)) 25 else 15
  arch <- sprintf("camara_retornarMocionesXAnno_%d.xml", a)
  if (!file.exists(file.path(DIR, arch))) llamar("WSLegislativo.asmx/retornarMocionesXAnno",
                                                 list(prmAnno = a), arch)
  d <- xml2::read_xml(file.path(DIR, arch)); xml2::xml_ns_strip(d)
  bs <- xml2::xml_text(xml2::xml_find_all(d, "//ProyectoLey/NumeroBoletin"))
  cat(sprintf("\nmociones %d en la fuente: %d (muestra n=%d)\n", a, length(bs), N))
  for (b in sample(bs, min(N, length(bs)))) {
    rr <- llamar("WSLegislativo.asmx/retornarProyectoLey", list(prmNumeroBoletin = b),
                 sprintf("coh_pl_%s.xml", sl(b)))
    k <- k + 1
    m <- medir(rr)
    coh[[k]] <- data.frame(cohorte = a, boletin = b, n_materia = m$n, n_vot = m$nvot, n_aut = m$naut)
  }
}
coh <- bind_rows(coh)
saveRDS(coh, file.path(DIR, "derivado_cohortes_materias.rds"))
cat("\nCOBERTURA DE MATERIAS POR ANNO DE INGRESO:\n")
print(coh |> summarise(n_muestra = n(),
                       con_materia = sum(n_materia > 0, na.rm = TRUE),
                       pct = round(100 * sum(n_materia > 0, na.rm = TRUE) / n(), 1),
                       con_votacion = sum(n_vot > 0, na.rm = TRUE), .by = cohorte) |>
        arrange(cohorte) |> as.data.frame())

# =============================================================================
# 4. TRAMITACION Y ESTADO
# =============================================================================
sep("4. Tramitacion: catalogos de tramites y lo que trae cada votacion del proyecto")
for (op in c("retornarTramitesConstitucionales", "retornarTramitesReglamentarios")) {
  rr <- llamar(paste0("WSLegislativo.asmx/", op), list(), sprintf("camara_%s.xml", op))
  if (!is.null(rr$doc)) {
    it <- xml2::xml_children(xml2::xml_root(rr$doc))
    cat(sprintf("%s -> raiz %s, %d items (catalogo de TIPOS, no la etapa de un proyecto)\n",
                op, xml2::xml_name(xml2::xml_root(rr$doc)), length(it)))
    print(data.frame(Id = xml2::xml_attr(it, "Id"), glosa = trimws(xml2::xml_text(it)),
                     hijos = vapply(it, function(x) length(xml2::xml_children(x)), integer(1))))
  }
}
cat("\nTrayectoria de tramites derivable de VotacionProyectoLey (proyecto con mas votaciones de la muestra):\n")
bmax <- comp$boletin[which.max(comp$pl_n_votacion)]
d <- xml2::read_xml(file.path(DIR, sprintf("pl_%s.xml", sl(bmax)))); xml2::xml_ns_strip(d)
vs <- xml2::xml_find_all(d, "//Votaciones/VotacionProyectoLey")
cat(sprintf("boletin %s -> %d VotacionProyectoLey\n", bmax, length(vs)))
print(lapply(vs, function(v) data.frame(
  votacion_id = texto_nodo(v, "./Id"), fecha = texto_nodo(v, "./Fecha"),
  tramite_const_id = attr_nodo(v, "./TramiteConstitucional", "Id"),
  tramite_const = texto_nodo(v, "./TramiteConstitucional"),
  tramite_regl_id = attr_nodo(v, "./TramiteReglamentario", "Id"),
  tramite_regl = texto_nodo(v, "./TramiteReglamentario"),
  tipo = texto_nodo(v, "./TipoVotacionProyectoLey"))) |> bind_rows())
cat("\ncampos observados en VotacionProyectoLey:",
    paste(sort(unique(unlist(lapply(vs, function(v) xml2::xml_name(xml2::xml_children(v)))))), collapse = ", "), "\n")

cat("\nUnion de nodos hijos de la raiz sobre TODAS las respuestas de retornarProyectoLey cacheadas:\n")
fs_pl <- list.files(DIR, pattern = "^(pl_|coh_pl_).*\\.xml$", full.names = TRUE)
fs_pl <- fs_pl[!grepl("pl_por_id_", fs_pl)]
hij <- sort(unique(unlist(lapply(fs_pl, function(x) {
  dd <- xml2::read_xml(x); xml2::xml_ns_strip(dd)
  xml2::xml_name(xml2::xml_children(xml2::xml_root(dd))) }))))
cat("  respuestas:", length(fs_pl), "| nodos:", paste(hij, collapse = ", "), "\n")
cat("  hay 'Estado'?", "Estado" %in% hij, "| 'Tramitacion'?", "Tramitacion" %in% hij,
    "| 'Ley'?", "Ley" %in% hij, "| 'FechaPublicacion'?", "FechaPublicacion" %in% hij, "\n")

# =============================================================================
# 5. CIERRE DE LA CADENA SOBRE EL UNIVERSO PERSISTIDO (sin red)
# =============================================================================
sep("5. Cadena voto -> proyecto -> materia sobre el universo del corte persistido")
votos <- readRDS(file.path(ROOT, "40_salidas", "intermedios", "votos.rds"))
proy  <- readRDS(file.path(ROOT, "40_salidas", "intermedios", "proyectos.rds"))
dip   <- readRDS(file.path(ROOT, "40_salidas", "intermedios", "diputados.rds"))
con_mat <- pd$boletin[pd$n_materias > 0]
cat(sprintf("corte de los intermedios: %s\n", attr(votos, "sello")$corte_fecha))
cat(sprintf("filas de voto: %d | con boletin: %d | con boletin resuelto: %d | con boletin CON materia: %d\n",
            nrow(votos), sum(!is.na(votos$boletin)), sum(votos$boletin %in% pd$boletin, na.rm = TRUE),
            sum(votos$boletin %in% con_mat, na.rm = TRUE)))
cat(sprintf("votaciones: %d | con boletin: %d | con boletin CON materia: %d\n",
            n_distinct(votos$votacion_id), n_distinct(votos$votacion_id[!is.na(votos$boletin)]),
            n_distinct(votos$votacion_id[votos$boletin %in% con_mat])))
cat(sprintf("boletines: %d | con >=1 materia: %d | autores distintos: %d | empalman con padron (%d): %d\n",
            nrow(pd), sum(pd$n_materias > 0), n_distinct(proy$diputado_id), nrow(dip),
            sum(unique(proy$diputado_id) %in% dip$diputado_id)))

sep("FIN. Crudos en 20_insumos/exploracion/20260807/")
