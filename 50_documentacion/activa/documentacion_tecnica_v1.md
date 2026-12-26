# Documentación técnica: transparencia_legislativa_chile

> **Creada:** 2026-07-06. **Actualizada:** 2026-12-24 (sesión 27, P-105 y P-94).

## Propósito

Portal estático sobre la actividad de la Cámara de Diputadas y Diputados de Chile. R consolida datos públicos en JSON y GitHub Pages los sirve con una página que solo los lee.

## Arquitectura

```
opendata.camara.cl (XML)        tramitacion.senado.cl (XML)
      |  pasos 32 a 36                |  paso 37
      v                               v
20_insumos/camara/*.rds         20_insumos/senado/*.rds     capturas crudas, con su corte (versionadas)
      |                               |                     + 20_insumos/territorio/*.csv (insumo auditado)
      v                               v
40_salidas/intermedios/*.rds                                tablas con sello de procedencia (no versionadas)
      |  paso 39
      v
40_salidas/json/  ->  docs/data/                            salida canónica y su copia publicada
                         |
                         v
                      docs/index.html en GitHub Pages
```

## Pasos del pipeline (`00_run_all.R`)

| Paso | Archivo | Qué hace |
|---|---|---|
| 32 | `32_extraer_diputados.R` | Integrantes del periodo, incluidos quienes dejaron el cargo (D66): partido vigente, tendencia, distrito y región |
| 33 | `33_extraer_asistencia.R` | Asistencia por persona y sesión, con justificación, y los agregados sobre la ventana de ejercicio (D65) |
| 34 | `34_extraer_votaciones.R` | Voto de cada persona en cada votación; el boletín se lee de `Descripcion` |
| 35 | `35_extraer_proyectos.R` | Mociones de origen Cámara y sus firmantes diputados |
| 36 | `36_extraer_detalle_proyectos.R` | Título, tipo de iniciativa y materias de cada boletín firmado o votado |
| 37 | `37_extraer_tramitacion.R` | Etapa y trámites de cada boletín; si el SIL no responde, hereda la última captura válida (D63) |
| 39 | `39_consolidar_json.R` | Índices, fichas, proyectos y grupos de proyectos en JSON, y su copia en `docs/data/` |

`50_documentacion/andamios/31_explorar_api_camara.R` es un diagnóstico y no corre con el pipeline.

## Fuentes

Base de la Cámara: `https://opendata.camara.cl/camaradiputados/WServices/` (solo HTTPS). El detalle de cada servicio está en `exploracion_api_camara.md` y en `50_catalogo_fuentes_camara.md`.

| Dato | Operación | Nota |
|---|---|---|
| Integrantes | `WSDiputado.asmx/retornarDiputadosPeriodoActual` | Partido: la militancia de mayor `FechaInicio`. Desde fines de 2026 trae también el distrito (D64) |
| Sesiones | `WSSala.asmx/retornarSesionesXAnno` | Solo las celebradas hasta el corte |
| Asistencia | `WSSala.asmx/retornarSesionAsistencia` | `TipoAsistencia` y justificación |
| Votaciones | `WSLegislativo.asmx/retornarVotacionesXAnno` y `retornarVotacionDetalle` | El detalle trae el voto de cada persona |
| Mociones | `WSLegislativo.asmx/retornarMocionesXAnno` y `retornarProyectoLey` | `CamaraOrigen` 1 es la Cámara |
| Tramitación | `tramitacion.senado.cl/wspublico/tramitacion.php` | Bicameral. Desde diciembre de 2026 exige una verificación para navegadores que el pipeline no elude |

## Dominios

- **TipoAsistencia:** `0` no asiste, `1` asiste.
- **OpcionVoto:** `0` en contra, `1` a favor, `2` abstención, `3` dispensado, `4` no vota.
- **CamaraOrigen:** `1` Cámara, `2` Senado.

## Límites de la fuente

| Campo | Qué pasa | Tratamiento |
|---|---|---|
| Tendencia | La API no la trae | `MAPA_PARTIDO_TENDENCIA`, clasificada por el titular. `IND` va sin tendencia por no ser partido; un partido nuevo sale como «Sin clasificar» y el PR semanal lo avisa (D68) |
| Autor y coautor | `Orden` viene en 0 para todos | Todos figuran como firmantes |
| Boletín de una votación | No viene como campo | Se lee de `Descripcion`; si no está, el voto se publica sin proyecto |
| Trámite con año imposible | Error de la fuente (un caso, boletín 18232-25, año 2626) | Se descarta y el JSON del proyecto lo cuenta en `tramites_descartados_por_corte` |
| Nombres en mayúsculas | La API degradó el formato en diciembre de 2026 | Se conserva el nombre que la misma fuente daba antes a ese identificador |
| Sesión sin registro de una persona | La fuente no la lista | `sin_registro`; nunca se imputa |

## JSON publicados (`40_salidas/json/`, con copia en `docs/data/`)

| Archivo | Contenido |
|---|---|
| `indice_diputados.json` | Una fila por persona: datos del selector, tres métricas y su ejercicio del cargo (`asume_el`, `cesa_el`, `cesa_estimada`, `en_ejercicio`) |
| `perfiles/<id>.json` | Bloques `perfil`, `asistencia`, `votaciones`, `proyectos` y `metadatos` |
| `indice_proyectos.json` | Una fila por boletín firmado o votado |
| `proyectos/<boletín>.json` | Detalle, tramitación, autores, votaciones y materias. `metadatos.tramitacion_al` dice de qué corte es la tramitación |
| `indice_grupos.json` | Una fila por terminación de boletín: su rótulo medido (`comision`, con cuántos proyectos lo sostienen), cuántos proyectos y votaciones reúne, y los votos a favor y emitidos de cada tendencia. `comision` es `null` si ninguna reúne a la mayoría |
| `grupos/<terminación>.json` | Lo mismo de un grupo, más sus proyectos y el detalle de cada votación en general. En cada proyecto, `comision` dice dónde partió y `del_grupo`, si es la del rótulo; es `null` si la tramitación disponible no lo consigna |

El sitio usa los de personas y los de grupos. Los de proyectos se publican y ninguna pantalla los muestra todavía.

## Proyectos por comisión (`10_utils/10_grupos_boletin.R`, D73)

- **Grupo:** los boletines con la misma terminación. Es la única vía temática medida que cubre todos los proyectos, y no tiene un catálogo oficial que le dé nombre. Los proyectos son los del corpus: los que firmó o votó alguna persona del portal, no todos los ingresados.
- **Rótulo:** la comisión del primer envío que consigna la tramitación, si más de la mitad de los proyectos del grupo con tramitación disponible partió en ella. Las variantes de un mismo nombre se cuentan juntas por su primera palabra, y la comisión del Senado no se suma a la de la Cámara.
- **Votos:** solo votaciones con `TipoVotacionProyectoLey` «General», desde la instalación del periodo vigente. Un proyecto con normas de quórum simple y otras de quórum especial puede tener dos, y cuentan las dos. Emitidos son a favor, en contra y abstención. Si hay 200 votaciones o más del periodo y ninguna dice «General», el paso 39 se detiene: la fuente cambió. Quien no tiene tendencia asignada se cuenta aparte, en `votos_sin_tendencia`. La tendencia es la del partido actual, también para los votos anteriores a un cambio de militancia.

## Constantes (`10_utils/10_configuracion.R`)

| Constante | Valor | Para qué |
|---|---|---|
| `CORTE_FECHA` | la fija cada refresh | Fecha de los datos y clave de toda captura |
| `ANIO_INICIO_COBERTURA` | `2026` | Primer año que cubre el portal; acumula hasta el año del corte (D67) |
| `DIAS_GRACIA_ANIO_CERRADO` | `30` | Días tras el 31 de diciembre en que un año cerrado se vuelve a descargar |
| `MAX_*_DETALLE` | `Inf` | Topes de extracción; solo se acotan para probar |
| `ESCANOS_CAMARA` | `155` | Piso del control de conteos |
| `MAX_DIPUTADOS_NUEVOS` | `10` | Más ids que eso sin aparecer en el insumo ni en la captura anterior: la fuente cambió la numeración y el paso se detiene |
| `MAX_FALLAS_SEGUIDAS_SIL` | `5` | Fallas seguidas tras las que el paso 37 deja de consultar y hereda |
| `PAUSA_API_SEG` | `0.12` | Pausa entre consultas a la Cámara |

## Controles

- **Caché y sellos:** `con_cache()` guarda la respuesta cruda por corte; cada intermedio lleva el hash de su captura y el orquestador detiene una corrida con intermedios de otro corte.
- **Control de conteos** (`10_diff_conteos.R`): detiene la publicación si falta una persona, una sesión o una votación ya publicada, si desaparece un cese declarado o si bajan los totales de quienes están en las dos versiones (D66, D70).
- **Barrido de contenido** (`10_barrido_contenido.R`): antes del commit del bot recorre todo lo versionado en las capturas, `territorio`, los JSON, su copia publicada y `10_configuracion.R`. Detiene la publicación si encuentra un RUT, un correo, un teléfono o un campo identificador con valor, o si un archivo no se pudo mirar entero. No detecta nombres de personas ni un número suelto sin etiqueta (D72).
- **Workflows:** `refresh-semanal.yml` (lunes, y miércoles si el lunes falló) abre un PR y nunca escribe en `main`; `verificacion.yml` corre las pruebas y el barrido en cada PR de código o de datos.
- **Escritura atómica** (`escribir_atomico()`) en todo artefacto que alimenta otro paso.

Cómo se actualiza el portal: `50_procedimiento_actualizacion.md`.
