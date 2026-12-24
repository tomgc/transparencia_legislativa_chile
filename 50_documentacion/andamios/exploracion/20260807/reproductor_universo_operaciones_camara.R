# =============================================================================
# reproductor_universo_operaciones_camara.R
# -----------------------------------------------------------------------------
# Re-deriva, SOLO desde los descriptores WSDL cacheados en este mismo directorio,
# el universo de operaciones que expone la API de la Camara de Diputadas y
# Diputados. No sale a la red: los crudos ya estan aqui (wsdl_*.xml, ops_*.html).
# Para volver a bajarlos: GET <base><servicio>.asmx?wsdl  (ver seccion 0).
#
# Descriptores usados (5 servicios):
#   https://opendata.camara.cl/camaradiputados/WServices/WSSala.asmx?wsdl
#   https://opendata.camara.cl/camaradiputados/WServices/WSDiputado.asmx?wsdl
#   https://opendata.camara.cl/camaradiputados/WServices/WSLegislativo.asmx?wsdl
#   https://opendata.camara.cl/camaradiputados/WServices/WSComision.asmx?wsdl
#   https://opendata.camara.cl/wscamaradiputados.asmx?WSDL          (servicio legado)
# =============================================================================

# Se corre desde este mismo directorio: Rscript reproductor_universo_operaciones_camara.R
CACHE <- "."
if (!file.exists(file.path(CACHE, "wsdl_WSSala.xml")))
  stop("Corre este script desde 20_insumos/exploracion/20260807/ (no encuentra wsdl_WSSala.xml).")

L  <- function(n) sprintf("*[local-name()='%s']", n)
ln <- function(x, p) xml2::xml_find_all(x, p)

ARCHIVOS <- c(WSSala            = "wsdl_WSSala.xml",
              WSDiputado        = "wsdl_WSDiputado.xml",
              WSLegislativo     = "wsdl_WSLegislativo.xml",
              WSComision        = "wsdl_WSComision.xml",
              wscamaradiputados = "wsdl_wscamaradiputados.xml")

# ---- 1. Universo de operaciones y firmas ------------------------------------
inventario <- list(); meta <- list()
for (svc in names(ARCHIVOS)) {
  f <- file.path(CACHE, ARCHIVOS[[svc]])
  d <- xml2::read_xml(f); r <- xml2::xml_root(d)

  pts <- ln(r, paste0("./", L("portType")))
  ops_pt <- lapply(pts, function(p) xml2::xml_attr(ln(p, paste0("./", L("operation"))), "name"))
  ops <- sort(unique(unlist(ops_pt)))

  cts <- ln(r, paste0(".//", L("schema"), "/", L("complexType")))
  nom_ct <- xml2::xml_attr(cts, "name")

  # campos propios + heredados por complexContent/extension
  campos_de <- function(tn, visto = character(0)) {
    tn <- sub("^[^:]*:", "", tn)
    if (tn %in% visto) return(character(0))
    i <- which(nom_ct == tn); if (!length(i)) return(character(0))
    nodo <- cts[[i[1]]]
    base <- xml2::xml_attr(ln(nodo, paste0(".//", L("extension"))), "base")
    heredados <- character(0)
    for (b in stats::na.omit(base))
      if (sub("^[^:]*:", "", b) %in% nom_ct)
        heredados <- c(heredados, campos_de(b, c(visto, tn)))
    els <- ln(nodo, paste0(".//", L("element")))
    atr <- ln(nodo, paste0(".//", L("attribute")))
    c(heredados,
      vapply(els, function(e) sprintf("%s:%s", xml2::xml_attr(e, "name"),
                                      sub("^tns:", "", xml2::xml_attr(e, "type"))), character(1)),
      vapply(atr, function(e) sprintf("@%s:%s", xml2::xml_attr(e, "name"),
                                      xml2::xml_attr(e, "type")), character(1)))
  }

  els_schema <- ln(r, paste0(".//", L("schema"), "/", L("element")))
  nom_el <- xml2::xml_attr(els_schema, "name")

  for (op in ops) {
    ein  <- els_schema[which(nom_el == op)]
    eout <- els_schema[which(nom_el == paste0(op, "Response"))]
    par <- character(0)
    if (length(ein)) {
      pp <- ln(ein[[1]], paste0(".//", L("element")))
      par <- vapply(pp, function(p) sprintf("%s : %s (minOccurs=%s)",
                      xml2::xml_attr(p, "name"), xml2::xml_attr(p, "type"),
                      xml2::xml_attr(p, "minOccurs")), character(1))
    }
    tipo_ret <- NA_character_; nom_ret <- NA_character_
    if (length(eout)) {
      rr <- ln(eout[[1]], paste0(".//", L("element")))
      if (length(rr)) { nom_ret <- xml2::xml_attr(rr[[1]], "name")
                        tipo_ret <- sub("^tns:", "", xml2::xml_attr(rr[[1]], "type")) }
    }
    # tipo de fila: si el retorno es una coleccion, la fila es su elemento hijo
    c1 <- campos_de(tipo_ret)
    tipo_fila <- tipo_ret
    if (length(c1) == 1 && grepl(":", c1)) {
      hijo <- sub("^.*:", "", c1)
      if (hijo %in% nom_ct) { tipo_fila <- hijo }
    }
    inventario[[length(inventario) + 1]] <- data.frame(
      servicio = svc, operacion = op, n_par = length(par),
      parametros = if (length(par)) paste(par, collapse = " ; ") else "(sin parametros)",
      tipo_retorno = tipo_ret, tipo_fila = tipo_fila,
      campos_fila = paste(campos_de(tipo_fila), collapse = ", "),
      stringsAsFactors = FALSE)
  }

  meta[[svc]] <- data.frame(servicio = svc, archivo = ARCHIVOS[[svc]],
    bytes = file.info(f)$size, targetNamespace = xml2::xml_attr(r, "targetNamespace"),
    endpoint = unique(xml2::xml_attr(ln(r, paste0(".//", L("address"))), "location"))[1],
    n_portType = length(pts), n_ops = length(ops),
    n_complexType = length(cts),
    n_simpleType = length(ln(r, paste0(".//", L("schema"), "/", L("simpleType")))),
    n_enumeration = length(ln(r, paste0(".//", L("enumeration")))),
    n_documentation = length(ln(r, paste0(".//", L("documentation")))),
    stringsAsFactors = FALSE)
}
inv <- do.call(rbind, inventario)
met <- do.call(rbind, meta)

# ---- 2. Operaciones EN USO por el pipeline ----------------------------------
RAIZ <- file.path(CACHE, "..", "..", "..")
usadas <- list()
for (s in c("32_extraer_diputados.R","33_extraer_asistencia.R","34_extraer_votaciones.R",
            "35_extraer_proyectos.R","36_extraer_detalle_proyectos.R","39_consolidar_json.R")) {
  fp <- file.path(RAIZ, "30_procesamiento", s)
  if (!file.exists(fp)) next
  Lx <- readLines(fp, warn = FALSE)
  for (i in grep("descargar_xml_camara\\s*\\(", Lx)) {
    m <- regmatches(Lx[i], regexpr('descargar_xml_camara\\s*\\(\\s*"[^"]+"', Lx[i]))
    if (!length(m)) next
    ruta <- sub('"$', "", sub('.*\\("', "", m))
    usadas[[length(usadas) + 1]] <- data.frame(script = s, linea = i,
      servicio = sub("\\.asmx/.*$", "", ruta), operacion = sub("^.*\\.asmx/", "", ruta),
      stringsAsFactors = FALSE)
  }
}
uso <- do.call(rbind, usadas)
agg <- aggregate(script ~ servicio + operacion, data = uso,
                 FUN = function(x) paste(sort(unique(x)), collapse = ", "))
inv$estado <- ifelse(paste(inv$servicio, inv$operacion) %in% paste(agg$servicio, agg$operacion),
                     "EN USO", "NO USADA")
inv$script_que_la_invoca <- agg$script[match(paste(inv$servicio, inv$operacion),
                                             paste(agg$servicio, agg$operacion))]

# ---- 3. Denominador declarado ----------------------------------------------
cat("\n===== METADATOS POR DESCRIPTOR =====\n"); print(met, row.names = FALSE)
cat("\n===== DENOMINADOR =====\n"); print(table(inv$servicio))
cat(sprintf("Servicios con descriptor: %d\n", nrow(met)))
cat(sprintf("Operaciones totales: %d\n", nrow(inv)))
cat(sprintf("  bajo /camaradiputados/WServices/ : %d\n", sum(inv$servicio != "wscamaradiputados")))
cat(sprintf("  en el legado /wscamaradiputados.asmx : %d\n", sum(inv$servicio == "wscamaradiputados")))
cat(sprintf("EN USO por el pipeline: %d (lineas de invocacion: %d)\n",
            sum(inv$estado == "EN USO"), nrow(uso)))
cat(sprintf("NO USADAS: %d\n", sum(inv$estado == "NO USADA")))
cat(sprintf("simpleType en total: %d | enumeration: %d | documentation: %d\n",
            sum(met$n_simpleType), sum(met$n_enumeration), sum(met$n_documentation)))

utils::write.csv(inv, file.path(CACHE, "derivado_universo_operaciones_camara.csv"),
                 row.names = FALSE, fileEncoding = "UTF-8")
utils::write.csv(met, file.path(CACHE, "derivado_metadatos_descriptores_camara.csv"),
                 row.names = FALSE, fileEncoding = "UTF-8")
cat("\nEscritos: derivado_universo_operaciones_camara.csv y derivado_metadatos_descriptores_camara.csv\n")
