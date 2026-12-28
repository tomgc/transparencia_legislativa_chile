# Portal de Transparencia Legislativa

**[tomgc.github.io/transparencia_legislativa_chile](https://tomgc.github.io/transparencia_legislativa_chile/)**

Qué hace cada diputada y diputado de Chile: su asistencia a las sesiones de sala, cómo votó en cada votación y qué proyectos presentó. Los datos vienen de los servicios públicos de la Cámara y se actualizan cada semana.

El portal también conserva a quienes dejaron el cargo durante el periodo, con la fecha en que lo hicieron y todo lo que registraron mientras lo ejercían.

## Qué contiene

- **Asistencia:** porcentaje de presencia sobre las sesiones de su ejercicio y el detalle sesión por sesión, con las justificaciones que publica la Cámara.
- **Votaciones:** el sentido de cada voto y el proyecto al que corresponde, cuando la fuente permite identificarlo.
- **Proyectos:** las mociones que firmó. La Cámara no distingue autor principal de coautores, así que todos figuran como firmantes.
- **Perfil:** partido, distrito, región y tendencia política.
- **Proyectos por comisión:** cómo votó cada tendencia los proyectos, agrupados por la terminación de su boletín. Cuenta solo la votación en general, la que decide si la Cámara legisla sobre el proyecto. El nombre de cada grupo es la comisión donde parte la mayoría de sus proyectos con tramitación disponible, no un tema oficial.

La **tendencia** no es un dato de la Cámara: es una clasificación propia de cada partido en cinco niveles (izquierda, centroizquierda, centro, centroderecha y derecha). Quien no milita en un partido va sin tendencia. La tabla está en [`10_utils/10_configuracion.R`](10_utils/10_configuracion.R).

El Senado todavía no está incluido.

## De dónde salen los datos

| Fuente | Qué aporta |
|---|---|
| [opendata.camara.cl](https://opendata.camara.cl) | Integrantes, sesiones, asistencia, votaciones y proyectos |
| Sistema de Información Legislativa (`tramitacion.senado.cl`) | Etapa de tramitación de cada proyecto |
| Biblioteca del Congreso Nacional | Distrito y región |

Todos son datos públicos sobre personas en el ejercicio de un cargo público.

## Cómo funciona

Un pipeline en R descarga los datos, los consolida en archivos JSON y GitHub Pages los sirve junto con una página estática. El navegador solo lee esos archivos: no hay servidor ni consultas en vivo.

Cada lunes GitHub Actions corre el pipeline y abre un pull request con los datos nuevos. Si la corrida del lunes falla, el miércoles lo intenta otra vez. Un control compara los conteos con la versión publicada y detiene la publicación si falta alguna persona, sesión o votación ya publicada, o si bajan los totales. El merge lo hace siempre una persona.

Los JSON se pueden usar directamente:

- [`docs/data/indice_diputados.json`](docs/data/indice_diputados.json): una fila por persona.
- `docs/data/perfiles/<id>.json`: la ficha completa de cada una.
- [`docs/data/indice_proyectos.json`](docs/data/indice_proyectos.json) y `docs/data/proyectos/<boletín>.json`: los proyectos que firmaron o votaron.
- [`docs/data/indice_grupos.json`](docs/data/indice_grupos.json) y `docs/data/grupos/<terminación>.json`: esos proyectos, agrupados por la terminación del boletín.

## Cómo correrlo

Requiere R 4.5 o posterior. Desde la raíz del repositorio:

```r
source("00_run_all.R")
run_all()                    # pipeline completo, pasos 32 a 39
run_all(from = 33)           # desde la asistencia
run_all(only = c(34, 39))    # solo votaciones y consolidación
```

Las capturas crudas están versionadas en `20_insumos/`, así que el corte publicado se regenera sin volver a consultar las fuentes. Para actualizar a otra fecha se cambia `CORTE_FECHA`; el detalle está en [`50_procedimiento_actualizacion.md`](50_documentacion/activa/50_procedimiento_actualizacion.md).

Los pasos críticos tienen pruebas que corren sin red, en cada pull request de código o de datos, o a mano:

```bash
Rscript 50_documentacion/andamios/50_verificar_textos_fuente.R
Rscript 50_documentacion/andamios/50_verificar_refresh_p113.R
Rscript 50_documentacion/andamios/50_verificar_registro_pasos.R
Rscript 50_documentacion/andamios/50_verificar_barrido_contenido.R
Rscript 50_documentacion/andamios/50_verificar_grupos_p94.R
```

Antes de publicar un corte, `10_utils/10_barrido_contenido.R` revisa el contenido de todos los archivos de datos que publica y detiene la publicación si encuentra un RUT, un correo, un teléfono o un campo que los identifique, o si no pudo leer algo entero.

## Estructura

| Carpeta | Contenido |
|---|---|
| `00_run_all.R` | Orquestador, punto de entrada único |
| `10_utils/` | Configuración, cliente de las API, caché, control de conteos, barrido de contenido y agrupación de proyectos por comisión |
| `20_insumos/` | Capturas crudas de las fuentes, con su fecha de corte |
| `30_procesamiento/` | Pasos 32 a 37 (extracción) y 39 (consolidación) |
| `40_salidas/json/` | JSON producidos por el pipeline |
| `docs/` | El sitio que publica GitHub Pages |
| `50_documentacion/` | Documentación, decisiones y pruebas |

## Más documentación

- [`documentacion_tecnica_v1.md`](50_documentacion/activa/documentacion_tecnica_v1.md): arquitectura, fuentes y límites de los datos.
- [`exploracion_api_camara.md`](50_documentacion/activa/exploracion_api_camara.md): qué entrega cada servicio de la Cámara.
- [`decisiones/`](50_documentacion/activa/decisiones): por qué el portal funciona como funciona.
- `CLAUDE.md`: contrato operativo del repositorio.
- `POLITICA_PROYECTO.md` y `SETTINGS_Y_PROMPTS_OPERACIONALES.md`, en `50_documentacion/activa/`: gobernanza del proyecto.
