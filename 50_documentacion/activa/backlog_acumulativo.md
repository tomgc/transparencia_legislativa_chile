# Backlog acumulativo — transparencia_legislativa_chile

> Memoria de largo plazo del proyecto (POLITICA §10, SETTINGS §2.2.5). En cada
> cierre se copia integro y se agregan las entradas nuevas al final; jamas se
> reescriben, resumen ni renumeran entradas anteriores. Numeracion global
> permanente. Extraido a este archivo en el segundo cierre (sesion 2); en el
> primer cierre (v01) vivia embebido en el traspaso.
>
> **Nota de consolidacion diferida (sesion 12, 2026-07-25).** Este archivo estuvo
> cerrado en v06 (entradas 1-23) durante cinco sesiones. Las sesiones 7 a 11 se
> incorporan aqui de una vez, en la sesion 12, a partir de sus fuentes:
> `backlog_entradas_sesion_7.md` (entradas 24-26, ya numeradas ahi y copiadas
> verbatim) y los traspasos `v08`, `v09`, `v10` y `v11` (§4 y §5 de cada uno). La
> deuda de memoria queda saldada: no hay sesiones pendientes de incorporar. El
> archivo de trabajo `backlog_entradas_sesion_7.md` queda superado por esta
> consolidacion y se retira del canonico en el mismo commit que la incorpora
> (su contenido vive aqui y su historia, en Git).

## Objetivo del proyecto

Portal de transparencia legislativa del Congreso de Chile, serverless, alojado
en GitHub Pages. R consolida datos publicos del Congreso en JSON estaticos que
un dashboard estatico visualiza en el navegador, sin backend. El dashboard
prioritario muestra, por parlamentario: asistencia a sesiones, proyectos
presentados, proyectos votados y sentido del voto, y perfil. Segmentaciones:
camara, partido, tendencia, region/distrito. Producido con R (Positron) desde
2026. Fase 1 cubre solo la Camara de Diputadas y Diputados; el alcance objetivo
del proyecto es el Congreso completo (Camara + Senado), reconocido en sesion 4
(entrada 19), pendiente de disenar.

## Nota metodologica

Un "cambio" es una solicitud distinguible del titular (no las acciones tecnicas
que la implementan). No cuentan los errores del asistente corregidos de
inmediato; si cuentan los bugfixes reportados por el titular. Clasificacion por
intencion primaria. Fuente del conteo: traspasos y logs de la sesion.

## Clasificacion tematica

| Categoria | N | % | Descripcion / ejemplo |
|-----------|---|---|-----------------------|
| infraestructura | 12 | 13,5 | scaffold, estructura canonica, utils, config; fix de la clave de cache (tope); corte temporal explicito (CORTE_FECHA); sello de procedencia de los intermedios; arreglo del sello desalineado de los intermedios (P-62); guarda de autorregeneracion en el orquestador (P-65); contrato temporal de la captura con guarda, registro y reporte (P-74, D31); guarda de locale UTF-8 en cuatro puntos de arranque (P-59, D34, D35); registro del paso 37 en las tres estructuras del runner y verificacion del escape temporal en el escenario del cron (P-86, P-90) 
| extraccion de datos | 8 | 9,0 | pipeline de extraccion de la Camara (31-35); corrida del anno completo; detalle de proyectos (36); Capa 2 territorial (crosswalk + join en el 32); Capa 3 de asistencia simetrica (serie nominal, justificacion, dos ambitos); retiro del bloque legacy del 33 y de su descarga duplicada; captura cruda del 36 en XML y rescate del nodo Votaciones (P-63) 
| consolidacion/salida | 5 | 5,6 | fusion a JSON (39) + orquestador; enriquecimiento de perfiles (contenido + trazabilidad); retiro del contrato legacy de asistencia del JSON publicado 
| interfaz/dashboard | 7 | 7,9 | dashboard estatico Fase 2; enriquecimiento visual (metricas, materias, voto->proyecto); toggle del historial de votos; celda de region que lee el dato; frontend de la Capa 3 de asistencia en la ficha (dos ambitos, sin_registro, tabla de sesiones) 
| diagnostico/exploracion | 19 | 21,3 | diagnostico insumos-first del contenido legible y del join voto->proyecto; exploracion API Senado v02 (backend con ids estables); asistencia nominal por sesion (H1-bis); esquema de la Camara y contrato de datos comun; auditoria adversarial de cobertura del web service de la Camara; diagnostico de brecha entre proposito declarado y entregado; cierre de P-56 (el `+0` entre cortes es real); comprobacion de la republicacion de Pages por identidad de md5; medicion del conflicto entre los dos PRs abiertos; auditoria de fuentes Camara/Senado con panel adversarial (P-61); medicion de la llave directa voto -> proyecto por votacion_id; medicion del contrato temporal del nodo Votaciones y de los seis intermedios (P-74 acto a); sondeo de las cuatro vias derivadas del eje tematico con panel adversarial y prueba de no degeneracion (P-92) 
| documentacion | 12 | 13,5 | README, CLAUDE.md, doc tecnica, exploracion API; precision del invariante R-only; consolidacion del backlog de las sesiones 7 a 11; correccion de la glosa del frontend que citaba el campo retirado; cierre de P-52 (auditoria de apertura #3); encargo de auditoria de fuentes Camara/Senado; ampliacion de ese encargo al eje tematico (P-61 v2); D31 materializada como archivo de decision (P-78) 
| decision metodologica | 4 | 4,5 | mapa partido->tendencia (diferido en v01, poblado en v02); tres decisiones de arquitectura del pipeline del Senado (extendido + normalizacion, asistencia simetrica, clave compuesta con fecha capturada) 
| integracion/repo | 10 | 11,2 | integracion de las tres ramas a main + reconciliacion de 36; migracion a GitHub (repo publico + Pages); primer refresh real en produccion; versionado de la memoria estructural del proyecto; merge y publicacion de la Capa 2 territorial; exclusion de la configuracion local del asistente del versionado (P-55); resolucion por hunk de los dos PRs abiertos y publicacion del contrato depurado (P-58) 
| automatizacion | 11 | 12,4 | workflow de GitHub Actions para refresh semanal con gate de conteos; timeout declarado a nivel de job; el bot commitea en rama y abre PR (main deja de recibir escrituras automaticas); reparacion de la guarda circular que tenia roto el refresh en la primera corrida de un corte (P-65); cierre de los dos escapes de la guarda de arranque (P-76, P-77, D33) 
| decision de alcance | 1 | 1,1 | Congreso completo (Camara + Senado) como objetivo real del proyecto 
| **Suma de la columna** | **89** | **100,0** | |

> **Recuento cuadrado en la sesion 26 (P-112).** La columna suma 89, igual que las
> entradas del detalle cronologico (1-89). Hasta v25 sumaba 68: congelaba el reparto
> de las entradas 68-73 y arrastraba una unidad de mas desde antes de v06.
>
> **De donde venia la unidad de mas.** De v03: sus seis entradas (9-14) sumaron
> siete. La entrada 12 (contenido legible y trazabilidad) se conto dos veces, como
> «detalle de proyectos (36)» en extraccion de datos y como «enriquecimiento de
> perfiles (contenido + trazabilidad)» en consolidacion/salida. Es un solo cambio y se
> cuenta una vez, por su intencion primaria (el paso 36 nuevo): queda en extraccion de
> datos y consolidacion/salida pasa de 4 a 3. En las demas versiones lo sumado coincide
> con sus entradas nuevas. Las descripciones y el texto de las entradas no se tocan (§2.2.5).
>
> Los porcentajes se calculan sobre 89; si no suman 100,0 es por redondeo a un decimal.

## Resumen estadistico por sesion

| Sesion | Traspasos | N cambios | Modelo | Foco |
|--------|-----------|-----------|--------|------|
| 1 | v01 | 5 | Opus 4.8 | scaffold + pipeline Camara |
| 2 | v02 | 3 | Opus 4.8 | invariante R-only + tendencia + anno completo |
| 3 | v03 | 6 | Opus 4.8 | dashboard Fase 2 + contenido legible + fix cache + integracion |
| 4 | v04 | 5 | Opus 4.8 | corte temporal + migracion GitHub + Actions + primer refresh |
| 5 | v05 | 0 | Opus 4.8 | diseno: evaluacion diagnostico Senado v01 + encargo v02 |
| 6 | v06 | 4 | Opus 4.8 | diseno: fuente del Senado confirmada + arquitectura + contrato |
| 7 | v07 | 3 | Opus 4.8 | auditoria de cobertura + diagnostico de proposito |
| 8 | v08 | 3 | no consta en los insumos | sello de procedencia (P-15) + Capa 1 de presentacion |
| 9 | v09 | 0 | Opus 4.8 | higiene: integracion a main, P-17, P-20, rebase sobre el bot |
| 10 | v10 | 1 | Opus 4.8 | Capa 2 territorio: medicion BCN + crosswalk determinista |
| 11 | v11 | 2 | Opus 4.8 | merge de la Capa 2 a produccion + Capa 3 de asistencia simetrica |
| 12 | v12 | 2 | Opus 5 | consolidacion del backlog + timeout del workflow |
| 13 | v13 | 1 | Opus 5 | P-22: el bot trabaja en rama y abre PR |
| 14 | v14 | 1 | Opus 5 | frontend de la Capa 3 de asistencia |
| 15 | v15 | 9 | Opus 5 | retiro del contrato legacy de asistencia (P-48) + cierres de P-52, P-55 y P-56 |
| 16 | v16 | 5 | Opus 5 | publicacion, auditoria de fuentes y eje tematico |
| 17 | v17 | 2 | Opus 5 | captura cruda del 36 y rescate del nodo Votaciones |
| 18 | v18 | 3 | Opus 5 | contrato temporal de la captura + reparacion del bot semanal |
| 19 | v19 | 3 | Opus 5 | escapes de la guarda de arranque + locale UTF-8 |
| 20 | v20 | 2 | Opus 5 | veredicto de fuentes tematicas BCN (P-68) |
| 21 | v21 | 2 | Opus 5 | entidad proyecto con tramitacion (P-66) |
| 22 | v22 | 2 | Opus 5 | runner del paso 37 (P-86, P-90) y sondeo del eje tematico (P-92) |
| 23 | v23 | 3 | Opus 5 | P-91 refutado, guarda de registro de pasos (P-93) y auditoria de gobernanza de crudos (P-99) |
| 24 | v24 | 5 | Opus 5 | cierre de P-99 y de las tres deudas de derivacion, las cuatro en produccion; el barrido de contenido no cierra |
| 25 | v25 | 1 | no consta en los insumos | diagnostico de apertura y de reanudacion tras tres meses; sin cambios de codigo |
| 26 | v26 | 12 | Opus 5.6 | refresh reparado y corte 2026-12-24 publicado (P-113), historial de quienes dejan el cargo, cambio de año (P-115) y cierre de la deuda documental y de derivacion |
| 27 | v27 | 4 | Opus 5.6 | compuerta de contenido del refresh (P-105), seccion de proyectos por comision (P-94) y rechazos publicados como unanimes (P-116); tres PR abiertos, con orden de merge declarado |
| Total | | 89 | | |

> Sesion 8: el modelo no consta en `traspaso_cierre_v08.md` ni en los demas
> insumos de esta consolidacion; se deja declarado como ausente en vez de
> inferirlo. Sesiones 9, 10 y 11: se toman del nombre de chat fijado en la
> reapertura del traspaso anterior (`v08` §14, `v09` §14 y `v10` §14).

## Detalle cronologico (numeracion global permanente)

### Sesion 1 (v01) — scaffold + pipeline Camara
1. Scaffold Rama A: estructura canonica, utils (cliente HTTP, cache, helpers),
   config con constantes y dominios.
2. Instrumentacion de la API de la Camara: firma real descubierta y documentada.
3. Extraccion de roster, asistencia, votaciones y proyectos (32-35).
4. Consolidacion JSON (indice + 155 perfiles) y orquestador run_all (39, 00).
5. Cierre: log, traspaso v01, ESTADO.

### Sesion 2 (v02) — invariante R-only + tendencia + anno completo
6. Precision del alcance del invariante R-only en CLAUDE.md: aplica al pipeline
   Y a toda verificacion/auditoria/script auxiliar (cierra la ambiguedad del
   traspaso v01 §15 error 2). Commit `2ddd754`.
7. Clasificacion de tendencia de los 18 partidos del roster, fijada por el
   titular con taxonomia de 5 niveles (izquierda / centroizquierda / centro /
   centroderecha / derecha); IND queda NA por no ser partido. Puebla
   `MAPA_PARTIDO_TENDENCIA`. Commit `a11b3fb`. (Resuelve el diferido de la
   entrada 5 / pendiente de v01.)
8. Corrida del anno completo (topes de extraccion a Inf) y regeneracion del
   JSON con la tendencia propagada: 672 votaciones y 218 mociones (vs 120/150
   en sesion 1); 155 perfiles regenerados. Commit `48e158c`. Detecto un
   # REVISAR nuevo: la clave de cache no codifica el tope.

### Sesion 3 (v03) — dashboard Fase 2 + contenido legible + fix cache + integracion

#### Dashboard (Fase 2)
9. Construccion del dashboard estatico `docs/index.html` (HTML/CSS/JS vanilla,
   sin CDN, carga perezosa, hash routing, hemiciclo por tendencia con grupo IND
   explicito, filtros e vista de perfil), a partir de un mockup de Claude Design.
   Incluye: metricas resumen en el indice (`39`), publicacion del JSON a
   `docs/data/`, fuentes autohospedadas. Rama `feature/dashboard-fase2` (5 commits).
10. Enriquecimiento del indice con `partido_nombre` y `sexo`, eliminacion de la
    constante `PARTIDO_NOMBRES` embebida en JS, y subtitulo de genero real por
    fila con fallback neutro. Salda dos deudas del dashboard.

#### Contenido legible y trazabilidad
11. Diagnostico insumos-first (rama `explore/...`): descubrio que
    `retornarProyectoLey` expone `tipo_iniciativa` y `materias` (que 35
    descartaba) y un join estructurado voto->proyecto via `VotacionProyectoLey/Id`;
    cobertura del join 460/460 en Proyecto de Ley; el 31,5% sin boletin es
    estructural. Documento + muestras reales.
12. Contenido legible + trazabilidad (rama `feature/contenido-legible-trazabilidad`):
    nuevo paso 36 (detalle de proyectos autorados + votados), `39` enriquece
    `proyectos[]` (tipo_iniciativa, materias) y `votos[]` (sub-objeto `proyecto`
    anidado o null + tipo del voto), y el frontend muestra materias como chips y
    el titulo real del proyecto votado. Materias vacias = "Sin materias registradas"
    explicito, nunca fabricado.

#### Deuda tecnica e integracion
13. Fix de la clave de cache (rama `fix/cache-key-tope`): `con_cache` codifica el
    tope de extraccion (`sufijo_tope`: `_tope-inf` / `_tope-<n>`); los tres
    call-sites (33/34/35) pasan su tope; snapshots de produccion migrados a
    `_tope-inf`. Resuelve el # REVISAR de la entrada 8 (reutilizacion silenciosa
    con tope distinto el mismo dia). Emergio que el date-stamping (`Sys.Date()` en
    la clave) sigue siendo el limite entre dias — nuevo # REVISAR central.
14. Integracion de las tres ramas a main (`71ff7c3`): merges `--no-ff` en orden
    cache-fix -> contenido-legible -> explore, con reconciliacion semantica del
    paso 36 (que llamaba `con_cache` sin tope; se le puso `tope = Inf`, el valor
    honesto porque 36 no aplica cap propio). Verificacion end-to-end: only=39
    reproduce los perfiles identicos salvo timestamp; produccion intacta. main
    queda como fuente unica. Versionado de los logs de la jornada.

### Sesion 4 (v04) — corte temporal + migracion GitHub + Actions + primer refresh

#### Corte temporal explicito
15. Corte temporal explicito (`CORTE_FECHA`): nueva constante string `AAAA-MM-DD`
    sin default silencioso y funcion `corte_para_clave()` que valida formato y
    hace `stop()` claro si falta/vacia/invalida; `con_cache` la usa en vez de
    `Sys.Date()`; `run_all()` valida el corte al inicio, no a mitad de pipeline.
    Resuelve el # REVISAR central de la entrada 13 (el date-stamping como limite
    silencioso entre dias). Se fijo un corte canonico unico `2026-07-06` para
    todo el dataset, renombrando solo el snapshot de detalle (enriquecimiento
    estable, no datos nuevos) a ese corte para dar cache-hit total (D1).
    Commits `3765dbf`, `e1af2b9`. Ejecutado por Claude Code
    (encargo `encargo_corte_temporal_v01.md`).

#### Migracion a GitHub
16. Migracion a GitHub: repo creado y sincronizado; visibilidad pasada a publica
    (`gh repo edit --visibility public`) porque Pages sobre repos privados
    requiere plan pago y el proyecto es 100% publico por naturaleza (Rama A);
    Pages activado sirviendo `/docs` en `main`. Dashboard operativo en
    `https://tomgc.github.io/transparencia_legislativa_chile/`. La auditoria de
    seguridad pre-migracion la hizo el titular manualmente; se salto la ejecucion
    del script `diagnostico_migracion_github.R`, excepcion explicita y documentada
    (D4), decision del titular. Comandos ejecutados en terminal por el titular.

#### Automatizacion
17. Workflow de GitHub Actions para refresh semanal
    (`.github/workflows/refresh-semanal.yml`): dos disparadores (`cron` lunes
    11:00 UTC + `workflow_dispatch`); pasos de checkout, instalar R + 7 paquetes
    via RSPM, calcular corte del dia, copiar el JSON del checkout como "anterior"
    (no respaldo persistente — adaptacion del invariante al runner), inyectar el
    corte via `sed` sobre `10_configuracion.R` (D2, para que el cambio quede
    trazable en el commit), `run_all()`, gate de conteos y commit+push
    condicional con `GITHUB_TOKEN` automatico. `10_diff_conteos.R` extendido
    (aditivo) para retornar `$gate`/`$motivos`: falla si `perfiles < 155` o si
    cae `perfiles/votaciones/mociones/votos_con_proyecto`; `votos_sin_proyecto`
    se reporta pero no gatea (D3). Gate probado en ambos sentidos con exit codes
    reales sin pipe. Commits `07a2852`, `c950e5b`, `0fe8803`. Ejecutado por
    Claude Code (encargo `encargo_github_actions_v01.md`).

#### Primer refresh en produccion
18. Merges `--no-ff` de las dos ramas de feature a main (`736e7e9`, `deab646`)
    con revision del diff completo por el titular antes de cada merge, y primer
    disparo del workflow en produccion via `workflow_dispatch`: corrida real de
    9m50s, `GATE OK`, commit automatizado `95dedbc` confirmado en `origin/main`.
    Cierra los cinco pendientes de v03 relacionados con actualizacion e
    infraestructura. El disparo por cron aun no se observa en vivo (pendiente 8).

#### Decision de alcance
19. Decision de alcance: el titular corrigio que el objetivo real del proyecto es
    el Congreso completo (Camara + Senado), no solo la Camara. No se diseno ni
    construyo en esta sesion; queda como pendiente de diseno dedicado
    (pendiente 7), a abordar con sesion de diseno conversacional propia antes de
    cualquier construccion.

### Sesion 6 (v06) — diseno: fuente del Senado confirmada + arquitectura + contrato

#### Exploracion de la fuente del Senado
20. Exploracion API Senado v02 (rama `explore/api-senado-v02`, encargo autonomo):
    descubrio el backend `web-back.senado.cl/api/` detras del sitio senado.cl, con
    **identificador estable de parlamentario** (`ID_PARLAMENTARIO`/`PARLID`)
    consistente en roster, asistencia y votos. Resuelve los tres huecos de v01:
    roster real de 50 (`api/parlamentarios?vigentes=1`, filtrando `CAMARA=="S"`; el
    31 de v01 era artefacto de un endpoint viejo), votaciones con detalle nominal
    agrupado por sentido y con `BOLETIN` para el join a proyecto, y elimina el fuzzy
    name matching que v01 daba por inevitable. Establecio que `opendata.congreso.cl`
    NO es una API nueva sino un portal de documentacion que reenvia a `wspublico`
    (desinfla el pendiente 11). Proyectos siguen viniendo de wspublico
    (`tramitacion.php`), que el backend no cubre. Commits `94200b6`, `0f7c081`,
    `ecac959`.
21. Asistencia nominal por sesion del Senado (H1-bis, rama
    `explore/api-senado-v02-asistencia`, encargo autonomo): nacio de cuestionar una
    conclusion de la entrada 20 antes de darla por buena. Veredicto: la asistencia
    nominal por sesion SI existe. El endpoint es **polimorfico**:
    `api/sessions/attendance?id_legislatura=<id>` da el agregado (lo que v02 mapeo),
    `api/sessions/attendance?id_sesion=<id>` da el detalle nominal (Asiste/Ausente +
    justificacion, por senador, con id estable). Universo de sesiones via
    `api/sessions?id_legislatura=<id>`. Hallazgo colateral: **membresia dependiente
    del tiempo** (una sesion de mar-2025 cruza 31/50 con el roster vigente porque 19
    senadores salieron en la renovacion de mar-2026); la asistencia debe unirse al
    roster as-of la fecha de la sesion. Commits `ccbf0a7`, `c4c61c7`, `16b40f5`.

#### Contrato de datos
22. Esquema real de la Camara + propuesta de contrato comun + pares de partido del
    Senado (rama `design/contrato-datos`, encargo autonomo): documento el esquema
    efectivo de los cinco intermedios de la Camara (del codigo Y de los `.rds`
    reales) y del JSON de `39`; propuso una tabla canonica por entidad con `camara`
    como discriminador; y extrajo los 14 partidos reales del Senado (50 senadores)
    como insumo del crosswalk. **Dos hallazgos que derogaron supuestos vigentes:**
    (a) `diputado_id` de la Camara y `ID_PARLAMENTARIO` del backend son **espacios de
    ids distintos** (solo 11/155 coincidencias, casuales) → la clave comun debe ser
    compuesta `(camara, parlamentario_id)`; (b) el `33` de la Camara **NO persiste el
    detalle de asistencia por sesion** (lo agrega a tasa y descarta `sesion_id`/fecha)
    pese a que la fuente si lo entrega → el contrato simetrico exige extender el
    extractor de la Camara. Dejo 8 preguntas abiertas. Commits `276210e`, `0473ba8`.

#### Arquitectura
23. Tres decisiones de arquitectura del pipeline del Senado, fijadas por el titular:
    **D1** pipeline extendido con capa de normalizacion (no duplicado), porque el
    backend entrega un roster unificado de ambas camaras; **D2** contrato de
    asistencia simetrico (nominal por sesion en ambas camaras), habilitado por la
    entrada 21, con el costo reconocido de tener que extender el extractor de la
    Camara (hallazgo (b) de la entrada 22); **D3** identidad por clave compuesta
    `(camara, parlamentario_id)` capturando `id_sesion` + fecha en la extraccion, con
    la resolucion de roster as-of diferida al modulo biblioteca historica
    (pendiente 10). NO se construyo pipeline.

### Sesion 7 (v07) — auditoria de cobertura y diagnostico de proposito

> Entradas 24-26 copiadas verbatim desde `backlog_entradas_sesion_7.md`
> (archivo de trabajo de la sesion 7, incorporado al canonico en la sesion 12).

**24. Versionado de la memoria estructural del proyecto.**
Se detectó que los traspasos v04, v05 y v06, la carpeta `activa/decisiones/`
completa, los tres encargos de la sesión 6, el backlog con sus entradas 20-23 y el
`ESTADO.md` estaban sin versionar: existían únicamente en el working tree local. Se
commitearon a `main` como `fe0e226` (11 archivos, 2.430 inserciones). El hallazgo
surgió al notar que el escáner mostraba el mismo contenido desde dos ramas distintas,
lo que llevó a verificar con `git ls-tree` en lugar de con el escáner. Sin este
commit, un working tree perdido se llevaba tres sesiones de memoria del proyecto.
Categoría: integración / repo.

**25. Auditoría adversarial de cobertura del web service de la Cámara (cierra el pendiente 12).**
Encargo autónomo a Claude Code, solo lectura, en `explore/cobertura-camara`. Se
enumeró el catálogo ASMX completo (5 servicios, 49 operaciones; el pipeline consume
8), se descargó una respuesta real de cada endpoint (usado y no usado) con su muestra
en disco, y se sondearon parámetros y endpoints alternativos. Resultado: ~14 gaps
inventariados con evidencia, más una entidad completa sin cubrir (comisiones).
Confirma y extiende A23: la asistencia no solo entrega el detalle nominal por sesión y
la fecha, sino también la justificación por diputado. El panel adversarial detectó un
falso negativo del propio auditor (había enumerado los campos mirando solo el primer
item de la colección, que era un "Asiste" sin justificación). Confirma A24: la Cámara
estaba efectivamente sub-explorada. Categoría: diagnóstico / exploración.

**26. Diagnóstico de brecha entre el propósito declarado y lo entregado.**
Encargo autónomo a Claude Code, solo lectura, en `explore/diagnostico-proposito`.
Cuatro fases: join autoritativo votación-proyecto contra la fuente (490 boletines
consultados), estado real de lo publicado en `docs/data/`, análisis del frontend, y
mapa de fuentes alternativas de territorio (con búsqueda web). Panel adversarial de
dos agentes (uno técnico, uno "ciudadano adversarial" que recorrió el portal listando
las preguntas que no puede responder). Tres resultados principales: (a) se derogó la
hipótesis de que el regex del script 34 perdiera boletines — las cuatro cifras del
join autoritativo son d=460, c=0, a=0, b=212, de modo que el 31,5% de votaciones sin
boletín es estructural y el traspaso v03 tenía razón; (b) se midieron las brechas de
propósito con cifras (territorio 100% nulo en 155/155 perfiles; 32,9% de votos sin
proyecto legible; 0 de 1.311 proyectos con materia); (c) persiguiendo una discrepancia
menor no solicitada, se destapó un bug activo de reproducibilidad: el intermedio
`asistencia.rds` en disco no corresponde a lo publicado, por lo que `run_all(only=39)`
republicaría el dashboard con datos stale. Categoría: diagnóstico / exploración.

### Sesion 8 (v08) — sello de procedencia (P-15) + Capa 1 de presentacion

**27. Sello de procedencia en los intermedios (cierra el bug P-15).**
Categoría: infraestructura. `escribir_atomico()` se extendió con `hash_origen` para
sellar cada intermedio con `{corte_fecha, anio_proceso, hash_origen, escrito_en}`, y
se agregaron `sellar()`, `hash_origen_de()`, `ruta_cache()`, `leer_sellado()` (exige
sello, `stop()` si falta) y `validar_corte()` (falla si falta el sello, si el corte no
coincide con `CORTE_FECHA` o si los hermanos son incoherentes). Los cinco scripts `3x`
pasan el hash de su caché de origen; el `39` valida antes de cualquier join o
escritura. Cierra el bug que la entrada 26 había destapado: `run_all(only = 39)` podía
republicar el dashboard con un intermedio de otro corte, en silencio, porque los
intermedios están gitignored y el `.rds` en disco reflejaba la última corrida local
(caché del 06) y no el insumo del publish vigente (caché del 10). Verificado con
prueba de falla real (intermedio adulterado, `stop()` diagnóstico que nombra archivo,
corte declarado, corte esperado y acción correctiva) y con doble panel adversarial con
manifiestos md5; `docs/` byte-idéntico tras el encargo. La arqueología de la fase de
diagnóstico corrigió además el valor registrado de `CORTE_FECHA` (2026-07-10, no
2026-07-06 como declaraba v07 §9). Rama `fix/sello-corte-intermedios`, mergeada a
`main` en la sesión 9.

**28. Capa 1 de presentación: toggle del historial de votos.**
Categoría: interfaz/dashboard. `docs/index.html` gana `state.votosExpandidos`
(reseteado por perfil en `syncFromHash`), `LIMITE_COLAPSADO = 16` y un botón
`toggle-votos`; la conjunción `hayMas && expandido` hace imposible que el botón
desaparezca dejando la lista expandida sin poder colapsarla. La lógica del voto sin
proyecto no se tocó (bloque byte-idéntico a `main`). El recorte previo a 16 votos
ocultaba entre el 96 % y el 98 % del historial de **todos** los diputados (máx. 717
votos, mín. 405), no un excedente de unos pocos, e impedía el propósito declarado de
verificar un voto puntual. Verificación: 717 filas en el DOM iguales a
`n_votaciones`, clic real, 9 ms de render, 0 errores de consola. Rama
`feat/presentacion-votos`, mergeada a `main` en la sesión 9.

**29. Capa 1 de presentación: la celda de región lee el dato.**
Categoría: interfaz/dashboard. `docs/index.html` gana `regionPartes()`,
`renderRegionCell()` (tabla) y `renderRegionChip()` (encabezado de ficha, ampliación
respecto del encargo); ambas degradan a "Sin dato" solo si el dato es `null` o vacío.
Antes la celda hardcodeaba el literal, de modo que habría seguido negando el dato
incluso después de que la Capa 2 lo poblara. Cambio invisible en su momento
(155/155 perfiles con territorio nulo) y habilitante de la Capa 2. Verificación: con
dato inyectado en memoria muestra región y distrito; con `null` es byte-idéntico al
literal anterior; escapado sólido. Rama `feat/presentacion-votos`, mergeada a `main`
en la sesión 9.

### Sesion 9 (v09) — higiene: integracion a main, P-17, P-20, rebase sobre el bot

**Sesion sin entradas numeradas (0 cambios de producto).** Segun la nota
metodologica, un cambio es una solicitud distinguible del titular que altera el
artefacto entregado; las operaciones de git de integracion no lo son. La sesion
consolido en `main` todo el trabajo acumulado de las sesiones 7 y 8, que vivia en
ramas y en un working tree sucio: se versiono la memoria estructural pendiente
(`71e4e68`), se mergearon con `--no-ff` las dos ramas de la sesion 8 (`ea4cb40` sello
de corte, `a12007b` Capa 1, infraestructura antes que feature), se saco el Python de
`.claude/launch.json` reemplazandolo por `Rscript` + `servr::httd` (`c17129c`, P-20,
invariante R-only), y se movio `31_explorar_api_camara.R` de `30_procesamiento/` a
`50_documentacion/andamios/` (`4217aa8`, P-17). El push choco con un commit del bot
de refresh semanal (corte 2026-07-13) y se resolvio con rebase limpio sobre el
refresh, dejando `main` local == `origin/main` == `b707c51`; `CORTE_FECHA` avanzo a
2026-07-13. Se borraron tres ramas integradas o muertas, verificadas por `git cherry`
(patch-id) y no por `git diff`. Nacio el pendiente estructural P-22: el cron semanal y
el trabajo manual compiten por `main`.

### Sesion 10 (v10) — Capa 2 territorio: medicion BCN + crosswalk determinista

**30. Capa 2: territorio poblado en los 155 perfiles (cierra el `# REVISAR` del `32`
arrastrado desde la sesion 1).**
Categoría: extracción de datos. Abrió midiendo la fuente antes de diseñar (D5/A28), y
la medición refutó el supuesto vigente: BCN publica `idCamaraDeDiputados`, que es
literalmente el `diputado_id` de la Cámara, de modo que el cruce es determinista por
id (155/155) y no por nombre normalizado, como el diseño previo asumía. El territorio
no está en el grafo RDF (tripletas vestigiales en nodos huérfanos; el join SPARQL da 0
filas) sino en la ficha HTML de reseñas parlamentarias; SERVEL quedó descartado por
venir en un Power BI embebido, no reproducible. Se versionaron dos insumos estáticos
auditados en `20_insumos/territorio/`: el crosswalk `diputado_id→distrito` de 155
filas (con la regla de desambiguación de los 4 ids que BCN reutiliza entre persona
histórica y vigente materializada en las propias filas) y el catálogo
`distrito→region` de 28 filas contra la ley electoral. El `32` reemplazó sus dos
`NA_character_` por dos `left_join` con validación ruidosa: `stop()` nombrando el
`diputado_id` culpable si un reemplazo futuro no está cubierto, más validación de
rango, duplicados y cobertura de región; el territorio nunca degrada a `NA` en
silencio ni se fabrica. El andamio de medición se promovió a generador reproducible
del insumo (fase `gen`, a mano cuando cambie el roster, explícitamente **no** una
etapa de `00_run_all`), y se congela en vez de scrapear cada refresh porque la ficha
BCN es HTML sin contrato de datos. Durante la construcción se corrigió un bug de
encoding transversal: bajo `LC_CTYPE=C` R escapa los literales no-ASCII del propio
script al parsear, de modo que el catálogo salió con `Región de Ñuble` como texto de
los escapes, siendo el archivo UTF-8 válido; el fix corre el generador bajo locale
UTF-8 y marca `Encoding()<-"UTF-8"` en la lectura del `32`. Verificado por panel
adversarial 4/4: 155/155 con distrito y región no nulos, suma de escaños 155, 28
distritos, 16 regiones. Commits `efb479e`, `0f93cb5`, `a03be0a`, `8c0ba3a` en la rama
`feat/territorio-crosswalk`, sin mergear al cierre de la sesión.

### Sesion 11 (v11) — merge de la Capa 2 a produccion + Capa 3 de asistencia simetrica

**31. Merge y publicacion de la Capa 2 territorial.**
Categoría: integración / repo. Cerró el gate que la sesión 10 dejó abierto. Se
verificó empíricamente que el fix de copy del frontend estaba hecho (`830919f`, cero
ocurrencias de `__sindato__` en `docs/index.html`), se versionó el residuo documental
del cierre anterior (`42910a3`) y, con la compuerta de divergencia dando `0 0` tras un
`fetch` inmediatamente previo, se mergeó con `--no-ff` (`ac177be`, 346 archivos) y se
pusheó. Verificación sobre el estado real de `main` antes del push: 155 ocurrencias de
`"distrito"` en el índice y working tree limpio. El territorio quedó en producción,
155/155 con distrito y región. Rama `feat/territorio-crosswalk` conservada.

**32. Capa 3: asistencia simetrica con serie nominal, justificacion y dos ambitos
(implementa D2 de la entrada 23).**
Categoría: extracción de datos. Abrió con la misma disciplina que salvó a la Capa 2:
medición de solo lectura antes de diseñar. La medición refutó el supuesto de D2 **por
exceso**: la fuente entrega un nodo de justificación completo (código, glosa y dos
rebajas) que el `33` descartaba entero, y la serie nominal ya viajaba en el response
que el script descargaba, de modo que extender el extractor no costaba ni una llamada
nueva. El factor limitante no resultó ser el peso sino dos decisiones metodológicas
del titular, tomadas en sesión: dos ámbitos de denominador (`periodo_vigente`, 48
sesiones comunes a los 155 y único comparable entre diputados, y `en_ejercicio`,
propio de cada uno) y dos tasas que comparten denominador (`tasa_presencia` y
`tasa_presencia_o_justificada`), de modo que la diferencia entre ambas es exactamente
el peso de las ausencias justificadas. Las rebajas se persisten y publican pero no
entran en ninguna fórmula mientras la fuente no documente su semántica, verificado por
prueba discriminante. El `33` ganó un bloque nominal con clave de caché propia (8 718
entradas, 310 filas de agregados por ámbito) y la fecha de instalación del período se
lee de la API en cada corte, jamás hardcodeada. El `39` añade al perfil, después de
los cinco campos legacy, el alcance temporal con nota legible, los dos ámbitos y la
serie de sesiones como espejo de los votos, y suma `tasa_presencia` al índice como
último campo para no alterar el orden que el cliente recorre. Se modeló un tercer
estado explícito `sin_registro` porque la matriz no es densa (5 pares diputado-sesión
sin fila en la fuente): nada se imputa. El agregado legacy conserva su propia descarga
como deuda declarada con fecha de vencimiento conocida (muere cuando el frontend
migre), porque derivarlo del barrido nominal habría cambiado cifras publicadas. Cero
campos legacy alterados, verificado 155/155 y por panel adversarial 4/4 con
re-derivación independiente desde la API. Peso de `docs/data/`: +5,85 %. Mergeado a
`main` y publicado en la sesión 12 (`70263cf`).

### Sesion 12 (v12) — consolidacion del backlog + timeout del workflow

**33. `timeout-minutes` declarado en el workflow de refresh semanal.**
Categoría: automatización. La revisión del workflow contra la doble descarga de
asistencia que introdujo la Capa 3 cerró la pregunta de riesgo por medición (un solo
job, barrido duplicado de unos 15 s sobre una corrida de ~9 m 50 s, ninguna parte que
asuma un único barrido), y dejó a la vista que el techo real era el default de
GitHub Actions: 360 min por job, sin `timeout-minutes` declarado en ningún nivel. Ante
un cuelgue de la API el job se arrastraría seis horas antes de fallar. Se declaró
`timeout-minutes: 30` a nivel de job, margen de unas tres veces sobre la duración
medida, para que el fallo sea rápido y legible.

**34. Consolidacion del backlog acumulativo (sesiones 7 a 11) y retiro del archivo de
trabajo.**
Categoría: documentación. El canónico llevaba cerrado en v06 (23 entradas) durante
cinco sesiones, con las entradas 24-26 viviendo en un archivo aparte y las sesiones 8
a 11 sin consolidar. Se incorporaron de una vez y en orden estricto: 24-26 copiadas
verbatim desde `backlog_entradas_sesion_7.md`, 27-29 derivadas de v08, la sesión 9
como nota de sesión con cero entradas numeradas (según su propia declaración: las
operaciones de git no son cambios de producto), 30 de v10 y 31-32 de v11. Se agregó la
columna de porcentaje que exige el protocolo y faltaba, se declararon los mapeos de
las etiquetas ad hoc de los traspasos a la taxonomía canónica, y se dejó registrada
sin corregir en silencio una discrepancia aritmética heredada de antes de v06 (la
columna de la clasificación suma una unidad más que las entradas numeradas). La
numeración se verificó programáticamente: sin huecos ni duplicados. Cuando se detectó
que la sesión 10 no era reconstruible con los insumos disponibles, se pidió su
traspaso y se esperó, en vez de fabricar las entradas faltantes. El archivo de trabajo
`backlog_entradas_sesion_7.md` quedó superado y se retiró con `git rm` en el mismo
commit (`a527a95`), no antes, para que ninguna sesión futura vuelva a encontrar dos
fuentes reclamando las mismas entradas.

### Sesion 13 (v13) — P-22: el bot trabaja en rama y abre PR

**35. El refresh semanal commitea en rama y abre PR; `main` deja de recibir
escrituras automaticas del bot.**
Categoria: automatizacion. Durante tres sesiones el bot semanal y el trabajo
manual compitieron por `main` (rebase en la s9, fast-forward en la s10, riesgo
vivo en la s12): el peaje era que `main` podia moverse sin conocimiento del
titular entre dos turnos de una misma sesion. Se reescribio
`.github/workflows/refresh-semanal.yml` para que el job cree una rama
`refresh/<corte>` desde el HEAD de `main`, commitee ahi y abra un PR contra
`main` con el resumen de conteos como cuerpo; `permissions` suma
`pull-requests: write` y el push va forzado pero acotado por refspec a
`refresh/*`, semantica correcta porque la rama es propiedad del bot y se
reconstruye en cada corrida. Se conservaron sin cambio de semantica el gate de
conteos (FAIL aborta sin rama ni PR), el commit condicional (sin cambios, sin
rama ni PR), el `git add` acotado a las cuatro rutas y el `timeout-minutes: 30`
de la entrada 33. La decision de fondo, tomada por el titular, fue revision
manual del PR en vez de automerge: el problema que P-22 resuelve es que `main`
se mueva sin su conocimiento, y el automerge lo reintroduce con mas pasos. El
costo asumido y declarado en la cabecera del YAML es que GitHub Pages republica
`docs/` al mergear, no al terminar el job, de modo que la frescura del dato en
produccion pasa a depender de la cadencia de revision. Validado en dos etapas:
una corrida manual desde `main` con los cinco criterios en verde (`main`
identico antes y despues, rama nacida del HEAD de `main`, PR abierto, gate OK,
PR data-only con 0 archivos bajo `.github/` sobre 320) y, dos dias despues, la
primera corrida desatendida por `schedule` del lunes 27, que dejo
`refresh/2026-07-27` (`188e8e0`) y el PR #2 sin intervencion alguna. Resuelve el
pendiente P-22, abierto desde la sesion 9.

### Sesion 14 (v14) — frontend de la Capa 3 de asistencia

**36. La ficha publica los dos ambitos de asistencia de la Capa 3, con presencia
del periodo vigente como titular y la serie nominal de sesiones.**
Categoria: interfaz/dashboard. Desde la sesion 11 el JSON traia la serie nominal,
los dos ambitos y la justificacion de cada inasistencia, y el portal seguia
mostrando solo los cinco campos legacy: el dato estaba publicado y no se veia.
La decision de fondo era P7, heredada sin resolver de la medicion de la Capa 3
(cual de las tasas es "la" tasa del portal), y la tomo el titular: el titular
pasa a `periodo_vigente.tasa_presencia`, cuyo denominador (51 sesiones desde la
instalacion del periodo 2026-2030) es el mismo para las 155 y los 155 y por lo
tanto el unico comparable entre personas; `tasa_presencia_o_justificada` se
publica como segunda lectura adyacente y nunca en lugar del titular, porque su
mediana es 1 y no discrimina; `en_ejercicio` queda como universo declarado de la
tabla de sesiones y no compite por la cabecera. Se reescribio `docs/index.html`
(unico archivo tocado): la columna ordenable del indice pasa de `tasa_asistencia`
a `tasa_presencia` (verificado antes de tocar codigo que el campo del indice es
el de `periodo_vigente`, identico en 155/155 perfiles), la cabecera de la ficha
suma una cuarta tarjeta `sin_registro` con glosa explicita de que esas sesiones
no se imputan como inasistencia, y se agrego una seccion nueva de sesiones de
sala, espejo de la de votaciones, con barra apilada de los tres estados, tabla
colapsada a 16 con expansion, glosa de justificacion tal como la entrega la
fuente (sin catalogo cerrado, P1) y marcadores de rebaja por fila que no entran
en ningun conteo mientras P2 siga abierta. Dos correcciones salieron de la
revision visual del titular sobre fichas reales: la segunda lectura se rinde
solo si hay inasistencias (con `n_no_asiste = 0` la frase atribuia a una falta
lo que producia el `sin_registro`) y la nota de ambitos bifurca segun si los dos
denominadores difieren de verdad. Los cinco campos legacy y `tasa_asistencia`
siguen publicados en el JSON y dejan de consumirse en el frontend, que es
exactamente la precondicion de P-48. Commit `f55430d`, pusheado a `origin/main`.

### Sesion 15 (v15) — retiro del contrato legacy de asistencia (P-48)

**37. Retiro del contrato legacy de asistencia del JSON publicado: cinco campos
del bloque `asistencia` del perfil y `tasa_asistencia` del indice.**
Categoria: consolidacion/salida (la sesion lo etiqueto "deuda tecnica"; se mapea
a la categoria canonica por intencion primaria, que es cambiar el contrato de
salida del `39`). El `39` dejo de leer `asistencia.rds`: salieron `anio`,
`n_sesiones`, `n_asiste`, `n_no_asiste` y `tasa_asistencia` del perfil, y
`tasa_asistencia` del indice, con su `leer()`, su `stopifnot` de llave, su
`cobertura()`, su `resumen_asistencia` y su `left_join`. La precondicion la habia
dejado la entrada 36: desde `f55430d` ningun consumidor los leia. `anio` no se
pierde, su valor viaja en `asistencia.alcance_temporal.anio_proceso` con ambito
declarado, asi que el retiro elimina una duplicacion sin ambito, no informacion.
`validar_corte()` no requirio adaptacion pese a pasar de 7 a 6 sellos: recorre
`names(sellos)` sin numero fijo. Verificado antes de commitear: 1 058 008 claves
comparadas en 155 perfiles y 1 705 en el indice, cero diferencias en los campos
sobrevivientes, excluido `metadatos.generado`. Commit `4f0bfba`.

**38. Eliminacion del bloque de extraccion legacy del `33` y de su segunda
descarga completa de la asistencia por corrida.**
Categoria: extraccion de datos. El `33` sostenia dos barridos completos de la
asistencia bajo claves de cache distintas: el nominal de la Capa 3 y el legacy,
que existia solo para alimentar los campos que la entrada 37 retiro. Salio el
bloque 1 entero (extraccion, validacion de dominio, agregado por diputado,
validacion de integridad y escritura de `asistencia.rds`) y el `# REVISAR` que
anunciaba este retiro desde la sesion 11. Los `.rds` de la clave
`asistencia_long_<anio>` en `20_insumos/camara/` no se borraron: son captura
cruda e inmutable por gobernanza, solo dejaron de leerse. Evidencia del barrido
unico en el log del `33`: antes registraba dos cache hits de asistencia, despues
uno. Regeneracion completa 32-36 y 39 con cero diferencias contra la salida
previa. Commit `970d564`.

**39. Correccion de la glosa de `docs/index.html` que citaba el campo retirado
como vigente.**
Categoria: documentacion. La glosa del bloque de derivacion afirmaba que
`tasa_asistencia` seguia publicado en el JSON y que solo no se consumia en el
cliente; tras la entrada 37 eso pasaba a ser falso sobre el contrato. Se
reescribio para declarar que `tasa_presencia` es el unico indicador de asistencia
del indice. Cambio de prosa unicamente: ninguna expresion que lea datos se toco.
Commit `545d053`.

**40. `.claude/settings.local.json` excluido del versionado por contener rutas
absolutas del titular en un repositorio publico (cierra P-55).**
Categoria: integracion/repo. Se ignoro el archivo, no la carpeta: `.claude/`
tambien aloja configuracion compartible que si debe versionarse. Commit
`a2b0933`.

**41. Cierre de P-56: el `+0` de conteos entre los cortes del 25 y del 27 es
real, no anomalia de captura.**
Categoria: diagnostico/exploracion. Verificado pareando los 7 caches por sufijo
entre `20260725_*` y `20260727_*`: md5 identico en los 7, y el cache nominal da
10 690 filas, 69 sesiones y `fecha_ultima = 2026-07-22` en ambos cortes. La
fuente no publico sesiones nuevas en esa ventana; el pipeline no perdio nada.

**42. Cierre de P-52 con hallazgo abierto: la auditoria de apertura #3 da
conforme sobre 11 scripts y cero rutas absolutas escritas a mano.**
Categoria: documentacion.

**43. Comprobacion de la republicacion de Pages por identidad de md5, que cerro
la prioridad 1 heredada de la sesion 14.**
Categoria: diagnostico/exploracion. Se verifico por identidad de hash entre lo
servido y lo versionado, no por inspeccion visual del sitio.

**44. Medicion del conflicto entre el PR #4 y el PR #3 del bot, con el hallazgo
del hunk unico y del modo de fallo por resolucion a nivel de archivo.**
Categoria: diagnostico/exploracion. Medido con `merge-tree`, sin tocar ninguno de
los dos PRs. Los dos tocan los mismos 310 archivos de datos y conflictan en
ambos ordenes, pero el conflicto es de **un solo hunk por archivo y es la linea
`metadatos.generado`** (310 de 310 medidos): los dos cambian lineas casi
disjuntas, el bot 3 (`corte_fecha`, `nota`, `generado`) y el retiro 6 quitadas y
1 agregada. Resolviendo ese hunk por cualquiera de los dos lados quedan 0 de 310
perfiles con campos legacy y `corte_fecha` 2026-08-03 en 310 de 310: git combina
bien el retiro con el dato fresco y no hay que regenerar nada. El modo de fallo
es resolver **a nivel de archivo** (`git checkout --theirs`), que reinstala la
version integra del bot con los 5 campos en 310 de 310 y deja ademas el contrato
incoherente, porque el indice no conflicta y conserva la version sin
`tasa_asistencia`. De aqui sale el aprendizaje A55.

**45. Redaccion del encargo de auditoria de fuentes Camara/Senado, sin
ejecutar.**
Categoria: documentacion. Queda como insumo listo para la sesion 16 (P-61).

### Sesion 16 (v16) — publicacion, auditoria de fuentes y eje tematico

#### Publicacion y deuda de datos

**46. Resolucion por hunk de los dos PRs abiertos y publicacion del contrato de
asistencia depurado.**
Categoria: integracion/repo. Los PRs #3 (refresco semanal del bot, corte
2026-08-03) y #4 (retiro del contrato legacy de asistencia) tocaban los mismos 310
archivos de datos y conflictaban en ambos ordenes. Se midio la forma del conflicto
antes de resolverlo: 310 archivos, un solo hunk cada uno, y el contenido de ese
hunk unicamente `metadatos.generado` en 310 de 310. Se resolvio por hunk
conservando el lado del bot, nunca a nivel de archivo, porque `git checkout
--theirs` habria resucitado los cinco campos legacy en todos los perfiles.
Resuelve el pendiente P-58 y cierra la tension entre B.1 y C.11 abierta en la
decision D21 de la sesion 15. Verificado con 8 de 8 criterios: 0 de 310 perfiles
con campos legacy, indice con 0 `tasa_asistencia` y 155 `tasa_presencia`,
`corte_fecha` uniforme en 310 de 310, y espejo `docs/data` identico a
`40_salidas/json` en 156 de 156 md5.

**49. Diagnostico y arreglo del sello desalineado de los intermedios, mas cierre
de P-61 por merge del PR #5.**
Categoria: infraestructura. Los seis intermedios de `40_salidas/intermedios/`
declaraban sello 2026-07-27 mientras `CORTE_FECHA` valia 2026-08-03, con lo que
`validar_corte()` abortaba y ninguna corrida de `39` era posible. La causa raiz
resulto estructural y no accidental: los intermedios estan en `.gitignore` y el
workflow no los commitea, pero si commitea el avance de `CORTE_FECHA`, de modo que
toda copia local queda desalineada tras cada merge del bot. La procedencia del
contenido se probo contra el artefacto publicado (155 de 155 perfiles coincidiendo
en tres metricas) y no por reconciliacion interna, y el arreglo se aplico corriendo
`32`-`36` desde la captura cruda ya versionada: 0,9 segundos, cero llamadas a la
API, con `20_insumos/camara/` identico antes y despues en 43 de 43 md5. La
compuerta no se debilito. Resuelve el pendiente P-62. Verificado con 10 de 10
criterios.

#### Medicion y exploracion de fuentes

**47. Ampliacion del encargo de auditoria de fuentes al eje tematico, antes de
lanzarlo.**
Categoria: documentacion. El titular declaro que el eje de mayor interes del
proyecto es temas, proyectos y votaciones, con asistencia en segundo plano. El
encargo, escrito en la sesion 15 y aun sin ejecutar (entrada 45), se amplio antes
de lanzarse: quinta pregunta de meta con seis eslabones desglosados, artefacto de
salida nuevo (veredicto del eje tematico), criterios de exito 10 a 14, cuarto
hallazgo en el panel adversarial, e invariante nuevo que prohibe medir cobertura
sobre muestras convenientes. Se corrigio ademas un invariante que habia quedado
obsoleto: mandaba no tocar dos PRs que la entrada 46 ya habia cerrado.

**48. Ejecucion de la auditoria de fuentes Camara/Senado con panel adversarial:
cuatro veredictos y cinco artefactos.**
Categoria: diagnostico/exploracion. Diez agentes en dos sondeos mas un panel
adversarial de cinco verificadores independientes con codigo propio. El universo
real de la API de la Camara resulto ser de 38 operaciones en 5 servicios, no 49, y
`WSComunes` no existe. P2 queda cerrado como NO por la via de la API (los cinco
WSDL suman 0 `documentation`, 0 `simpleType` y 0 `enumeration`). El eje tematico
recibe veredicto NO: la cadena voto -> proyecto -> materia cierra en 2325 de
122 605 filas de voto (1,90 %), con el cuello de botella en proyecto -> materia
(5 de 381 boletines). El padron del Senado si tiene fuente confiable, distinta de
la ya descartada, verificada 50 de 50 contra BCN. El contrato simetrico D2 recibe
veredicto SI CON LAGUNAS, con cinco lagunas de las cuales una (tres sesiones
centinela que devuelven las 50 filas en ausencia) produciria cifras falsas si no se
maneja. La auditoria ademas refuto la justificacion de la decision D3: existen
cinco colisiones numericas activas entre identificadores de senador y
`diputado_id`, y en cinco de cinco designan personas distintas. Resuelve el
pendiente P-61 y genera los pendientes P-63 y P-66 a P-73.

#### Infraestructura y orquestacion

**50. Guarda de autorregeneracion de intermedios en el orquestador, y correccion
de `procedimiento_actualizacion.md`.**
Categoria: infraestructura. Tras decidir que los intermedios no se versionan
(decision D24), la causa raiz identificada en la entrada 49 se cerro por la via del
codigo: `regenerar_intermedios_si_desalineados()` en `10_utils/10_utils.R:294`,
invocada desde un punto unico en `00_run_all.R:84`, detecta el desfase de sello,
avisa por consola y regenera `32`-`36` desde la captura cruda versionada, o falla
con `stop()` diagnostico si esa captura no esta. La guarda nunca descarga: fuerza
`camara.refrescar = FALSE` y lo restaura con `on.exit`, de modo que el invariante
de cero red no depende del estado que dejo el operador. Ninguna de las tres
funciones de la compuerta (`sellar`, `leer_sellado`, `validar_corte`) fue tocada.
Probado en cuatro escenarios, incluido el de cache ausente, inducido sin borrar ni
mover nada del insumo crudo. Resuelve los pendientes P-64 y P-65. Verificado con 13
de 13 criterios. Absorbe P-64: el mismo documento describia como pseudocodigo, bajo
el rotulo "NO EJECUTAR AUN", un workflow que corre desde el 2026-07-10, y quedo
reescrito como descripcion del workflow real.

### Sesion 17 (v17) — captura cruda del 36 y rescate del nodo Votaciones

#### Extraccion de datos

**51. Captura genuinamente cruda para el paso 36 y rescate del nodo `Votaciones`.**
Categoria: extraccion de datos. El pendiente P-63 estaba caracterizado como trabajo
barato: conservar un nodo que `retornarProyectoLey` ya entrega y que el parser
descartaba, con cero llamadas nuevas. La lectura de los dos archivos refuto la
premisa antes de escribir codigo: `con_cache()` persiste el retorno de la funcion de
descarga (`10_utils.R:228-240`) y en el 36 ese retorno ya es el tibble parseado
(`36:69-104`), de modo que el XML nunca tocaba disco y la carpeta de dato crudo
contenia un derivado del parser. La consecuencia de fondo no era el costo sino que
la guarda de autorregeneracion instalada en la sesion 16 prometia regenerar sin red
algo que, para el paso 36, solo podia reproducir con los campos que ese parser habia
conservado. El titular opto por arreglar la premisa antes de usarla, al mismo precio
que ignorarla. Se ejecuto un encargo autonomo con seis compuertas de precondicion,
doce criterios contrastables y panel adversarial de cuatro verificadores con codigo
propio. El 36 pasa a persistir el XML como texto bajo clave nueva
(`detalle_proyectos_xml_<anio>`) y a derivar el tibble desde esa captura; la captura
anterior quedo intacta en 43 de 43 md5. El nodo resulto tener 14 campos reales y no
los 4 hipotetizados, seis de ellos con atributo de dominio que se conservan con
codigo y glosa. `proyectos_detalle.rds` paso de 5 a 20 columnas manteniendo una fila
por boletin. Cobertura medida: 115 de 115 boletines votados con nodo no vacio, 0 de
266 solo autorados, 723 nodos de votacion, `articulo` no vacio en 619 de 723. La
captura pesa 129,39 K, el 6,3 % del umbral fijado en el encargo. El artefacto
publicado no cambio: 156 de 156 archivos identicos excluido `metadatos.generado`, 0
claves nuevas en el JSON. Resuelve el pendiente P-63 y genera el pendiente P-74.
Verificado con 12 de 12 criterios y panel de 4 de 4 sin hallazgos. Publicado en el
PR #7, mergeado a `main`.

#### Medicion y exploracion de fuentes

**52. Medicion de la llave directa voto -> proyecto, insumo de P-66.**
Categoria: diagnostico/exploracion. El ejecutor reporto que 546 de los 723 nodos de
votacion estaban presentes en `votos.rds` y 245 solo en `votos.rds`; esas dos cifras
coincidian exactamente con el denominador de la decision D26 y su complemento, lo
que era demasiado redondo para ser casualidad, y se pidio medirlo desde el otro
lado. Resulto identidad de conjuntos y no coincidencia: de las filas de `votos.rds`
con boletin no nulo, 84 630 de 84 630 tienen su `votacion_id` en el nodo; de las que
tienen boletin nulo, 0 de 37 975. Por votacion distinta, 546 de 546 de tipo
`Proyecto de Ley` y 0 de 245 del resto (`Otros` 0 de 117, `Proyecto de Resolucion` 0
de 105, `Proyecto de Acuerdo` 0 de 23), con `setequal()` verdadero en ambos
sentidos, porque las votaciones de acuerdo y resolucion no cuelgan de ningun
boletin. El boletin obtenido por llave coincide con el extraido por expresion
regular en 546 de 546, sin discrepancias: el cambio no agregaria cobertura, elimina
la dependencia del formato del texto libre, que es la zona fragil 2 declarada en
v16. La medicion tambien explico los 177 nodos ausentes de `votos.rds` (176 de anos
anteriores a 2026 y 1 del 2026-08-04, un dia despues del corte), y ese ultimo dato
es el que origina P-74. No se implemento nada: por invariante del encargo, la
medicion es insumo de P-66 y no cambio de producto.

### Sesion 18 (v18) — contrato temporal de la captura y reparacion del bot semanal

**53. Medicion del contrato temporal del nodo `Votaciones` (P-74 acto a).**
Medicion read-only en tres fases, sin escrituras fuera de andamios. Encontro 1 de 723
eventos posteriores al corte declarado, en 1 de 115 boletines, y 0 consumidores del
nodo en codigo y en las 106 claves de los 156 JSON. Su hallazgo decisivo no fue la
cifra sino la causa: la captura del paso 36 se descargo el 2026-08-08 bajo una clave
que declara el corte 2026-08-03, mientras las otras siete capturas del mismo corte se
bajaron el dia que la clave dice. Eso movio el problema desde el sello (A67) hacia la
ventana entre descarga y corte declarado, y abrio la via que ninguno de los dos
caminos previstos cubria. Dos afirmaciones del primer borrador, una de ellas
causalmente falsa, fueron derribadas por el panel adversarial y reemplazadas por
medicion, no por texto mas suave.

**54. Contrato temporal de la captura: guarda, registro y reporte, mas contencion en
el 36 (P-74 acto b, decision D31).** El pipeline se detiene antes de escribir una
captura cuya descarga caiga fuera del corte que su clave declara, con escape
explicito de un solo uso; cada captura nueva persiste su fecha real de descarga; y
`run_all()` reporta al cerrar en tres estados (`dentro_de_corte`, `fuera_de_corte`,
`sin_registro`) con denominador. Como contencion, el paso 36 acota el nodo al corte y
emite cuantos eventos descarta sobre cuantos. Las capturas anteriores al contrato no
se reescriben (D24) y quedan en `sin_registro`, que no es conformidad. Verificado con
14 criterios y neutralidad del artefacto publico en ambos destinos.

**55. Reparacion de la guarda circular que tenia roto el refresh semanal (P-65).**
La guarda de autorregeneracion exigia capturas crudas del corte vigente para permitir
continuar, y en el runner esas capturas son exactamente las que la corrida iba a
descargar: circular en el unico camino capaz de romper el ciclo. La corrida
programada del 2026-08-10 ya habia fallado en produccion con 0 de 6 pasos. Se
reparo separando tres estados que la guarda colapsaba en uno, decidiendo la rama de
primera corrida por existencia de archivos en disco y no por `is.na()` del sello (que
confunde ausencia con corrupcion), y unificando la resolucion de corte de
`capturas_crudas_de_paso()`. Verificado en produccion por `workflow_dispatch`: 10 de
10 pasos, y el PR del bot mergeado.

### Sesion 19 (v19) — cierre de los escapes de la guarda de arranque y locale UTF-8

**56. Los dos huecos de la guarda de arranque, cerrados en un solo PR (P-76 y
P-77, decision D33).** El escape `camara.permitir_descarga_inicial` pasa a ser de
un solo uso, simetrico con el del contrato temporal; y la guarda distingue por
primera vez el arranque legitimo del borrado de intermedios, mediante un rastro
propio que ella misma escribe. El diseno que el encargo proponia murio en su
propia compuerta: `.gitkeep` esta trackeado, asi que el directorio de intermedios
existe en todo checkout y `dir.exists()` no discrimina nada; implementarlo habria
detenido al runner en cada corrida. La medicion tambien descarto destrackear
`.gitkeep`, porque la ruta de recuperacion que la propia guarda imprime corre
extractores sueltos y `escribir_atomico()` no crea directorios. Incluye la
correccion de la primera linea del `stop()`, que contaba como desalineados a
archivos inexistentes. Verificado con 14 criterios, cero llamadas de red y 9 de 9
funciones protegidas identicas a `HEAD`.

**57. D31 materializada como archivo de decision (P-78).** La decision operaba en
el codigo desde el PR #8 pero vivia solo en el traspaso. El archivo registra que
afirma y que NO afirma una captura sobre su alcance temporal, las dos
alternativas descartadas, la tension con A67, las siete piezas de la
implementacion y los dos pendientes que abre (P-79, P-81). En la misma sesion se
resolvio descartar las 6 capturas del corte 2026-08-09 que quedaron en cuarentena
fuera del repositorio (P-80).

**58. Guarda de locale UTF-8 en cuatro puntos de arranque (P-59, decisiones D34 y
D35).** Apaga el gatillo 4ter, encendido desde dos aperturas. La instalacion no
fue mecanica: el punto obvio (`10_configuracion.R`) cubre 19 de 28 archivos y
deja fuera al escaner y al camino cuyo texto termina en el mensaje de commit y en
el cuerpo del PR del bot, es decir, en el historial publico; y el punto mas ancho
(`10_utils.R`) quedo descartado porque resolver la ruta del helper desde ahi
exige un paquete en el archivo que define `instalar_si_falta()`, cargado tres
lineas antes de que esa funcion corra. La cobertura se declara sobre el universo
alcanzable por cierre transitivo desde tres raices (13 de 30 archivos), con los
cuatro reproductores congelados de la auditoria 2026-08-07 excluidos y nombrados.
Verificado con 9 criterios, incluida la prueba de la guarda en subproceso con la
locale forzada en las dos direcciones.

### Sesion 20 (v20) — veredicto de fuentes tematicas BCN (P-68)

- **59.** Entrada de P-59 (guarda de locale UTF-8) en `CLAUDE.md`, desbloqueada por
  el merge del PR #11: la lista de "Ultimos cambios" incorpora P-59 como cambio 1,
  la entrada de P-76/P-77 declara su merge, y `10_utils/10_locale.R` se suma a la
  estructura de archivos relevantes. Cierra P-83. Commit `0ecb44e` en `main`.
  Categoria: documentacion.

- **60.** Sondeo de LeyChile y `datos.bcn.cl` como fuentes tematicas alternativas
  (P-68), con encargo, reproductor, manifiesto de 43 llamadas y veredicto.
  Resultado: NO. LeyChile cerrada por techo medido (18 de 422 llego a ser ley; 4
  de 336 en cohorte 2026); `datos.bcn.cl` cerrada por control positivo fallido (3
  de 5) y por cobertura 0 de 422 medida por los portadores correctos. Confirma la
  hipotesis B del veredicto del eje tematico desde el otro lado y acota P-66.
  Categoria: diagnostico/exploracion.

### Sesion 21 (v21) — entidad `proyecto` con tramitacion (P-66, actos A y B)

**61.** Medición del contrato de la entidad `proyecto` contra el corte vigente
(P-66 acto A), con encargo, ficha, reproductor y panel adversarial de tres
agentes. Ocho compuertas, 437 de 600 llamadas, sello del crudo de la Cámara
idéntico entre apertura y cierre. Estableció que el contrato §5.2 del veredicto
estaba escrito sobre un universo que ya no existe (381 contra 427), que el SIL
resuelve 427 de 427, que `etapa` y `estado` llegan sin código de dominio y que
`ley_numero` cubre 28 de 427. Descubrió que el SIL entrega el estado al momento
de la llamada y no al corte declarado, y que el universo de 427 es derivado
(`union(314, 119)`), no descargado. Cierra con diez gates para el titular.
Categoría: diagnostico/exploracion.

**62.** Entidad `proyecto` construida y publicada con tramitación desde el SIL
(P-66 acto B), sobre las diez decisiones del titular (D40-D49) más D50. Incluye:
extractor nuevo `37_extraer_tramitacion.R`; destino de caché parametrizable en
`ruta_cache()` y `con_cache()` con `reportar_estado_capturas()` extendido; crudo
del SIL versionado en `20_insumos/senado/`; 427 JSON en `40_salidas/json/proyectos/`
y en `docs/data/proyectos/` con su índice; métrica de compuerta
`proyectos_con_tramitacion`; y el paso 37 integrado en `00_run_all.R`. Los 155
perfiles quedaron sin diferencia real de dato, verificado por panel independiente
sobre 312 archivos. Categoría: consolidacion/salida.

**63.** El runner reconoce el paso 37 (P-86) y el escape temporal queda verificado en
el escenario del cron (P-90). El registro de un paso del pipeline vivía repartido en
tres estructuras sin sincronizacion forzada, y P-66 habia agregado el 37 tocando solo
`PASOS`: el mensaje de recuperacion de la guarda mandaba a regenerar los pasos 32-36
para un intermedio que produce el 37. Se agrego el 37 a `INTERMEDIOS_PIPELINE`
(`10_utils/10_utils.R:506`), a `capturas_crudas_de_paso()` (`:574`) y a
`PASOS_EXTRACCION` (`00_run_all.R:64`), esta ultima la que realmente imprime la
instruccion. Verificado en ambos sentidos: con `tramitacion.rds` desalineado el mensaje
nombra el 37; con `proyectos.rds` desalineado la instruccion de recuperacion es byte a
byte igual a la de `main` y solo cambia el denominador `1 de 6` a `1 de 7`. Las seis
funciones protegidas quedaron identicas por `deparse()`. P-90 se cerro sin cambio de
codigo: con corte y captura del mismo dia la guarda devuelve `escape = FALSE`.
`run_all()` completo en 14,6 s con cero llamadas de red y 584 de 584 archivos
publicados sin diferencia real. PR #16, sin mergear. Categoria: infraestructura.

**64.** Sondeo de las cuatro vias derivadas del eje tematico (P-92), con panel
adversarial. Los veredictos anteriores habian medido si alguna fuente **entrega** el
tema; este midio si el tema se puede **derivar** de lo que ya esta en disco. Resultado:
el sufijo del numero de boletin cubre 427 de 427 boletines (100 %) y 86 955 de 130 510
filas de voto (66,63 %), produce 29 categorias (21 con n mayor o igual a 5) y supera su
control positivo 5 de 5 contra los boletines con materia oficial. Cruzado con tendencia
en el periodo vigente, 8 de 13 sufijos elegibles superan 20 puntos de brecha con n mayor
o igual a 100 por celda: Economia 44,0, Familia 43,3, Hacienda 39,3, Gobierno Interior
39,3, Trabajo 39,0. El buscador "por Materia" de `camara.cl` quedo bloqueado por
Cloudflare; el lexico sobre el titulo del proyecto fallo su control positivo 3 de 5; y
el lexico sobre el texto de la votacion se quedo sin insumo, porque las 842 de 842
`descripcion` no vacias son 811 etiquetas del molde `Boletin N grados X`. No existe
catalogo oficial codigo a glosa del sufijo en 12 superficies sondeadas, asi que la
asociacion sufijo a comision se rotula como empirica (D52, D53, D42). El panel levanto
que el universo completo agrega dos composiciones de la Camara y cancela signos en 4 de
9 sufijos. 34 llamadas HTTP de 300. El push se detuvo por gobernanza: las muestras
traian 91 correos y 137 telefonos hacia un repositorio publico, y se redactaron 394
campos reescribiendo la rama (D54). PR #17, sin mergear. Categoria:
diagnostico/exploracion.


### Sesion 23 (v23) — P-91 refutado, guarda de registro de pasos (P-93) y auditoria de gobernanza del versionado de crudos

**65.** Diagnostico de P-91 y panel adversarial de PR #16. El traspaso v22 declaraba
el refresh semanal caido desde al menos el 2026-08-10; la medicion del historial
completo de GitHub Actions lo refuto: 10 corridas, ultima verde el 2026-08-17 11:30
UTC (evento `schedule`), racha de fallos consecutivos igual a cero. El run rojo del
2026-08-10 corrio sobre `b619a504`, anterior a `5423541`, que es el commit que le dio
a la guarda la rama de primera corrida; el log del run verde lo confirma de forma
independiente (`Primera corrida del corte 2026-08-17: 0 de 6 archivos ... sin rastro
de arranque previo`, y despues `39_consolidar: Procedencia validada: 7 intermedios`).
El portal no se actualizaba porque el PR de refresh esperaba merge, que es el costo
declarado en la cabecera del propio workflow. En la misma corrida se ejecuto el panel
adversarial que la sesion 22 no alcanzo a correr: dos agentes independientes en
worktrees separados dieron PASA concordante en las cuatro pruebas (calibracion,
mensaje que nombra el paso 37, salida identica a `main` salvo el denominador, cuerpo
de la guarda identico por `deparse()`). Los dos hallaron por separado un defecto
colateral preexistente: el `stop()` nombraba `20_insumos/camara/` para una captura que
vive en `senado/`. Categoria: diagnostico/exploracion.

**66.** Guarda de sincronia del registro de pasos (P-93) y directorio del mensaje
derivado en vez de escrito a mano. `verificar_registro_pasos()` comprueba, para cada
paso esperado, tres membresias (`PASOS_EXTRACCION`, `INTERMEDIOS_PIPELINE` y la rama
de `capturas_crudas_de_paso()`), tres sentidos inversos y dos de coherencia de
excepciones, y se invoca en la entrada de `run_all()` antes de la guarda de P-65. La
regla fijada es que el registro es obligatorio por defecto y las exclusiones viven en
`PASOS_SIN_INTERMEDIO` (D55): una lista de incluidos deja al paso nuevo fuera en
silencio, que es exactamente como se perdio el 37 en P-66. El mapa paso->intermedio
no existia y se declaro como campo `intermedios` dentro de `PASOS`, no como lista
aparte, para no crear una quinta estructura desincronizable. Verificacion: control
conocido-bueno en silencio (stdout 0, stderr 0, retorno invisible), `run_all()`
completo identico entre rama y `main` (117 lineas, 7 pasos, 0 red), cinco escenarios
de fallo que detienen nombrando el elemento, y con el paso 38 escrito de verdad el
`stop()` que sale es el de P-93 y no el de P-65. Reconstruido el estado pre-#16, la
guarda habria atrapado el 37 en la primera corrida. El literal del directorio del
mensaje paso a derivarse de la ruta real: los tres escenarios (falta la del 37 ->
`senado/`; falta una de la Camara -> `camara/` sin regresion; faltan ambas -> los dos)
quedaron correctos, y `deparse()` acota toda la divergencia a un bloque contiguo del
mensaje. Panel adversarial de dos agentes, PASA concordante. PR #19, sin mergear.
Categoria: infraestructura.

**67.** Auditoria de gobernanza del versionado de crudos (P-99), sin cambio de codigo.
Se establecio que `.github/workflows/refresh-semanal.yml:115` enumera rutas a mano y
omite `20_insumos/senado`, de modo que de nueve cortes solo `20260812` tiene captura
del SIL y la subio el titular a mano (`b4b0bcd`): 0 de 8 commits del bot tocaron ese
directorio, y la promesa de P-65 de regenerar cualquier intermedio sin red no se
cumple para el paso 37. La auditoria de dato personal sobre la captura versionada dio
cero en todo (3 271 894 caracteres barridos, 0 correos, 0 RUT, 0 telefonos) con el
arnes calibrado: 5 de 5 patrones vivos contra senuelos sinteticos y un senuelo
inyectado en la columna `xml` del dato real detectado, tras corregir dos defectos del
propio arnes que habrian producido un cero falso. El diseno inicial (`git add
20_insumos` completo) fue refutado con datos: invierte el regimen de fallo de "solo
entra lo nombrado" a "entra todo lo no excluido", y al otro lado de esa linea esta el
material que `.gitignore:50-56` excluye (padron del Senado con 157 correos y 53
telefonos nominales), sobre el que el proyecto ya habia fallado en contra. El
rediseno (D56) deriva las rutas de `DIRECTORIOS_CRUDO` (`10_utils/10_utils.R:249`,
declaracion unica en el repo) y agrega una validacion del conjunto staged que mata el
job ante cualquier ruta intrusa. Decidido y escrito como encargo; no implementado.
Categoria: diagnostico/exploracion.

### Sesion 24 (v24) — cierre de P-99 y de las tres deudas de derivacion, las cuatro en produccion; el barrido de contenido no cierra

**68.** Implementacion de P-99: el refresh versiona las capturas crudas que R declara.
El paso de commit del workflow dejo de enumerar rutas a mano y pasa a consumir la
salida de `rutas_versionables_crudo()`, helper nuevo que devuelve
`file.path("20_insumos", DIRECTORIOS_CRUDO)`, de modo que la unica declaracion de
que versiona el bot vive en R y no en dos listas que pueden desincronizarse. Entre
el `git add` y el `git commit` se agrego una validacion en R que mata el job
nombrando cualquier ruta staged no declarada, lo que convierte a `.gitignore` en
segunda linea de defensa en vez de la unica frente al padron del Senado. Se probo
que la compuerta falla cuando debe (ruta intrusa bajo `territorio/`, salida 1
nombrandola) y calla cuando debe, y se corrio el workflow real desde la rama:
`conclusion = success`, 1 251 rutas staged y 1 251 declaradas, 0 bajo `territorio/`.
Sobre `origin/refresh/2026-08-20`, el conteo por subdirectorio de `20_insumos/` paso
de 57/3/2 a 63/5/2: las dos altas del Senado son la medicion que cierra P-99.
Categoria: automatizacion.

**69.** Merge de los tres PR pendientes y devolucion del dato fresco a produccion.
PR #19 (guarda de sincronia del registro de pasos, P-93) mergeado en `f5b3869`; PR
#21 (el cambio de P-99) y PR #20 (el corte 2026-08-20) mergeados en ese orden, con
la verificacion previa de que los blobs de los tres archivos compartidos eran
identicos entre `origin/main` y la rama del bot, de modo que el merge del segundo no
revertia el primero. Con eso, `main` queda con la primera captura cruda del Senado
versionada por el bot en la historia del proyecto (antes solo existia la que el
titular subio a mano en `b4b0bcd`), y la guarda de P-93 corrio por primera vez en el
runner, en silencio. `CLAUDE.md` documenta desde aqui que `DIRECTORIOS_CRUDO` decide
tambien que versiona el bot, y no solo que vigila el contrato temporal de P-74.
Categoria: integracion/repo.

**70.** Derivacion de literales y localizacion del `switch` por recorrido (P-100,
P-101, P-102), con arnes versionado. `verificar_registro_pasos()` dejo de localizar
el `switch` de `capturas_crudas_de_paso()` con `body(...)[[2]]`, que asumia posicion
sintactica y degradaba a falso positivo ante cualquier sentencia previa; el mensaje
de faltantes se generalizo a `20_insumos/` donde el vector esta vacio por
construccion, para no nombrar un subdirectorio que puede ser el equivocado; y seis
literales de subdirectorio (no dos ni cinco, como estimaban dos inventarios previos
que miraban partes distintas del arbol) pasaron a derivar de `DIRECTORIOS_CRUDO`. El
trabajo costo tres rondas y tres paneles adversariales: la primera introdujo defectos
en el barrido, la segunda un falso negativo al cerrar un falso positivo inalcanzable,
y la tercera revirtio esa correccion byte a byte y agrego el arnes que nunca habia
existido (`50_verificar_localizador_p100.R`, 32 casos, salida 1 cuando uno falla).
Verificacion: control conocido-bueno 131/131 lineas y 1 242/1 242 salidas con md5
identico, 0 red, cinco escenarios de P-93, 19/19 formas de AST y 22/22 rutas
equivalentes. PR #22. Categoria: infraestructura.

**71.** Compuerta de contenido para el crudo versionado (P-105): construida, medida y
no incorporada. La compuerta de P-99 valida rutas y no contenido, asi que un archivo
con datos personales y nombre plausible bajo `camara/` o `senado/` pasa las dos
barreras. Se construyo una funcion de barrido en R con los cinco patrones calibrados
en la auditoria de P-99 y un paso del job que la invoca, y se midio el corpus
vigente: 70 archivos trackeados, limpio 70, hallazgos 0, ilegible 0, sobre 103 827 065
caracteres en 2,93 s, con el limpio sobreviviendo a la reconciliacion bytes contra
caracteres. Dos paneles adversariales la rechazaron por tres defectos, el central de
diseno: seis de siete archivos con el mismo senuelo dentro fueron declarados
`limpio` porque el barrido nunca comparo caracteres escaneados contra bytes en disco,
que es la unica comprobacion que distingue "no pude leerlo" de "esta limpio". Queda
aislada en la rama `fix/encargo-a-derivacion-y-barrido` (`ff71730`), intacta, como
insumo de su propio encargo. Categoria: automatizacion.

**72.** Los dos documentos normativos dejan de versionarse (decision del titular,
commit `c1e18fd`, 2026-08-24). `POLITICA_PROYECTO.md` y
`SETTINGS_Y_PROMPTS_OPERACIONALES.md` salen del repositorio (2 478 lineas) y pasan a
vivir como copia local cubierta por `.gitignore`. La decision viajo dentro de PR #22,
que es de codigo, y por eso se midio antes de mergear: `c1e18fd` solo agrega dos
lineas a `.gitignore` y no da de baja ninguna regla, y ningun archivo deja de estar
ignorado (2 896/2 896 de `20_insumos/exploracion/` antes y despues; los 40 que el
barrido marca, 40/40, contados con `git check-ignore`). Consecuencia abierta: 36
archivos versionados citan los normativos y `CLAUDE.md` lo hacia en cinco puntos como
fuente de gobernanza; se agrego una clausula en su cabecera y las otras cuatro
referencias siguen apuntando a archivos ausentes de un clon fresco. Categoria:
documentacion.

### Sesion 25 (v25) — diagnostico de apertura y de reanudacion tras tres meses; sin cambios de codigo

**73.** Remedición de apertura y diagnóstico del estado del proyecto tras tres meses sin sesión (sesión 25, sin cambios de código). La Fase A apagó el gatillo 4ter (guarda de locale idéntica a la plantilla), reformuló P-112 (la tabla queda congelada con `diferido` y la brecha crece en cada cierre) y P-111 (los normativos volvieron a versionarse en el commit de alineación de `.gitignore`, y lo que queda es `CLAUDE.md`), y redujo P-60. Al retomar se midió que `main` sigue en el corte 2026-08-20 con 11 ramas de refresh sin mergear y ninguna posterior al 2026-11-09 (P-113), y que la reescritura de historia que quitó la atribución dejó 18 de 33 refs de PR en GitHub alcanzando commits con atribución (P-114). Es el insumo de la ruta de la sesión 26.

### Sesion 26 (v26) — refresh reparado y corte 2026-12-24 publicado (P-113), historial de quienes dejan el cargo, cambio de año (P-115) y cierre de la deuda documental y de derivacion

**74.** El refresh vuelve a publicar (P-113). Seis corridas habían fallado entre el 2026-11-16 y el 2026-12-21 por cinco causas distintas de la fuente y del entorno. El refresh ahora se detiene por el dato y no por la fuente: la tramitación se hereda si el SIL no responde (D63), la API completa el distrito que el insumo territorial no cubre (D64), el workflow comprueba los paquetes antes de correr y tiene un segundo intento los miércoles. El `.gitignore` reabre los datos que el bot versiona, autorizados en `50_datos_versionados_autorizados.md`. Se mergearon el corte 2026-11-09 y el 2026-12-24, y los refresh superados se cerraron sin merge. PR #33, #34 y #35.

**75.** Historial de quienes entran y salen del cargo, pedido por el titular («no se deben perder esos datos»). Quien deja el cargo conserva su ficha con la fecha de término, quien asume lleva la de inicio, la asistencia se mide sobre el tiempo de ejercicio y los escaños cuentan solo a quienes ejercen (D65, D66). Las capturas de integrantes pasan a ser ese historial. PR #34.

**76.** El portal acumula los años del periodo (P-115, D67). El año de las consultas estaba escrito a mano y desde enero el refresh habría corrido en verde sin datos nuevos. Ahora sale del corte y suma desde 2026; la primera captura de un año cerrado hecha desde el 30 de enero es definitiva. PR #36.

**77.** Los arneses sin red corren en cada PR que toca código (P-110), en el workflow `verificacion.yml`. PR #36.

**78.** El Partido Cristiano de Chile se clasifica como derecha, por decisión del titular (D68). Una tendencia nula deja de mostrarse como «Independiente» y pasa a «Sin clasificar», y el PR del refresh avisa cuando aparece un partido nuevo. PR #37.

**79.** Se acepta el residuo de atribución en los refs de PR de GitHub (P-114, D69), por decisión del titular: no se pide purga ni se recrea el repositorio. PR #37.

**80.** Ordenación del repositorio (P-60), con el bloque de versionado registrado. El censo del kit pasa de 2548 desvíos a 0, con las excepciones declaradas con su motivo; los scripts de sondeo que existían solo en una estación entran a `andamios/exploracion/`. PR #38.

**81.** Documentación al día con el código (P-103, P-106, P-111 y P-112). `README.md` y `documentacion_tecnica_v1.md` reescritos, `CLAUDE.md` con el régimen vigente de los normativos, la columna N de este backlog cuadrada con el detalle, y la comparación de SETTINGS con el instrumento de cierre, que deja una divergencia para el kit. PR #36 y #38.

**82.** Revisión completa de lo trabajado en la sesión, pedida por el titular. Una auditoría con código que no comparte funciones con el pipeline confirmó lo publicado, y la lectura adversarial encontró seis defectos en lo que ya se daba por cerrado; el principal, que una respuesta incompleta de la API podía borrar sesiones con el control en verde. Desde aquí ninguna sesión, votación ni cese declarado ya publicado desaparece (D70). La auditoría queda en `50_auditar_corte_publicado.R`. PR #38.

**83.** La captura de cada paso se declara en una lista con nombre (D71). Cierra P-107, P-108 y P-109 eliminando el recorrido del árbol de sintaxis que los producía; las rutas de captura son idénticas a las anteriores. PR #39.

**84.** El PR semanal del refresh avisa en su título cuántos refresh anteriores siguen sin mergear y los nombra en el cuerpo, para que la acumulación de agosto a noviembre no vuelva a pasar sin aviso. PR #39.

**85.** El invariante 6 de `CLAUDE.md` describe el régimen vigente del `.gitignore`: ignora los datos por defecto y reabre los autorizados. Decía lo contrario desde la plantilla común de la cartera. Autorizado por el titular.

### Sesion 27 (v27) — compuerta de contenido del refresh (P-105), seccion de proyectos por comision (P-94) y rechazos publicados como unanimes (P-116); tres PR abiertos, con orden de merge declarado

**86.** El refresh mira el contenido de lo que publica (P-105, D72). Una compuerta barre todo lo versionado antes del commit del bot, y en cada PR que toca código o datos, y se detiene ante un RUT, un correo, un teléfono, un campo que los identifique o un archivo que no pudo mirar entero. Reemplaza al barrido de la sesión 24, que declaraba limpio lo que no leía (entrada 71). PR #40, abierto al cierre: se mergea después de ver la corrida programada del 2026-12-28.

**87.** El portal gana la sección «Proyectos por comisión» (P-94, D73): agrupa los proyectos por la terminación del boletín, nombra cada grupo por la comisión donde partió la mayoría y muestra cómo votó cada tendencia en la votación en general. El titular aprobó el rótulo, la medida y la pantalla sobre maquetas. Es la primera agrupación de proyectos del portal y cierra la búsqueda de un eje temático que venía desde la sesión 16. PR #41, abierto al cierre: va después del refresh del 2026-12-28 y del PR #40.

**88.** La sección nueva avisa cuando su título no describe los votos que muestra, aprobado por el titular con dos maquetas: la ficha dice dónde partió cada proyecto votado que no salió de la comisión del título, y los grupos con uno o dos proyectos votados van al final de la lista, bajo un aviso. Se corrigieron además tres textos que serían falsos con datos que hoy no existen. PR #41.

**89.** Corrección de 481 votaciones rechazadas que el portal publica como «Unánime» (P-116, D74). La fuente escribe esa glosa donde su código es de rechazo; ahora se publica el resultado de la votación misma. En el mismo cambio, los nombres de ocho proyectos dejan de llevar `&quot;` a la vista. PR #42, abierto al cierre y listo para mergearse antes del refresh del 2026-12-28; el dato se corrige con el primer refresh posterior al merge.

## Delta del backlog

- **v01:** primer backlog, 5 entradas nuevas (1-5), taxonomia inicial propuesta.
- **v02:** 3 entradas nuevas (6-8). Refinamiento de conteos de la taxonomia
  (extraccion de datos 1->2, documentacion 1->2, decision metodologica 1->2);
  sin reclasificaciones ni renumeracion de entradas previas.
- **v03:** 6 entradas nuevas (9-14). Taxonomia ampliada con tres categorias
  nuevas (interfaz/dashboard, diagnostico/exploracion, integracion/repo) para
  reflejar el trabajo de la sesion 3; conteos actualizados (infraestructura
  1->2, extraccion 2->3, consolidacion 1->2). Sin renumeracion ni reescritura de
  entradas 1-8.
- **v04:** 5 entradas nuevas (15-19). Taxonomia ampliada con dos categorias
  nuevas (automatizacion, decision de alcance); conteos actualizados
  (infraestructura 2->3, integracion/repo 1->3). Objetivo del proyecto
  actualizado para reconocer el alcance Congreso completo (entrada 19). Sin
  renumeracion ni reescritura de entradas 1-14.
- **v05:** 0 entradas nuevas. Sesion de diseno sin cambios contables segun la nota
  metodologica (evaluacion del diagnostico v01 del Senado y preparacion del encargo
  v02); nacieron dos pendientes de diseno (modulo biblioteca historica, barrido de
  opendata) que viven en el traspaso, no en el backlog.
- **v06:** 4 entradas nuevas (20-23). Conteos actualizados (diagnostico/exploracion
  1->4, decision metodologica 2->3). Sin categorias nuevas. Sin renumeracion ni
  reescritura de entradas 1-19. Nota: la entrada 20 desinfla el pendiente 11
  (opendata.congreso.cl resulto ser un portal de documentacion, no una fuente).
- **v07 (incorporado en la sesion 12):** 3 entradas nuevas (24-26), copiadas
  verbatim desde `backlog_entradas_sesion_7.md`. Conteos actualizados
  (integracion/repo 3->4, diagnostico/exploracion 4->6). Sin categorias nuevas.
  Sin renumeracion ni reescritura de entradas 1-23.
- **v08 (incorporado en la sesion 12):** 3 entradas nuevas (27-29), derivadas de
  `traspaso_cierre_v08.md` §4-§5, que declara 3 entradas (una por cambio) con las
  categorias ad hoc "infraestructura/reproducibilidad" (+1) y "frontend/presentacion"
  (+2). Esas etiquetas se mapean por significado a las categorias canonicas ya
  existentes: infraestructura 4 y interfaz/dashboard 4. Se mapea en vez de crear
  categorias nuevas porque la taxonomia canonica del backlog manda sobre las
  etiquetas de un traspaso, y porque duplicar categorias por sinonimia rompe la
  exclusividad mutua por intencion primaria (§2.2.5). Sin renumeracion ni
  reescritura de entradas 1-26.
- **v09 (incorporado en la sesion 12):** 0 entradas nuevas. Sesion de higiene e
  integracion de git; el propio `traspaso_cierre_v09.md` §5 declara que las
  operaciones de git no son cambios de producto. Se registra como fila de 0 cambios
  en el resumen estadistico y como nota de sesion en el detalle cronologico, sin
  entradas numeradas. Sin refinamientos de taxonomia ni reclasificaciones.
- **v10 (incorporado en la sesion 12):** 1 entrada nueva (30), segun el delta
  declarado en `traspaso_cierre_v10.md` §5 (la Capa 2 es un cambio de producto; los
  nueve cambios de su §4 son las acciones tecnicas que la implementan, no cambios
  distinguibles del titular). Conteo actualizado (extraccion de datos 3->4). Sin
  categorias nuevas. Sin renumeracion ni reescritura de entradas 1-29.
- **v11 (incorporado en la sesion 12):** 2 entradas nuevas (31-32), segun el delta
  declarado en `traspaso_cierre_v11.md` §5. Conteos actualizados (integracion/repo
  4->5, extraccion de datos 4->5). Sin categorias nuevas. Sin renumeracion ni
  reescritura de entradas 1-30. Nota: la entrada 32 implementa la decision D2 de la
  entrada 23 (contrato de asistencia simetrico), fijada cinco sesiones antes.
- **Mapeo declarado de las entradas 30 y 32.** Ambas se clasifican en `extraccion de
  datos` por intencion primaria: el trabajo nuclear en las dos fue extender lo que el
  pipeline extrae y persiste (join territorial en el `32`; bloque nominal en el `33`),
  aunque ambas terminen visibles en el JSON publicado. Se prefirio mapear a la
  categoria canonica existente antes que abrir categorias nuevas por matiz, que
  romperia la exclusividad mutua por intencion primaria (§2.2.5).
- **v12:** 2 entradas nuevas (33-34). Conteos actualizados (automatizacion 1->2,
  documentacion 2->3). Sin categorias nuevas. Sin renumeracion ni reescritura de
  entradas 1-32. **Lo que NO se conto, declarado para que una sesion futura no lo
  duplique:** el merge y la publicacion de la Capa 3 ocurrieron materialmente en la
  sesion 12, pero ya estan registrados dentro de la entrada 32 con su hash
  (`70263cf`), porque v11 §5 declaro la Capa 3 completa como una de sus dos entradas;
  el push del cierre de la s11 y el commit de consolidacion son operaciones de git
  (precedente de la sesion 9); y la medicion del workflow es el diagnostico que
  fundamenta la entrada 33, no un cambio distinguible por si mismo.
- **Deuda de memoria saldada.** Con la consolidacion de la sesion 12 el canonico
  cubre las sesiones 1 a 12 sin huecos. El archivo de trabajo
  `backlog_entradas_sesion_7.md` quedo superado y se retiro en el commit `a527a95`.
- **Discrepancia heredada abierta:** ver el bullet siguiente y la nota bajo la tabla
  de clasificacion tematica.
- **Discrepancia heredada abierta:** la columna de N de la clasificacion tematica
  sumaba 24 con un total declarado de 23 desde antes de esta consolidacion. Se deja
  registrada y no se corrige en silencio; ver la nota bajo la tabla.
- **v13:** 1 entrada nueva (35). Conteo actualizado (automatizacion 2->3); suma de
  la columna 35->36 y porcentajes recalculados sobre 36. Sin categorias nuevas. Sin
  renumeracion ni reescritura de entradas 1-34. La discrepancia heredada sigue
  abierta con el mismo signo (columna 36, entradas 35). **Lo que NO se conto,
  declarado para que una sesion futura no lo duplique:** la poda de nueve ramas y el
  push del cierre de la s12 son operaciones de git, no cambios de producto
  (precedente de la sesion 9); el merge del PR #1 (corte del 25) es una corrida
  rutinaria del refresh ya automatizado, no un cambio distinguible (el "primer
  refresh real en produccion" ya esta contado en `integracion/repo`, sesion 4); y el
  push de `15be859` publica la ola canonica S-01, que es trabajo de una sesion
  BIBLIOTECA de cartera, no de este proyecto.
- **v14:** 1 entrada nueva (36). Conteo actualizado (interfaz/dashboard 4->5); suma
  de la columna 36->37 y porcentajes recalculados sobre 37 (suman 99,9 por redondeo).
  Sin categorias nuevas. Sin renumeracion ni reescritura de entradas 1-35. La
  discrepancia heredada sigue abierta con el mismo signo y la misma unidad (columna
  37, entradas 36). **Lo que NO se conto, declarado para que una sesion futura no lo
  duplique:** el merge del PR #2 (corte del 27) es una corrida rutinaria del refresh
  ya automatizado, mismo criterio con que v13 excluyo el PR #1; las dos correcciones
  de la revision visual son iteraciones dentro de la entrada 36, no cambios
  distinguibles del titular; y el `git pull` y el push del cierre son operaciones de
  git (precedente de la sesion 9).
- **v15:** 9 entradas nuevas (37-45). Conteos actualizados (consolidacion/salida
  2->3, extraccion de datos 5->6, documentacion 3->6, integracion/repo 5->6,
  diagnostico/exploracion 6->9); suma de la columna 37->46 y porcentajes
  recalculados sobre 46 (suman 99,9 por redondeo a un decimal; recuento
  programatico de esta sesion). Sin categorias nuevas. Sin renumeracion ni
  reescritura de entradas 1-36. La discrepancia heredada sigue abierta con el
  mismo signo y la misma unidad (columna 46, entradas 45). **Mapeo de las
  etiquetas del traspaso a la taxonomia canonica**, declarado porque la §5 de
  v15 usa etiquetas ad hoc: "deuda tecnica" -> consolidacion/salida (37) y
  extraccion de datos (38), segun que artefacto cambia; "administrativo" ->
  integracion/repo (40); "deuda de datos" y "verificacion" ->
  diagnostico/exploracion (41, 43, 44); "documentacion" se mantiene (39, 42,
  45). Se prefirio mapear a las categorias existentes antes que abrir
  categorias nuevas por matiz, que romperia la exclusividad mutua por intencion
  primaria (§2.2.5), mismo criterio que la consolidacion de v12. **Lo que NO se
  conto, declarado para que una sesion futura no lo duplique:** la correccion
  del log de ejecucion y la medicion de sus cifras (§4.5 de v15) son higiene
  documental sobre un artefacto de la propia sesion, no un cambio de producto;
  el archivado de los traspasos previos bajo `traspasos/archivo/` es aplicacion
  de una regla de politica vigente (1.3.1), no una solicitud distinguible; y el
  push del cierre y los commits de documentacion son operaciones de git
  (precedente de la sesion 9).
- **v16:** 5 entradas nuevas (46-50). Conteos actualizados (infraestructura 4->6,
  documentacion 6->7, diagnostico/exploracion 9->10, integracion/repo 6->7); suma de
  la columna 46->51 y porcentajes recalculados sobre 51 (suman 100,1 por redondeo a
  un decimal). Sin categorias nuevas. Sin renumeracion ni reescritura de entradas
  1-45. La discrepancia heredada sigue abierta con el mismo signo y la misma unidad
  (columna 51, entradas 50). **Mapeo declarado:** la entrada 46 va a
  `integracion/repo` y no a `consolidacion/salida` porque su intencion primaria fue
  resolver y mergear dos PRs en conflicto, no cambiar la forma del JSON (el cambio de
  forma ya estaba contado en la entrada 37 de v15); las entradas 49 y 50 van ambas a
  `infraestructura` porque su objeto es la reproducibilidad del pipeline, no el dato
  publicado, que quedo identico en 156 de 156 artefactos. **Lo que NO se conto,
  declarado para que una sesion futura no lo duplique:** el merge del PR #3 (corte
  del 2026-08-03) es una corrida rutinaria del refresh ya automatizado, mismo
  criterio con que v13 y v14 excluyeron los PRs #1 y #2; los merges de los PRs #5 y
  #6 son la publicacion de artefactos ya contados en las entradas 48 y 50; la
  correccion del reproductor de la auditoria (cacheaba un HTTP 500 como si fuera el
  descriptor) es higiene sobre un artefacto de la propia sesion, no un cambio de
  producto; el `.gitignore` del cache de exploracion es gobernanza aplicada dentro de
  la entrada 48; y el push del cierre y los commits de documentacion son operaciones
  de git (precedente de la sesion 9).
- **v17:** 2 entradas nuevas (51-52). Conteos actualizados (extraccion de datos
  6->7, diagnostico/exploracion 10->11); suma de la columna 51->53 y porcentajes
  recalculados sobre 53 (suman 100,1 por redondeo a un decimal; recuento
  programatico de esta sesion, `conteo_cierre_v17.R`). Sin categorias nuevas. Sin
  renumeracion ni reescritura de entradas 1-50. La discrepancia heredada sigue
  abierta con el mismo signo y la misma unidad (columna 53, entradas 52).
  **Mapeo declarado:** la entrada 51 va a `extraccion de datos` y no a
  `infraestructura`, pese a que su mitad mas estructural es el rediseno de la
  captura, porque la intencion primaria del titular fue obtener un dato que se
  estaba descartando; el rediseno fue el medio que esa obtencion exigio, no el fin
  (criterio inverso al aplicado a las entradas 49 y 50 de v16, cuyo objeto era la
  reproducibilidad y no el dato). La entrada 52 se cuenta pese a no haber sido una
  solicitud literal del titular: nacio de una sospecha que el titular planteo
  explicitamente sobre dos cifras del reporte, produjo un veredicto propio y cambia
  el diseno de P-66, mismo criterio con que v16 conto la entrada 48. Se declara
  aqui por si una sesion futura juzga que el criterio fue laxo. **Lo que NO se
  conto, declarado para que una sesion futura no lo duplique:** el merge del PR #7
  es la publicacion del artefacto de la entrada 51, mismo criterio con que v16
  excluyo los merges de los PRs #5 y #6; la correccion del comentario obsoleto de
  `10_utils.R:403` y la del chequeo de neutralidad que dio falso positivo son
  higiene sobre artefactos de la propia sesion; la verificacion del estado de `git`
  que disolvio la contradiccion entre `f1584b8` y `2cd04cd` es lectura de estado, no
  cambio de producto; y el push del cierre y los commits de documentacion son
  operaciones de git (precedente de la sesion 9).


- **v18:** 3 entradas nuevas (53-55). Conteos actualizados (infraestructura 6->7,
  diagnostico/exploracion 11->12, automatizacion 3->4); suma de la columna 53->56 y
  porcentajes recalculados sobre 56 (recuento programatico en R exigido por el
  paquete de cierre, con parada si difiere de lo declarado). Sin categorias nuevas.
  Sin renumeracion ni reescritura de entradas 1-52. La discrepancia heredada sigue
  abierta con el mismo signo y la misma unidad (columna 56, entradas 55).
  **Mapeo declarado:** la entrada 54 va a `infraestructura` y no a `extraccion de
  datos` pese a tocar el paso 36, porque su intencion primaria fue fijar una
  propiedad del sistema (que una clave no pueda mentir sobre su dato) y no obtener
  dato nuevo; criterio inverso al aplicado a la entrada 51 de v17. La entrada 55 va a
  `automatizacion` y no a `infraestructura` porque el objeto reparado es el unico
  camino desatendido del proyecto y su intencion primaria fue restituir el refresh
  automatico, aunque el arreglo viva en `10_utils.R`. **Lo que NO se conto, declarado
  para que una sesion futura no lo duplique:** el cierre retroactivo de la sesion 17
  (archivado del v16, commit del traspaso y correccion de dos entradas de
  `CLAUDE.md`) son operaciones de git y documentacion interna, precedente de la
  sesion 9 y del delta de v17; los merges de los PRs #8, #9 y #10 son la publicacion
  de los artefactos de las entradas 54 y 55, mismo criterio con que v16 y v17
  excluyeron los merges de los PRs #5, #6 y #7; la corrida por `workflow_dispatch` es
  la verificacion de la entrada 55, no un cambio de producto; y la descarga no
  solicitada de 3230 llamadas es un error del asistente, que por la nota metodologica
  no cuenta y queda registrado en el §15 del traspaso.

- **v19:** 3 entradas nuevas (56-58). Conteos actualizados (infraestructura 7->8,
  documentacion 7->8, automatizacion 4->5); suma de la columna 56->59 y
  porcentajes recalculados sobre 59 (recuento programatico en R exigido por el
  paquete de cierre, con parada si difiere de lo declarado). Sin categorias
  nuevas. Sin renumeracion ni reescritura de entradas 1-55. La discrepancia
  heredada sigue abierta con el mismo signo y la misma unidad (columna 59,
  entradas 58). **Mapeo declarado:** la entrada 56 va a `automatizacion` y no a
  `infraestructura`, mismo criterio con que v18 clasifico la entrada 55: el objeto
  reparado es el camino desatendido del proyecto, aunque el arreglo viva en
  `10_utils.R`. La entrada 58 va a `infraestructura` y no a `documentacion` pese a
  producir un marcador, porque su intencion primaria fue fijar una propiedad del
  entorno de ejecucion. Las tres decisiones de diseno de la sesion (D33, D34, D35)
  no se cuentan aparte: son el contenido de las entradas 56 y 58, no cambios
  distinguibles. **Lo que NO se conto, declarado para que una sesion futura no lo
  duplique:** la correccion de la primera linea del `stop()` es parte de la entrada
  56, no un cambio propio, porque nacio del panel adversarial de ese mismo PR y
  vive en su diff; el descarte de las 6 capturas en cuarentena (P-80) es una
  decision sobre archivos que nunca estuvieron en el repositorio y se registra en
  la entrada 57; los dos encargos, los dos arneses y los dos logs son instrumentos
  de las entradas 56 y 58; y los PRs #11 y #12 quedaron abiertos al cierre, asi que
  su merge, cuando ocurra, es la publicacion de artefactos ya contados y no cuenta,
  mismo criterio con que v16, v17 y v18 excluyeron los merges de los PRs #5 a #10.
- **v20:** 2 entradas nuevas (59-60). Conteos actualizados
  (diagnostico/exploracion 12->13, documentacion 8->9); suma de la columna 59->61 y
  porcentajes recalculados sobre 61 (recuento programatico en R exigido por el
  paquete de cierre, con parada si difiere de lo declarado). Sin categorias nuevas.
  Sin renumeracion ni reescritura de entradas 1-58. La discrepancia heredada sigue
  abierta con el mismo signo y la misma unidad (columna 61, entradas 60). Mapeo
  declarado y exclusiones: ver el bloque BACKLOG_DELTA del paquete de cierre v20,
  reproducido aqui en lo esencial: la entrada 60 va a `diagnostico/exploracion` y
  no a `extraccion de datos` porque su intencion primaria fue determinar si una
  fuente sirve, no obtener dato para el producto, mismo criterio con que v16
  clasifico la auditoria de fuentes Camara/Senado (P-61). NO se contaron: el merge
  de los PRs #11 y #12 (v19 ya los declaro como publicacion de artefactos
  contados); la higiene del stash y su preservacion como rama `wip-sesion6`; los
  tres defectos del reproductor corregidos en la misma corrida; las decisiones
  D36-D39, contenido de la entrada 60; y el lote Q, verificacion adversarial de esa
  misma entrada.
- **v22:** 2 entradas nuevas (63-64). Conteos actualizados (infraestructura 8->9,
  diagnostico/exploracion 14->15); suma de la columna 63->65 y porcentajes recalculados
  sobre 65 (recuento programatico en R exigido por el paquete de cierre, con parada si
  difiere de lo declarado). Sin categorias nuevas. Sin renumeracion ni reescritura de
  entradas 1-62. La discrepancia heredada sigue abierta con el mismo signo y la misma
  unidad (columna 65, entradas 64). NO se contaron: los tres defectos de medicion
  corregidos dentro de las mismas corridas (el separador del extractor de comision, el
  cruce de codigos por ancho de texto y el falso "discrimina" por `ray-id` de
  Cloudflare); el descubrimiento de P-91, que es un pendiente y no un cambio; las
  decisiones D51-D54, contenido de las entradas 63 y 64; y los PR #16 y #17, que
  quedaron abiertos al cierre, asi que su merge, cuando ocurra, es la publicacion de
  artefactos ya contados, mismo criterio con que v19 y v20 excluyeron los merges
  anteriores. **Declarado y no reparado aqui:** el bullet de delta de v21 no existe en
  este archivo (verificado con `grep -n "^- \*\*v[0-9]"` en la sesion 22), pese a que
  sus entradas 61-62 y su fila del resumen si estan. No se reconstruye de memoria;
  queda como P-98.

- **v23:** 3 entradas nuevas (65-67). Conteos actualizados (infraestructura 9->10,
  diagnostico/exploracion 15->17); suma de la columna 65->68 y porcentajes recalculados
  sobre 68 (recuento programatico en R exigido por el instrumento de cierre v8).
  Taxonomia: sin cambios; las tres entradas caen en categorias existentes
  (diagnostico/exploracion x2, infraestructura x1). Sin renumeracion ni reescritura de
  entradas 1-64. La discrepancia heredada sigue abierta con el mismo signo y la misma
  unidad (columna 68, entradas 67). **Lectura:** La sesion confirma el peso creciente
  de diagnostico/exploracion, que ya era la categoria mayor: dos de las tres entradas
  son mediciones que cambiaron una decision, y una de ellas refuto un bug heredado del
  traspaso anterior. El patron util no es cuanto se construyo sino cuantas veces la
  medicion contradijo al documento: dos, y en ambos casos antes de tocar codigo.

- **v24:** 5 entradas nuevas (68-72). Recuento tematico diferido (`recuento_tematico:
  diferido`, instrumento de cierre v14): la tabla de Clasificacion tematica queda
  intacta (columna 68, entradas 72 tras este cierre) y el reparto se archiva aqui: 68 ->
  automatizacion; 69 -> integracion/repo; 70 -> infraestructura; 71 -> automatizacion;
  72 -> documentacion. Sin categorias nuevas ni reclasificaciones. Sin renumeracion ni
  reescritura de entradas 1-67. **Lectura:** La sesion concentra el peso en
  automatizacion (2 de 5), que pasa a ser la categoria del bot y de sus compuertas, y
  confirma el patron de las ultimas seis sesiones: el trabajo de producto se detuvo y el
  de infraestructura de confianza (guardas, compuertas, arneses) absorbe casi todo. La
  entrada 71 es la primera del proyecto que registra trabajo construido, medido y
  deliberadamente no incorporado.

- **v25:** 1 entrada nueva (73). Recuento tematico diferido (`recuento_tematico: diferido`,
  instrumento de cierre v20): la tabla de Clasificacion tematica queda intacta (columna 68,
  entradas 73 tras este cierre) y el reparto se archiva aqui: 73 -> diagnostico/exploracion.
  Sin categorias nuevas ni reclasificaciones. Sin renumeracion ni reescritura de entradas 1-72.
  **Lectura:** una sola entrada de diagnostico; el trabajo de la sesion fue medir, y
  lo que cambio el repositorio en el periodo ocurrio fuera de sesion (traspaso v25
  §4.4), sin entradas en este backlog.

- **Recuento tematico al dia (sesion 26, P-112):** sin entradas nuevas. La columna N pasa
  de 68 a 73 con el reparto archivado en v24 y v25 (68 y 71 -> automatizacion; 69 ->
  integracion/repo; 70 -> infraestructura; 72 -> documentacion; 73 ->
  diagnostico/exploracion) y con la entrada 12 contada una sola vez (consolidacion/salida
  4 -> 3). El proximo cierre puede ir con `recuento_tematico: vigente`.

- **v26:** 12 entradas nuevas (74-85). Conteos actualizados (infraestructura 11->12,
  extraccion de datos 7->8, consolidacion/salida 3->4, diagnostico/exploracion 18->19,
  documentacion 10->12, decision metodologica 3->4, integracion/repo 8->10,
  automatizacion 7->10); suma de la columna 73->85 y porcentajes recalculados sobre 85
  (recuento programatico en R, instrumento de cierre v20). Sin categorias nuevas ni
  reclasificaciones. Sin renumeracion ni reescritura de entradas 1-73. **Lectura:** el
  peso vuelve al producto y a su publicacion despues de varias sesiones de
  infraestructura. Varios cambios nacen de una instruccion directa del titular sobre el
  dato (historial, PCCH y la revision completa), y la revision fue la que mas defectos
  encontro.

- **v27:** 4 entradas nuevas (86-89). Conteos actualizados (consolidacion/salida 4->5,
  interfaz/dashboard 5->7, automatizacion 10->11); suma de la columna 85->89 y porcentajes
  recalculados sobre 89 (recuento programatico en R, instrumento de cierre v20). Reparto:
  86 -> automatizacion; 87 -> interfaz/dashboard; 88 -> interfaz/dashboard; 89 ->
  consolidacion/salida. Sin categorias nuevas ni reclasificaciones. Sin renumeracion ni
  reescritura de entradas 1-85. **Lectura:** La interfaz vuelve a crecer despues de doce
  sesiones sin entradas propias: el producto avanza porque el refresh y el historial
  quedaron firmes en la sesion anterior. El defecto mas serio del dato (los rechazos) no
  lo encontro ninguna prueba, sino la medicion que hizo falta para disenar la seccion
  nueva.
