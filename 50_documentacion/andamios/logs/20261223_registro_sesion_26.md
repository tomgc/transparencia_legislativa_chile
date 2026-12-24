# Registro de la sesión 26 (en curso): transparencia_legislativa_chile

Abierta el 2026-12-23 sobre el traspaso v25. Lo consume el cierre: la evidencia pasa a la ficha de P-113 y los errores a la sección 15 del traspaso v26.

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

### 1.10 Consultas abiertas

1. Tendencia del Partido Cristiano de Chile (`PCCH`).
2. Años que cubre el portal desde enero (`ANIO_PROCESO`); el primer cron de 2027 es el lunes 4 de enero.
3. P-114: qué hacer con los refs de PR que conservan atribución.
4. Si se pide al Senado acceso automatizado al SIL.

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
