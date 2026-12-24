# Registro de la sesión 26: transparencia_legislativa_chile

Abierta el 2026-12-23 sobre el traspaso v25 y cerrada el 2026-12-24. Es la evidencia que cita el traspaso v26; los errores están también en su sección 15.

Autorización del titular (2026-12-23): ruta de cuatro pasos aprobada, incluido el merge del PR #33 a `main`.

## 1. Evidencia de P-113 (refresh detenido)

Medido el 2026-12-23 en solo lectura.

### 1.1 El workflow está activo y falla por cinco causas distintas

Estado del workflow: `active` (fuente: API de GitHub, `actions/workflows`). La última corrida exitosa es la 23, del 2026-11-09. Las seis siguientes fallaron (fuente: `gh run view <id> --log`, corrido por Claude Code en la estación).

| Corrida | Id | Inicio (UTC) | Paso que falla | Causa literal |
|---|---|---|---|---|
| 24 | 43954124492 | 2026-11-16 20:51 | paso 32 | `155 diputado(s) sin distrito tras el join: 1536, 1634, 1488...`: ese día la API entregó 155 diputados con identificadores de otro espacio |
| 25 | 45280117352 | 2026-11-23 22:29 | paso 32 | `there is no package called 'curl'`: el paso de instalación terminó en verde sin instalar una dependencia |
| 26 | 46541117929 | 2026-11-30 23:57 | paso 32 | `HTTP 503` de la API de la Cámara en los 4 intentos |
| 27 | 47953269564 | 2026-12-08 00:23 | gate | SIL `error_red=739` de 739; `proyectos_con_tramitacion cayo: 464 -> 0` |
| 28 | 49496786841 | 2026-12-15 08:22 | gate | SIL `error_red=748` de 748; `proyectos_con_tramitacion cayo: 464 -> 0` |
| 29 | 50887854970 | 2026-12-21 20:06 | paso 32 | `2 diputado(s) sin distrito tras el join: 1266, 1265` |

Las hipótesis de la apertura se confirmaron en las corridas 26 a 29. En la 25 la hipótesis (la API no respondió) era falsa: el bucle de reintentos de `descargar_xml_camara()` trató un paquete ausente como si fuera una falla de red.

Las causas de las corridas 24 y 26 fueron transitorias. Las de las corridas 27, 28 y 29 siguen vigentes; la de la 25 puede repetirse.

### 1.2 Impedimentos vigentes para la próxima corrida

1. **SIL detrás de un desafío de Cloudflare.** `tramitacion.senado.cl/wspublico/tramitacion.php` devuelve HTTP 403 con `cf-mitigated: challenge` en los boletines 18327, 18594 y 16851 con el mismo User-Agent del paso 37, y también desde una segunda red (fuente: `curl -D`).
2. **Cambio de roster.** La API de la Cámara entrega 157 diputados y el crosswalk cubre 155 (fuente: `curl` y `comm`). Entran 1265 (Ruggero Cozzi, distrito 11) y 1266 (Pia Margarit, distrito 9), con militancia desde el 2026-12-21. Siguen en la lista 1065 (Guillermo Ramírez, distrito 9) y 1075 (Diego Schalper, distrito 11), con 2026-12-17T23:59:59 en `FechaInicio` (el resto trae 2030-03-10, así que ese campo contiene el término).
3. **`.gitignore`.** Las líneas 25 (`20_insumos/*`) y 110 (`40_salidas/`) ignoran los archivos nuevos de las rutas que el bot agrega (fuente: `git check-ignore -v`). Falta además `50_datos_versionados_autorizados.md`, que la POLITICA 3.5 exige para datos versionados.

### 1.3 Hallazgos que cambian la reparación

- **El sitio no usa la tramitación.** `docs/index.html` solo pide `data/indice_diputados.json` y `data/perfiles/<id>.json` (fuente: `grep -n 'fetch('`). El SIL detiene la publicación de todo el portal por un dato que ninguna pantalla muestra.
- **La API de la Cámara trae el distrito.** El nodo `Distrito` viene en 157 de 157 diputados y coincide con el crosswalk en los 155 comunes (fuente: `xmllint` contra el CSV). El encabezado de `32_extraer_diputados.R` afirma que no lo expone.
- **`ANIO_PROCESO` está fijo en 2026.** Votaciones, asistencia y mociones se piden por ese año (fuente: `grep -rn ANIO_PROCESO`). Desde enero el refresh correría sin error y sin incorporar nada de 2027.
- **Partido sin tendencia.** Desde el 2026-09-02, 1054 (Francesca Muñoz) y 1119 (Sara Concha) militan en `PCCH`, Partido Cristiano de Chile, que no está en `MAPA_PARTIDO_TENDENCIA` (fuente: índice del PR #33 y API). La clasificación es del titular.
- **Margen del job.** La corrida 28 usó de 08:23:02 a 08:49:32 con `timeout-minutes: 30` (fuente: API de GitHub, `actions/runs/<id>/jobs`), y el corpus crece hasta fin de año.

### 1.4 Verificación del PR #33 antes del merge

| Comprobación | Resultado | Fuente |
|---|---|---|
| Estado y cabeza | abierto, `74c8ddb8930f6d2d16baba23040f508b5474f553` | API de GitHub, `pulls/33` |
| Identificadores del índice contra el crosswalk | 155 y 155, 0 diferencias (no lo toca la anomalía de la corrida 24) | `comm -3` |
| Copia publicada contra la canónica | 0 diferencias | `diff -rq` |
| JSON inválidos | 0 | `jq empty` |
| Corte declarado | 2026-11-09 en los 673 proyectos | `jq .metadatos.corte` |
| Rutas fuera de datos | solo `10_utils/10_configuracion.R` | `git diff --name-only` |
| Archivos en común con lo que cambió `main` | 0 | `comm -12` |
| Archivos nuevos que ya existan en el disco (A109) | 0 de 426 | `test -e` |

El salto de votaciones posterior a noviembre (112052 a 268602 en la corrida 27) es legítimo: noviembre tiene 721 votaciones y el boletín 18702-05 concentra 603 entre noviembre y diciembre (fuente: `retornarVotacionesXAnno`, 2026).

### 1.5 Auditoría de apertura (POLITICA 5.6), completada

| # | Respuesta | Fuente |
|---|---|---|
| 1 | Sí: crudo en `20_insumos/`, con clave por corte | lectura de `10_utils.R` |
| 2 | No: P-113 | 1.1 |
| 3 | Sí en los pasos 32 a 39 y `10_utils/`: 0 rutas absolutas | `grep -c` |
| 4 | No: P-60, sin marcador de ordenación | `ls` |
| 8 | Sí en el árbol vivo; 1 nombre con espacio en `andamios/`, congelado | `git ls-files` |
| 9 | Guarda idéntica a la plantilla; no se repitió la prueba de verla fallar | `diff -q` |

### 1.6 Pasos 1 y 2 de la ruta: cerrados

PR #33 mergeado (`22084ea`), registro publicado (`9fcb0f6`), PR 23 a 32 cerrados sin merge, 0 PR abiertos (fuente: reporte de Claude Code). Pages sirve el corte 2026-11-09: `generado` 2026-11-09T21:45:57 en el perfil 1009 (fuente: `curl`).

### 1.7 Reparación construida y probada

| Prueba | Resultado |
|---|---|
| Arnés nuevo `50_verificar_refresh_p113.R`, sin red | 38 casos, 0 fallas; contra el código anterior falla y se detiene |
| Arnés del localizador (P-100) | todos los casos dan lo esperado |
| Arnés de la guarda del bot, fases `compuertas`, `criterios` y `p76p77` | mismo resultado antes y después del cambio (las dos últimas ya salían con estado 1 en `main`) |
| Regresión en el corte 2026-11-09, sin red | 830 JSON iguales salvo los campos nuevos y la nota de alcance |
| Pasos del workflow corridos tal cual (inyección del corte, `run_all`, gate y commit) con datos reales al 2026-12-23 | gate OK; 1903 rutas en el commit, 1903 declaradas |
| Semana siguiente simulada: la API ya no lista a los dos que cesaron | sus fichas quedan idénticas; 157 perfiles, 155 en ejercicio; gate OK |
| Gancho `pre-push` del kit sobre una rama nueva | sale en 0 (sin la lista de autorizados, 1752 hallazgos y push rechazado) |
| Sitio con esos datos | 155 escaños, 157 filas, 0 errores de página, sin desborde a 390 px |

La captura del 2026-12-23 se hizo en el entorno de la sesión y no se versiona: el corte fresco lo produce el bot.

### 1.8 Hallazgos de la corrida de prueba

- **Nombres degradados en la fuente.** Al 2026-12-23 la API entrega 153 de 157 nombres en mayúsculas, con segundos nombres y sin parte de las tildes; el 2026-11-09 eran 0 de 155. Sin tratarlo, el corte fresco habría publicado así el índice completo. El paso 32 conserva el nombre que la misma fuente daba antes a ese identificador.
- **Inasistencia ajena.** La fuente publica «no asiste» en la sesión del 2026-12-15 (id 4865) para 1265 y 1266, que asumieron el 2026-12-21. Se corrige midiendo la asistencia sobre la ventana de ejercicio.
- **Etiqueta falsa en producción.** El sitio muestra «Independiente» como tendencia de 1054 y 1119, que militan en el Partido Cristiano de Chile: `docs/index.html` llama así a toda tendencia nula. Está publicado desde el merge del PR #33. El parche lo cambia a «Sin clasificar».
- **Bajas de una moción.** El gate no puede exigir que ninguna persona baje: entre 2026-08-31 y 2026-09-14, y entre 2026-11-09 y 2026-12-23, una persona tuvo una moción menos por cambio de la fuente.
- **Tramitación sin captura.** Con el SIL bloqueado, 125 de los 788 boletines del corte 2026-12-23 quedan sin trámites; los otros 663 heredan los del 2026-11-09.

### 1.9 Decisiones del titular en la sesión (2026-12-23)

1. Ruta de cuatro pasos aprobada, incluido el merge del PR #33.
2. D65, opción A: quienes entraron y salieron del cargo aparecen con su fecha.
3. D66: «tiene que haber un historial de quienes se fueron, no se deben perder esos datos».
4. Avance autónomo, con las dudas reunidas en una sola consulta.
5. No se escribe al Senado: «no voy a escribir correos a nadie. descarta eso» (2026-12-24).
6. `PCCH` se clasifica como «derecha» (D68, 2026-12-24).
7. P-114: se acepta el residuo de atribución en los refs de PR (D69, 2026-12-24).
8. Cobertura anual autorizada e instalada (D67, 2026-12-24).
9. Cierre de la sesión con el protocolo de proyecto, incluida la corrección del invariante 6 de `CLAUDE.md` (2026-12-24).

### 1.10 Consultas abiertas

Ninguna. Las cuatro de la consulta única quedaron resueltas en 1.9 (puntos 5 a 8).

### 1.11 Instalación y corte fresco (2026-12-24)

| Hecho | Fuente |
|---|---|
| Reparación en `main` por el PR #34 (`679d92a`) | `git log` en la estación |
| La corrida 51485616845 terminó en verde, en unos 23 minutos, y abrió el PR #35 desde `refresh/2026-12-24` (`6eda3fc`) | reporte de Claude Code |
| PR #35 mergeado (`b808260`); Pages sirve el corte 2026-12-24 con las 2 fichas de quienes cesaron | `git ls-remote` y `curl` |
| Gate: perfiles 155 a 157, votaciones 159172 a 287977, mociones 3284 a 3982, tramitación 663 a 663 (heredada del 2026-11-09) | mensaje del commit del bot |
| Índice: 157 personas, 155 en ejercicio, 0 faltan, 0 en mayúsculas, 0 sin distrito, 0 nombres distintos de los publicados | recuento en R sobre `o/main` y la rama |
| Única ruta fuera de datos: `10_utils/10_configuracion.R`; 0 archivos borrados; 0 de `territorio/` | `git diff --name-only` |
| Un cambio de partido: Bernardo Salinas pasa de IND a PC, desde el 2026-11-16 | militancias de la captura del 2026-12-24 |

**P-113 cerrado:** `CORTE_FECHA` de `main` y el corte que sirve Pages son el más reciente, y la causa de la detención está en 1.1.

Los dos avisos del commit de datos, revisados:

- **Tramitación sin actualizar.** El SIL sigue tras el desafío de Cloudflare (HTTP 403, `cf-mitigated: challenge`, medido el 2026-12-24 con `curl`). La captura del corte trae 663 boletines heredados del 2026-11-09 y 125 en `error_red`. La API de la Cámara no publica la tramitación, así que no hay fuente de reemplazo ahí. Ninguna pantalla del sitio la muestra. Cada corrida vuelve a intentarlo y la retoma sola si el bloqueo se levanta.
- **Una moción menos en el perfil 1184.** Es de la fuente: Roberto Celedón figuraba entre los 8 autores del boletín 18326-18 en la captura del 2026-11-09 y no figura entre los 7 de la del 2026-12-24 (comparación en R de las dos capturas).

### 1.12 P-115, cambio de año (instalado)

Instalado por el PR #36 (`10783c0`), con el job `arneses` en verde (fuente: reporte de Claude Code). El árbol de `main` es idéntico al probado en la sesión (fuente: `git rev-parse` del árbol en los dos lados). Falta verlo en una corrida real: la próxima es la del lunes 28 de diciembre.

`ANIO_PROCESO` estaba escrito a mano. D67 lo deriva de `CORTE_FECHA` y acumula los años desde 2026.

| Prueba | Resultado |
|---|---|
| Arnés de P-113, ahora con los casos de cambio de año, sin red | 47 casos, 0 fallas, también sobre un clon fresco y sobre el corte del 2026-12-24 |
| Arnés del localizador (P-100) | todos los casos dan lo esperado |
| Arnés de la guarda del bot, tres fases | mismo resultado antes y después |
| Regresión en los cortes 2026-11-09 y 2026-12-24 | 830 y 947 JSON iguales salvo `anios`, la nota de alcance, el texto del universo y la hora de generación |
| Pipeline completo en los cortes simulados 2027-02-01 y 2027-03-08 | conserva los 287977 votos de 2026, suma los simulados de 2027 y no vuelve a pedir 2026 |

En el mismo cambio van: `verificacion.yml`, que corre los dos arneses en cada PR de código (P-110); la frase falsa de `CLAUDE.md` sobre los normativos (parte de P-111); y el tamaño de letra de cuatro encabezados de la tabla, que salían más grandes que el resto (defecto previo de `docs/index.html`).

### 1.13 Partido sin clasificar: por qué no se vio antes

El paso 32 ya advertía «Partidos sin tendencia mapeada», pero solo en el registro de la corrida. `PCCH` estuvo sin clasificar desde el 2026-09-02 sin que nadie lo notara. El gate lo escribe ahora en el cuerpo del PR semanal, sin detener la publicación.

D68 y D69 están en `main` por el PR #37 (`291072b`), con el job `arneses` en verde (fuente: reporte de Claude Code); el árbol es idéntico al probado en la sesión.

### 1.14 Deuda documental (P-60, P-103, P-106, P-111, P-112)

| Pendiente | Resultado | Evidencia |
|---|---|---|
| P-60, ordenación | El censo pasa de 2548 desvíos (958 estructurales) a 0. Los 958 eran un solo hecho: `docs/`, que GitHub Pages exige. Un archivo renombrado, 7 excepciones con motivo | `95_censar_estructura.R` del kit, antes y después |
| P-60, versionado | De 13 `regla_contradictoria` y 1 `revisar` a 0. Salen del bloque local del `.gitignore` seis reglas heredadas que ya no calzaban con nada o eran redundantes. En la estación aparecieron además 89 archivos ignorados en `20_insumos/exploracion/` (error 6): 23 scripts pasan a `andamios/exploracion/` y 66 páginas descargadas quedan como excepción | `95_inventariar_versionado.R`; `[I10] PASA` |
| P-111, gobernanza citada | `CLAUDE.md` describe el régimen vigente (PR #36). El `README` citaba un script que ya no está en `30_procesamiento/` y decía que el portal no estaba incluido: reescrito. La documentación técnica describía el pipeline de julio: reescrita contra el código | lectura de los tres y `file.exists()` |
| P-112, recuento temático | La columna N suma 73, igual que el detalle. La unidad de más venía de v03: la entrada 12 estaba contada en dos categorías | recuento en R |
| P-106, trámite con año imposible | Cumplido desde antes: el paso 37 lo descarta y el JSON del boletín 18232-25 lo cuenta | `metadatos.tramites_descartados_por_corte` = 1, único caso |
| P-103, SETTINGS contra el instrumento de cierre | Comparados el esquema de SETTINGS §2.1 (versión 57) y la matriz de F0 del instrumento (versión 20): mismos 12 campos y 4 bloques. Una divergencia: SETTINGS admite `diferido` solo si la tabla declara una población **menor** que el archivo, y el instrumento, con cualquier diferencia. Aquí deja de importar porque la tabla cuadra. Le toca al kit | lectura de los dos |

**Vía usada.** SETTINGS §4.7.3 pide un encargo previo para ordenar. Se instala como mensaje porque hay un solo archivo versionado que mover; el titular lo autoriza al enviarlo. Los 23 scripts no estaban en git.

**Invariante 6 de `CLAUDE.md`.** Decía «sin `.gitignore` blindado de datos», y desde la plantilla común de la cartera el `.gitignore` sí ignora los datos y reabre los publicables. El titular autorizó corregirlo en el cierre (1.9, punto 9).

### 1.15 Revisión completa de la sesión (2026-12-24, pedida por el titular)

**Lo que se confirmó, con código que no comparte funciones con el pipeline:**

| Comprobación | Resultado |
|---|---|
| Votos y proyectos por persona contra la captura cruda | 157 de 157 iguales; 0 votos duplicados |
| Tasa de presencia recalculada sobre la ventana de cada persona | 157 de 157 iguales |
| Personas que votaron o asistieron desde el 2026-03-11 y no están en el portal | 0 |
| Muestra contra la API en vivo | 1860 votos de 12 votaciones: 0 distintos. 777 registros de 5 sesiones: solo difieren los dos «no asiste» que D65 corrige |
| Integrantes, partido y distrito contra la API en vivo | 157 de 157 iguales |
| Índice y página servidos por Pages contra `main` | idénticos |
| Las 157 fichas abiertas en un navegador | 0 errores |

Las comprobaciones contra la captura y contra la API quedan versionadas en `50_documentacion/andamios/50_auditar_corte_publicado.R` (la segunda, con `--red`). Corrido el 2026-12-24 sobre `b442723`: sin diferencias; con seis alteraciones deliberadas de lo publicado, las seis se detectan.

**Lo que se corrigió** (cada caso falla con el código anterior y pasa con el nuevo):

| Defecto | Consecuencia posible | Corrección |
|---|---|---|
| El control de conteos no miraba la asistencia, y para las votaciones comparaba sumas | Una respuesta incompleta de la API habría borrado sesiones del portal con el control en verde | D70: ninguna sesión, votación ni cese declarado desaparece |
| El reintento del miércoles buscaba ramas de los últimos 6 días | La corrida manual del 24 habría tapado una falla del lunes 28 | Se busca desde el lunes |
| Una lista vacía con HTTP 200 se guardaba como captura y detenía el paso con un error sin explicación. La API la entregó de verdad el 2026-12-24 a las 12:00 UTC, en las mociones de 2026 | Una segunda corrida del mismo día habría reutilizado la captura vacía | `exigir_lista()`: se detiene antes de guardar y dice por qué |
| El tope de 10 personas desconocidas se medía contra un insumo de julio de 2026 | Con 11 reemplazos acumulados en el periodo, el refresh se habría detenido sin motivo | Se compara también con la captura anterior |
| Si el SIL respondía que no conoce los boletines, no se heredaba | Habría detenido la publicación completa | Se hereda igual |
| La ficha de quien cesó decía que la tabla y el porcentaje cuentan las mismas sesiones | Texto falso en 1065 y 1075 (127 y 109) | El texto dice los dos números y por qué difieren |

**Disponibilidad de la API.** El 2026-12-24 respondió 404 en todos los servicios a las 13:00 y 13:02 UTC, desde dos redes, y con normalidad a las 13:22.

**Prueba del código nuevo contra la fuente real.** El pipeline completo corrió en el entorno de la sesión, sin capturas del corte, entre las 13:28 y las 13:48 UTC del 2026-12-24: `run_all` en 0, control de conteos en OK y 947 JSON iguales a los publicados, salvo los campos de D67, la tendencia de las dos personas de D68 y la hora de generación. El SIL siguió en 403 (788 de 788) y se heredaron 663 boletines. Las capturas de esa corrida no se versionan.

### 1.16 El registro de pasos, sin análisis de sintaxis (P-107, P-108 y P-109, D71)

Los tres pendientes eran defectos de `localizar_switch()`: formas de escribir el `switch` que no veía (P-107), una que confundía (P-108) y una comprobación que no hacía nada (P-109). La función existía solo para saber qué pasos declaran captura. **D71:** la declaración pasa a ser una lista con nombre, `CAPTURAS_POR_PASO`, y se lee con `names()`. `localizar_switch()` y `argumento_vacio()` se eliminan, y con ellas los tres pendientes.

| Comprobación | Resultado |
|---|---|
| Rutas de captura con el código anterior y con el nuevo: pasos 32 a 37, 13 cortes versionados y 4 futuros (2027 y 2028) | 109 consultas, idénticas |
| Arnés nuevo, `50_verificar_registro_pasos.R` | 21 casos, 0 fallas; rompiendo a propósito la guarda o la declaración de 11 formas, las 11 se detectan |
| Arnés de P-113 | 60 casos, 0 fallas |
| Pipeline completo sin red con las capturas del 2026-12-24 | `run_all()` en 0, 947 JSON iguales a los publicados salvo los campos ya previstos en D67 y D68 y la fecha de generación |

El arnés anterior (`50_verificar_localizador_p100.R`) probaba el recorrido eliminado y pasa a `_archivo/20261224/`. Lo que cubría sobre la guarda (paso faltante, sobrante e intermedio huérfano) está en el nuevo. El traspaso v24 pedía panel para tocar el localizador; como el cambio lo elimina, lo que se comprobó fue la equivalencia de rutas y que el arnés falle cuando debe.

**Aviso de acumulación.** El traspaso v25 (§11.2) dejó escrito que ningún mecanismo avisaba cuando los PR del refresh se acumulaban sin mergear. Ahora el título del PR nuevo dice cuántos hay y el cuerpo los nombra. Probado con respuestas simuladas de `gh`; la primera vez que actúe en GitHub será con un refresh anterior abierto.

Instalado por el PR #39 (`b442723`); el PR #38 (`2f4f352`) instaló la ordenación y las correcciones de 1.15. En los dos, el árbol de `main` es idéntico al ensayado, y la página y el índice que sirve Pages son iguales a los de `main` (fuente: `git rev-parse` y `md5sum`, 2026-12-24 15:45 UTC).

## 2. Errores del asistente

**Error 1**

| Campo | Contenido |
|---|---|
| `momento` | Primera lectura del repositorio en la apertura, antes de leer el traspaso |
| `disparador` | asistente lo señaló espontáneamente |
| `que_paso` | Corrió `git status`, `git log` y `git branch` sobre la carpeta montada sin `GIT_OPTIONAL_LOCKS=0` |
| `regla_violada` | traspaso v25, sección 12: la sesión lee con `GIT_OPTIONAL_LOCKS=0` (A118) |
| `causa_raiz` | Midió el estado del repositorio en el mismo comando con que ubicó el traspaso, antes de leer sus restricciones |
| `salvaguarda_presente` | traspaso v25 |
| `patron` | PAT-03, carpeta montada sin `unlink` |
| `gatillo_observable` | `comando-entorno`: comando git sobre una carpeta montada sin la variable declarada |
| `intentos_previos` | 0 |
| `costo` | ninguno: 0 archivos `.lock` en `.git` (fuente: `find .git -name '*.lock'`) |

**Error 2**

| Campo | Contenido |
|---|---|
| `momento` | Evaluación de los registros, consulta a la API de la Cámara |
| `disparador` | asistente lo señaló espontáneamente, al leer `git status --porcelain` |
| `que_paso` | Dos `curl -o` con nombre relativo escribieron `p.xml` y `v27.xml` en la raíz del repositorio |
| `regla_violada` | SETTINGS §1.2.6, «Ningún comando asume el entorno» |
| `causa_raiz` | El comando empezaba con `cd` al repositorio para un `grep` y las descargas heredaron ese directorio |
| `salvaguarda_presente` | SETTINGS |
| `patron` | PAT-03, directorio de trabajo heredado |
| `gatillo_observable` | `comando-entorno`: `-o` con ruta relativa después de un `cd` al repositorio |
| `intentos_previos` | 0 |
| `costo` | 2 archivos sin seguimiento, que retira Claude Code en el mensaje del merge |

**Error 3**

| Campo | Contenido |
|---|---|
| `momento` | Acuse de recibo, auditoría 5.6 |
| `disparador` | asistente lo señaló espontáneamente |
| `que_paso` | Entregó el acuse con las preguntas 1, 3 y 8 sin medir |
| `regla_violada` | POLITICA 5.6: no es legítimo saltarse la pregunta |
| `causa_raiz` | Priorizó la medición de P-113 y declaró el hueco en vez de cerrarlo |
| `salvaguarda_presente` | POLITICA, SETTINGS |
| `patron` | PAT-09, auditoría recortada por costo |
| `gatillo_observable` | `costo-sobre-regla`: el acuse dice «no los medí completos» |
| `intentos_previos` | 0 |
| `costo` | ninguno: completada en 1.5 |

**Error 4**

| Campo | Contenido |
|---|---|
| `momento` | Prueba de P-115 con las capturas del 2026-12-23 en el árbol, ya mergeado el PR #34 |
| `disparador` | asistente lo señaló espontáneamente |
| `que_paso` | Entregó `50_verificar_refresh_p113.R` tomando como base «la última captura»: pasa con el corte 2026-11-09 y falla con el corte fresco, que trae a los dos reemplazos |
| `regla_violada` | POLITICA, reproducibilidad: el mismo programa sobre el mismo código da el mismo resultado |
| `causa_raiz` | Probó el arnés solo con las capturas que había en el repositorio, sin agregar las que el propio cambio iba a producir horas después |
| `salvaguarda_presente` | ninguna: el arnés no corría en CI (P-110) |
| `patron` | PAT-03, dependencia implícita del estado del árbol |
| `gatillo_observable` | `comando-entorno`: un arnés elige su insumo con `max()` o `sort()` sobre archivos que crecen |
| `intentos_previos` | 0 |
| `costo` | arnés roto en `main` desde el merge del PR #35 hasta instalar P-115; sin efecto en el refresh, que no lo usa |

**Error 5**

| Campo | Contenido |
|---|---|
| `momento` | Consulta única de dudas (2026-12-24) |
| `disparador` | usuario lo corrigió |
| `que_paso` | Redactó una carta al Senado y le asignó al titular la tarea de enviarla, antes de que él decidiera si quería escribir |
| `regla_violada` | Preferencia del titular: no entregar piezas sin uso o destino claro |
| `causa_raiz` | Trató una recomendación propia como si ya estuviera aprobada |
| `salvaguarda_presente` | preferencias del titular |
| `patron` | PAT-05, entrega adelantada a una decisión abierta |
| `gatillo_observable` | `entrega-sin-destino-o-nombre`: la pieza responde a una pregunta que va en el mismo mensaje |
| `intentos_previos` | 0 |
| `costo` | una pieza descartada |

**Error 6**

| Campo | Contenido |
|---|---|
| `momento` | Paso 5 de la instalación de P-60 (2026-12-24) |
| `disparador` | asistente lo señaló espontáneamente (Claude Code se detuvo: el inventario dio 89 desvíos y el mensaje esperaba 0) |
| `que_paso` | Midió el inventario de versionado en un clon, donde no existen los archivos ignorados, y puso ese resultado como lo esperado en la estación |
| `regla_violada` | SETTINGS §1.2.6, «Ningún comando asume el entorno» |
| `causa_raiz` | El inventario mide justamente lo que un clon no trae |
| `salvaguarda_presente` | el mensaje mandaba detenerse si un paso no daba lo esperado, y funcionó |
| `patron` | PAT-03, medición en un entorno distinto del que se describe |
| `gatillo_observable` | `comando-entorno`: una herramienta que lee ignorados o sin seguimiento corre sobre un clon |
| `intentos_previos` | 0 |
| `costo` | una ida y vuelta con el titular |

**Error 7**

| Campo | Contenido |
|---|---|
| `momento` | Cierre de P-113 y P-115 |
| `disparador` | usuario lo señaló sin nombrarlo error: «revisa todo lo trabajado en la sesion» |
| `que_paso` | Dio las dos por terminadas con seis defectos sin ver (tabla de 1.15) |
| `regla_violada` | POLITICA 5.6: auditar antes de declarar cerrado |
| `causa_raiz` | Probó que el código hacía lo previsto y no buscó qué podía salir mal fuera de eso |
| `salvaguarda_presente` | arneses, que solo cubren los casos que alguien imaginó |
| `patron` | PAT-09, auditoría recortada |
| `gatillo_observable` | `costo-sobre-regla`: el cierre se apoya en «N casos, 0 fallas» sin una lectura adversarial |
| `intentos_previos` | 0 |
| `costo` | ninguno en lo publicado: ningún defecto llegó a actuar, salvo el texto de dos fichas |

**Error 8**

| Campo | Contenido |
|---|---|
| `momento` | Registro de los errores 4 a 7 |
| `disparador` | asistente lo señaló espontáneamente, al preparar el cierre |
| `que_paso` | Escribió `patron`, `gatillo_observable` y `disparador` con etiquetas propias, fuera del catálogo y del vocabulario controlado |
| `regla_violada` | SETTINGS §2.2.15, campos `patron`, `gatillo_observable` y `disparador` |
| `causa_raiz` | Tomó los primeros registros como modelo de memoria, sin releer la definición de los campos |
| `salvaguarda_presente` | SETTINGS |
| `patron` | PAT-07, vocabulario controlado leído en la apertura y no aplicado al registrar |
| `gatillo_observable` | `restriccion-no-propagada`: una fila cuyo patrón no empieza por una etiqueta del catálogo |
| `intentos_previos` | 0 |
| `costo` | 4 tablas corregidas en el cierre |

**Error 9**

| Campo | Contenido |
|---|---|
| `momento` | Preparación del cierre, repetición del arnés de P-113 sobre un clon nuevo |
| `disparador` | asistente lo señaló espontáneamente |
| `que_paso` | Corrió el arnés sin una locale UTF-8 en el entorno; se detuvo, y con `LC_ALL=C.UTF-8` dio lo esperado |
| `regla_violada` | POLITICA §5.2bis (invariante de locale) y SETTINGS §1.2.6, «Ningún comando asume el entorno» |
| `causa_raiz` | La variable se declaraba comando por comando y ese comando no la llevaba |
| `salvaguarda_presente` | POLITICA, SETTINGS y la guarda de arranque |
| `patron` | PAT-03, locale del proceso |
| `gatillo_observable` | `comando-entorno`: `Rscript` sin `LC_ALL` en una consola sin locale |
| `intentos_previos` | 0 |
| `costo` | una repetición de la prueba |
