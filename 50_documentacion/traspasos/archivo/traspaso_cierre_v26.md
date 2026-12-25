# Traspaso de cierre v26: transparencia_legislativa_chile

## 1. Identificación

- **Proyecto:** `transparencia_legislativa_chile` (portal de transparencia legislativa del Congreso de Chile, serverless, GitHub Pages).
- **Versión:** v26. **Fecha de cierre:** 2026-12-24. **Sesión:** 26 (abierta el 2026-12-23 sobre el traspaso v25).
- **Foco:** P-113, el refresh detenido desde el 2026-11-09. Reparado, publicado con el corte 2026-12-24 y, con el tiempo restante, cerrada la deuda documental y de derivación que venía de v24.
- **Entorno:** sesión de chat (Opus 5.6) con la carpeta del repositorio y la del kit conectadas en solo lectura desde la máquina con macOS; Claude Code en esa máquina (con `claude-opus-5-6` indicado en cada mensaje) ejecutó las instalaciones, siempre con autorizaciones en lista cerrada. Cada parche se ensayó completo en el entorno de la sesión antes de entregarse.
- **Normativos usados:** POLITICA `> **Versión 6.9 — vigente.** Documento maestro único de arquitectura y` y SETTINGS `> **Versión 57.** Emitida con el protocolo de encargos v1.18 por el encargo`, idénticos en el kit y en `50_documentacion/activa/` (fuente: `md5sum`, 2026-12-24). Instrumento de cierre: `cierre_sesion_autonomo_cc_v20.md`.
- **Archivos principales modificados:** `refresh-semanal.yml`, `verificacion.yml` (nuevo), `10_utils/10_utils.R`, `10_configuracion.R`, `10_diff_conteos.R`, los pasos 32, 33, 34, 35, 37 y 39, `docs/index.html`, `CLAUDE.md`, `README.md`, `documentacion_tecnica_v1.md`. `main` previo al commit de cierre: `b442723`.

## 2. Resumen ejecutivo

La sesión se propuso diagnosticar por qué el portal seguía en el corte 2026-08-20 y publicar uno fresco. El workflow estaba activo y había fallado seis veces seguidas por cinco causas distintas: identificadores ajenos en la API, un paquete de R que no se instaló, un HTTP 503, el sistema de tramitación del Senado (SIL) detrás de un desafío de Cloudflare y dos diputados nuevos que el insumo territorial no conocía. La reparación cambió el criterio: el refresh se detiene por el dato, no por la fuente, y nada de lo ya publicado desaparece. El titular pidió conservar el historial de quienes dejan el cargo, y el portal ahora muestra a los dos que cesaron en diciembre con su fecha. El corte 2026-12-24 está en `main` y en Pages. Después se resolvió el cambio de año (el año de las consultas estaba escrito a mano), se ordenó el repositorio, se puso al día la documentación y se eliminó el análisis de sintaxis que sostenía el registro de pasos. Una revisión completa, pedida por el titular, encontró seis defectos en lo que ya se daba por terminado, y se corrigieron. Falta una sola comprobación: ver el código nuevo en una corrida programada, que será la del lunes 28 de diciembre. Siguen abiertos el barrido de dato personal (P-105) y la entidad temática (P-94), cada uno con sesión propia.

## 3. Estado al cierre

**Qué funciona.**

| Componente | Última evidencia |
|---|---|
| Portal publicado | Pages sirve el corte 2026-12-24; página e índice idénticos a los de `main` (fuente: `md5sum` sobre `curl` y `git show`, 2026-12-24 15:45 UTC) |
| Datos del corte | votos, mociones y tasa de presencia de las 157 fichas iguales a la captura cruda; muestra en vivo de votos, asistencia e integrantes sin diferencias (fuente: `50_auditar_corte_publicado.R --red`, 2026-12-24) |
| Pipeline con el código vigente | `run_all()` en 0 y 947 JSON iguales a los publicados salvo los campos previstos (fuente: registro de la sesión, 1.15 y 1.16) |
| Refresh por el workflow | corrida manual 51485616845 en verde, unos 23 minutos, con el código del PR #34 (fuente: registro, 1.11) |
| Arneses en cada PR de código | `verificacion.yml`, en verde en los PR #36 a #39; `50_verificar_refresh_p113.R` con 60 casos y `50_verificar_registro_pasos.R` con 21, 0 fallas (fuente: corridos el 2026-12-24 sobre `b442723`) |
| Estructura y versionado | censo e inventario del kit con 0 desvíos; I8 e I10 en PASA (fuente: `95_censar_estructura.R` y `95_verificar_cierre.R`, 2026-12-24) |

**Qué no funciona.**

| Síntoma observable | Dónde |
|---|---|
| La tramitación no se actualiza desde el 2026-11-09: el SIL responde HTTP 403 con `cf-mitigated: challenge`. Se heredan 663 boletines y 125 quedan sin trámites | paso 37; ninguna pantalla del portal muestra ese dato (registro, 1.11) |
| Nada revisa el contenido de las capturas crudas en busca de dato personal | P-105, §11 |

**Sin comprobar todavía.** El refresh con el código de los PR #36 a #39 no ha corrido todavía en GitHub Actions. La primera vez será la corrida programada del lunes 2026-12-28.

**Delta respecto a v25.** P-113, P-114, P-115 (nuevo), P-60, P-103, P-106, P-107, P-108, P-109, P-110, P-111 y P-112 quedan cerrados. El corte publicado pasa de 2026-08-20 a 2026-12-24.

## 4. Registro detallado de cambios

La evidencia completa de cada bloque está en `50_documentacion/andamios/logs/20261223_registro_sesion_26.md` (citado aquí como «registro»).

**4.1 Diagnóstico y reparación del refresh (P-113, PR #33, #34 y #35).**
*Archivos:* `refresh-semanal.yml`, `10_utils.R`, `10_diff_conteos.R`, pasos 32, 33, 37 y 39, `.gitignore`, `50_datos_versionados_autorizados.md`. *Categoría:* automatizacion.
*Qué se hizo:* PR #33 mergeado (corte 2026-11-09) y los PR 23 a 32 cerrados sin merge. La tramitación se hereda si el SIL no responde (D63); la API completa el distrito que el insumo no cubre (D64); el workflow comprueba los paquetes antes de correr y tiene un segundo intento los miércoles; el `.gitignore` reabre los datos que el bot versiona.
*Por qué:* cada causa era un hecho de la fuente que detenía la publicación completa.
*Cómo se verificó:* arnés nuevo, regresión sin red sobre el corte 2026-11-09, pasos del workflow corridos tal cual y corrida real que produjo el PR #35 (registro, 1.7 y 1.11).
*Dependencias afectadas:* el gate compara contra lo publicado, así que cambiar un campo del JSON exige mirar `10_diff_conteos.R`.

**4.2 Historial de quienes entran y salen (D65 y D66, PR #34).**
*Archivos:* pasos 32, 33 y 39, `docs/index.html`. *Categoría:* consolidacion/salida.
*Qué se hizo:* quien deja el cargo conserva su ficha con `cesa_el`; quien asume lleva `asume_el`; la asistencia se mide sobre el tiempo de ejercicio; los escaños cuentan solo a quienes ejercen.
*Por qué:* instrucción del titular: no perder los datos de quienes se fueron.
*Cómo se verificó:* semanas simuladas en las que la fuente retira a las personas; sus fichas quedan idénticas (registro, 1.7).
*Línea clave:* las capturas `20_insumos/camara/*_diputados.rds` son ese historial. Borrar una puede borrar a una persona del portal.

**4.3 Cambio de año (P-115, D67, PR #36).**
*Archivos:* `10_configuracion.R`, `10_utils.R` (`ruta_cache_anual()`), pasos 33 a 37 y 39. *Categoría:* extraccion de datos.
*Qué se hizo:* el año sale de `CORTE_FECHA` y el portal acumula desde 2026. La primera captura de un año cerrado hecha desde el 30 de enero es definitiva.
*Por qué:* `ANIO_PROCESO` estaba escrito a mano; desde enero el refresh habría corrido en verde sin datos nuevos.
*Cómo se verificó:* pipeline completo en cortes simulados de 2027 y nueve casos del arnés, incluido el año nuevo con listas todavía vacías (registro, 1.12).

**4.4 Arneses en CI (P-110, PR #36).**
*Archivos:* `.github/workflows/verificacion.yml`. *Categoría:* automatizacion.
*Qué se hizo:* los dos arneses sin red corren en cada PR que toca código. *Por qué:* existían y nadie los corría. *Cómo se verificó:* en verde en los PR #36 a #39.

**4.5 Clasificación de PCCH y aviso de partidos nuevos (D68, PR #37).**
*Archivos:* `10_configuracion.R`, `10_diff_conteos.R`, `docs/index.html`. *Categoría:* decision metodologica.
*Qué se hizo:* el Partido Cristiano de Chile se clasifica como derecha, por decisión del titular. Un partido sin clasificar se muestra como «Sin clasificar» y el PR del refresh lo avisa. *Por qué:* el sitio llamaba «Independiente» a toda tendencia nula. *Cómo se verificó:* regresión sobre el corte vigente. Se verá publicado con el refresh del lunes 28.

**4.6 Residuo de atribución en los refs de PR (P-114, D69, PR #37).**
*Archivos:* `decisiones/20261224_decision_refs_pr_con_atribucion.md`. *Categoría:* integracion/repo.
*Qué se hizo:* el titular acepta el residuo; no se pide purga ni se recrea el repositorio.

**4.7 Ordenación y versionado (P-60, PR #38).**
*Archivos:* `50_excepciones_estructura.md`, `50_excepciones_versionado.md`, `50_ordenacion_repositorio.md`, `.gitignore`, `50_procedimiento_actualizacion.md` (renombrado), 23 scripts a `50_documentacion/andamios/exploracion/`. *Categoría:* integracion/repo.
*Qué se hizo:* censo de 2548 desvíos a 0 y bloque 6 registrado, con lo que I10 queda exigible. *Cómo se verificó:* censo e inventario del kit, en la estación (registro, 1.14).

**4.8 Documentación al día (P-103, P-106, P-111 y P-112, PR #36 y #38).**
*Archivos:* `CLAUDE.md`, `README.md`, `documentacion_tecnica_v1.md`, `backlog_acumulativo.md`. *Categoría:* documentacion.
*Qué se hizo:* README y documentación técnica reescritos contra el código; la columna N del backlog cuadra con el detalle; P-106 ya estaba resuelto en el paso 37; P-103 comparado, con una divergencia que le toca al kit (registro, 1.14).

**4.9 Revisión completa de la sesión (D70, PR #38).**
*Archivos:* `refresh-semanal.yml`, `10_diff_conteos.R`, `10_utils.R` (`exigir_lista()`), pasos 32, 33, 34, 35 y 37, `docs/index.html`, `50_verificar_refresh_p113.R`. *Categoría:* diagnostico/exploracion.
*Qué se hizo:* auditoría con código que no usa funciones del pipeline, lectura adversarial de cada cambio y seis correcciones. La principal: ninguna sesión, votación ni cese declarado ya publicado desaparece (D70). *Cómo se verificó:* cada caso falla con el código anterior y pasa con el nuevo (registro, 1.15). La auditoría queda versionada en `50_documentacion/andamios/50_auditar_corte_publicado.R`.

**4.10 Registro de pasos sin análisis de sintaxis (P-107, P-108 y P-109, D71, PR #39).**
*Archivos:* `10_utils.R` (`CAPTURAS_POR_PASO`), `00_run_all.R`, `50_verificar_registro_pasos.R` (nuevo), arnés anterior a `_archivo/20261224/`. *Categoría:* infraestructura.
*Qué se hizo:* la declaración de capturas pasa de un `switch` a una lista con nombre; desaparecen `localizar_switch()` y `argumento_vacio()`, y con ellas los tres pendientes. *Cómo se verificó:* 109 consultas de rutas idénticas antes y después, y once roturas deliberadas que el arnés detecta (registro, 1.16).
*Tensión:* v24 pedía panel para tocar el localizador. Se eliminó en vez de corregirse, y se verificó por equivalencia.

**4.11 Aviso de refresh acumulados (PR #39).**
*Archivos:* `refresh-semanal.yml`. *Categoría:* automatizacion.
*Qué se hizo:* el título del PR semanal dice cuántos refresh anteriores siguen sin mergear y el cuerpo los nombra. *Por qué:* entre agosto y noviembre se juntaron once sin que nada lo dijera. *Cómo se verificó:* con respuestas simuladas de `gh`; falta verlo en GitHub (§11.4).

**4.12 Invariante 6 de `CLAUDE.md` (en este cierre).**
*Archivos:* `CLAUDE.md`. *Categoría:* documentacion.
*Qué se hizo:* el texto decía «sin `.gitignore` blindado de datos», falso desde la plantilla común de la cartera. Ahora describe el régimen vigente. Lo autorizó el titular el 2026-12-24.

## 5. Backlog acumulativo

Entradas nuevas con numeración provisional desde 74 (el ejecutor renumera desde disco). Ver `50_documentacion/activa/backlog_acumulativo.md`. `recuento_tematico: vigente`: P-112 dejó la tabla cuadrada con el detalle.

## 6. Bugs de la sesión

| # | Síntoma | Causa raíz | Solución | Patrón general | Estado |
|---|---|---|---|---|---|
| 1 | Seis corridas del refresh en rojo desde el 2026-11-16 | Cinco hechos de la fuente tratados como error del dato (registro, 1.1) | 4.1 | Distinguir qué falla: si es la fuente, conservar lo último válido y decirlo; si es el dato, detenerse | Resuelto |
| 2 | Desde enero el refresh correría en verde sin datos nuevos | `ANIO_PROCESO` escrito a mano | 4.3 | Todo valor que depende del corte se deriva del corte | Resuelto |
| 3 | El sitio mostraba «Independiente» a quien milita en un partido sin clasificar | `docs/index.html` daba ese texto a toda tendencia nula | 4.5 | Un nulo con más de una causa no se rotula con una sola | Resuelto |
| 4 | Una respuesta incompleta de la API habría borrado sesiones con el gate en verde | El gate no miraba la asistencia y comparaba sumas de votaciones | 4.9, D70 | Una suma que sube puede esconder una pérdida: se comparan conjuntos, no totales | Resuelto |
| 5 | Una lista vacía con HTTP 200 se guardaba como captura | El código 200 se tomaba como prueba de contenido | 4.9, `exigir_lista()` | Una captura se valida antes de escribirla, porque después se reutiliza | Resuelto |
| 6 | El reintento del miércoles se habría omitido por una corrida manual de la semana anterior | Ventana de seis días fijos en vez de «desde el lunes» | 4.9 | Una ventana se define por el evento que mide, no por un número de días | Resuelto |
| 7 | El tope de diez personas desconocidas se habría alcanzado con reemplazos legítimos | Se medía contra un insumo de julio de 2026 | 4.9 | Un tope de novedad se mide contra lo último visto | Resuelto |
| 8 | La ficha de quien cesó decía que la tabla y el porcentaje cuentan las mismas sesiones | Texto escrito antes de D65 | 4.9 | Un cambio de denominador obliga a releer los textos que lo nombran | Resuelto |

Criterio de verificación: cada corrección se probó contra el código anterior, que falla, y contra el nuevo, que pasa (registro, 1.7, 1.12 y 1.15). El 3 y el 8 se comprobaron además en el sitio.

## 7. Aprendizajes y restricciones descubiertas

**A121: el refresh se detiene por el dato, no por la fuente.** *Regla:* ante una fuente que no responde se conserva la última captura válida y se declara de qué corte es; solo un dato contradictorio o una pérdida detiene la publicación. *Principio:* C.8. *Ejemplo:* el SIL detenía el portal completo por un dato que ninguna pantalla muestra.

**A122: HTTP 200 no prueba que haya contenido.** *Regla:* toda lista se cuenta antes de guardar la captura; vacía solo es creíble en el año que recién empieza. *Ejemplo:* la API entregó vacía la lista de mociones de 2026 el 2026-12-24 a las 12:00 UTC y completa una hora después.

**A123: un arnés no toma «la última captura» como base.** *Regla:* la base de una prueba es un corte fijo. Si la elige con el máximo de archivos que crecen, cambia sola cada semana. *Ejemplo:* el arnés de P-113 quedó roto con el corte que él mismo ayudó a publicar (error 4).

**A124: un clon no mide lo ignorado.** *Regla:* el inventario de versionado se corre en la estación; en un clon no existen los archivos ignorados y da cero por construcción. *Ejemplo:* 0 desvíos en el clon y 89 en la estación (error 6).

**A125: «N casos, 0 fallas» no es una revisión.** *Regla:* antes de dar algo por cerrado, además del arnés se busca qué puede salir mal fuera de lo previsto, con código que no comparta funciones con el pipeline. *Ejemplo:* seis defectos después de declarar cerradas P-113 y P-115 (error 7).

**A126: si un análisis existe solo para leer una declaración, se cambia la declaración.** *Regla:* antes de ampliar un analizador, preguntarse si el dato puede escribirse de forma que baste leerlo. *Principio:* B.2. *Ejemplo:* D71 cerró tres pendientes borrando código.

**A127: la API de la Cámara cambia la forma de los nombres.** Desde diciembre entrega casi todos en mayúsculas y sin parte de las tildes. *Regla:* para un identificador ya visto rige el nombre que la misma fuente daba antes (paso 32).

## 8. Decisiones de diseño

| Id | Decisión | Decide | Dónde está |
|---|---|---|---|
| D63 | La tramitación se hereda cuando el SIL no responde | sesión, aprobada con la ruta | `decisiones/20261223_decision_refresh_tolerante.md` |
| D64 | La API completa el distrito que el insumo no cubre; si difieren, se detiene | sesión | mismo archivo |
| D65 | La asistencia se mide sobre el tiempo de ejercicio, y quienes entran y salen llevan su fecha | titular (opción A) | mismo archivo |
| D66 | Quien deja el cargo no sale del portal | titular | mismo archivo |
| D67 | El portal acumula los años desde 2026 | titular | `decisiones/20261224_decision_cobertura_anual.md` |
| D68 | `PCCH` se clasifica como derecha | titular | `decisiones/20261224_decision_tendencia_pcch.md` |
| D69 | Se acepta el residuo de atribución en los refs de PR | titular | `decisiones/20261224_decision_refs_pr_con_atribucion.md` |
| D70 | Ninguna sesión, votación ni cese declarado ya publicado desaparece | sesión, sobre D66 | `decisiones/20261224_decision_nada_desaparece.md` |
| D71 | La captura de cada paso se declara en una lista con nombre, no en un `switch` | sesión | registro, 1.16, y `CLAUDE.md` |

El titular descartó, además, escribir al Senado por el bloqueo del SIL (2026-12-24). No se vuelve a proponer.

## 9. Constantes y parámetros

| Constante | Antes | Ahora | Archivo | Motivo |
|---|---|---|---|---|
| `CORTE_FECHA` | `"2026-08-20"` | `"2026-12-24"` | `10_configuracion.R` | refresh; la mueve el bot |
| `ANIO_PROCESO` | `2026L` escrito a mano | derivado de `CORTE_FECHA` | `10_configuracion.R` | D67 |
| `ANIO_INICIO_COBERTURA` | no existía | `2026L` | `10_configuracion.R` | D67 |
| `DIAS_GRACIA_ANIO_CERRADO` | no existía | `30L` | `10_configuracion.R` | D67 |
| `MAPA_PARTIDO_TENDENCIA` | sin `PCCH` | `PCCH` como derecha | `10_configuracion.R` | D68 |
| `MAX_DIPUTADOS_NUEVOS` | no existía | `10L` | `10_configuracion.R` | D64 |
| `ESCANOS_CAMARA` | no existía | `155L` | `10_configuracion.R` | aviso del gate |
| `MAX_FALLAS_SEGUIDAS_SIL` | no existía | `5L` | `10_configuracion.R` | D63 |
| `CAPTURAS_POR_PASO` | ramas de un `switch` | lista con nombre | `10_utils.R` | D71 |

## 10. Arquitectura de archivos

El escáner se regenera en este cierre (`sello_escaner: regenerar`). Cambios de estructura: `50_documentacion/andamios/exploracion/` (23 scripts de sondeo que no estaban en git), `_archivo/20261224/` (el arnés reemplazado), `verificacion.yml`, cinco archivos de decisión y cuatro listas o marcadores nuevos en `activa/`. Verificación contra la política: censo con 0 desvíos, 7 excepciones de estructura y 3 de versionado, cada una con motivo.


## 11. Pendientes y ruta sugerida

### 11.1 Inventario

**P-105: nada revisa el contenido de las capturas crudas en busca de dato personal.**
*Contexto:* la compuerta del refresh valida rutas y no contenido (P-99). El barrido construido en la sesión 24 se rechazó por tres defectos y quedó en la rama `fix/encargo-a-derivacion-y-barrido` (`e965649`): declara limpio un archivo del que no leyó nada, trata de forma distinta dos formas de llamar a una función, y sale en 0 cuando solo hay derivados en staging. Desde esta sesión, la lista `50_datos_versionados_autorizados.md` trae una medición de R3 sobre todo lo versionado, hecha una vez y no en cada corrida.
*Tipo:* deuda técnica (gobernanza de datos). *Impacto:* alto si la fuente llega a publicar un dato personal; hoy, 0 coincidencias medidas. *Dependencias:* ninguna. *Complejidad:* alta, el defecto central es de diseño. *Principios:* un cero sin volumen declarado no es un cero.
*Precauciones:* 🔒 la rama no se rebasea ni se borra: es el insumo. No ajustar un patrón para silenciar un hallazgo. Exige panel adversarial y sesión propia.
*Enfoque sugerido:* rediseñar con la reconciliación entre bytes leídos y bytes en disco como invariante de la función; alcance fijo declarado. Antes de diseñar, medir si el patrón de R3 y el inventario del kit cubren ya parte del trabajo.
*Criterio de éxito:* un archivo ilegible, uno con UTF-8 inválido y uno con un byte nulo salen como `ilegible` y detienen el job; con crudo sin cambios la compuerta no sale en 0 en silencio; un panelista construye su propio señuelo y el arnés lo detecta.

**P-94: construir y publicar la entidad temática.**
*Contexto:* es el objetivo declarado del proyecto y no tiene dependencias externas. La única vía que pasó la medición es el sufijo del boletín (`50_documentacion/andamios/50_veredicto_vias_tematicas_derivadas.md`): cubre todos los boletines, pero no existe un catálogo oficial que le dé nombre.
*Tipo:* funcionalidad. *Impacto:* alto. *Complejidad:* alta. *Dependencias:* una decisión del titular sobre cómo se rotulan los grupos.
*Precauciones:* el sufijo no se publica como «tema» ni se le inventa una glosa (D42, D52, D53); la tabla interpretable es solo la del periodo vigente, porque el universo completo agrega dos composiciones de la Cámara y cancela signos (A99). Las cifras del veredicto son del corte 2026-08-12: remedirlas.
*Enfoque sugerido:* sesión propia que abra con la decisión de rótulo y una maqueta.
*Criterio de éxito:* la entidad publicada, con su rótulo empírico declarado y su corte de periodo explícito.

**Tramitación sin actualizar (consecuencia aceptada de D63).**
*Contexto:* el SIL sigue detrás del desafío de Cloudflare. El paso 37 lo intenta en cada corrida y la retoma sola si responde. *Tipo:* bloqueo externo. *Impacto:* bajo hoy, porque ninguna pantalla la muestra; medio para P-94 si usara etapas. *Precauciones:* ⚠️ no eludir el desafío; el titular decidió no escribir al Senado. *Criterio de éxito:* duda 6 de §11.4.

**Divergencia de P-103, para el kit.**
*Contexto:* SETTINGS §2.1 admite `diferido` solo si la tabla temática declara una población menor que la del archivo; el instrumento de cierre lo admite con cualquier diferencia. Aquí no tiene efecto, porque la tabla cuadra. *Tipo:* documentación (cartera). *Criterio de éxito:* el kit alinea los dos textos.

**Diferidos sin cambio:** P-2 (`RebajaAsistencia` y `RebajaQuorum`), P-54 (PAT-01 como precondición estructural), pipeline del Senado, P-104 (vive fuera de este repositorio).

### 11.2 Evaluación de deuda técnica

*Zonas frágiles.* (1) La publicación sigue dependiendo de que una persona mergee el PR semanal; ahora el PR avisa si se acumulan, pero nadie avisa si no se abre ninguno, salvo el correo de GitHub por corrida fallida. (2) El paso 33 no incluye una sesión celebrada cuya asistencia la fuente todavía no publica; lo dice solo en el registro de la corrida y se corrige sola la semana siguiente. (3) `50_verificar_guarda_bot.R` sale con estado 1 en dos de sus fases (`criterios` y `p76p77`) desde antes de esta sesión: sus expectativas son de agosto. No está en CI.
*Oportunidades.* Retirar o actualizar esas dos fases la próxima vez que se toque la guarda del bot.

### 11.3 Auditoría de cierre (POLITICA 5.6, preguntas «Cierre»)

| # | Pregunta | Respuesta |
|---|---|---|
| 2 | ¿El pipeline corre de cero sin intervención? | **Sí**, medido el 2026-12-24 sin capturas del corte y con la fuente real (registro, 1.15). En GitHub, con el código final, pendiente: duda 1 |
| 5 | ¿Cada transformación crítica tiene check? | **Parcial:** el contenido de las capturas, no (P-105) |
| 6 | ¿Outputs reproducibles e idempotentes? | **Sí**: 947 JSON iguales al regenerar sin red (registro, 1.16) |
| 7 | ¿Decisiones metodológicas como constantes? | **Sí**, y mejoró (§9) |
| 8 | ¿Nombres sin tildes, ñ ni espacios? | **Sí en el árbol vivo**; un nombre con espacio en `andamios/`, congelado |
| 9 | ¿Guarda de locale instalada, idéntica y vista fallar? | **Sí** en instalación e identidad. Sin locale UTF-8 el arnés de P-113 se detiene (error 9) |

### 11.4 Compuerta de dudas (SETTINGS §2.1)

Ninguna se cierra en la sesión: todas dependen de una corrida futura y ninguna antecede a una operación irreversible.

| # | `supuesto` | `predicado` | `medicion` |
|---|---|---|---|
| 1 | El código de los PR #36 a #39 corre en GitHub igual que en el ensayo | la corrida programada del 2026-12-28 termina en `success`, abre un PR cuya única ruta fuera de datos es `10_utils/10_configuracion.R`, y en su índice 1054 y 1119 tienen tendencia `derecha` | `gh run list -R tomgc/transparencia_legislativa_chile -w refresh-semanal.yml -L 3` y el fragmento de §13 |
| 2 | El segundo intento se omite si la semana ya tiene rama | en la corrida del 2026-12-30, el job `decidir` imprime `correr=no` | `gh run view -R tomgc/transparencia_legislativa_chile --log` sobre esa corrida, filtrando `correr=` |
| 3 | El aviso de acumulados funciona con el `gh` real | con un PR de refresh anterior abierto, el título del nuevo contiene «anteriores sin mergear:» | `gh api` sobre el PR nuevo, campo `title` |
| 4 | El primer corte de 2027 suma sin perder 2026 | en el PR del 2027-01-04 las fichas traen `anios` 2026 y 2027, y el gate queda en OK | el cuerpo del PR y `jq .votaciones.anios` sobre un perfil de la rama |
| 5 | La captura definitiva de 2026 se hace una vez | después del corte 2027-02-08 no existe una captura `20270208` de 2026 en `20_insumos/camara/` | `git ls-files '20_insumos/camara/20270208_*_2026_*'` vacío |
| 6 | La tramitación vuelve sola cuando el SIL responda | en el primer corte con el SIL en HTTP 200, el PR deja de avisar tramitación heredada | el cuerpo de ese PR |

No existe `50_documentacion/andamios/logs/auditorias_log.md` (fuente: `ls`, 2026-12-24), así que la subsección «Auditoría de cifras» se omite.

### 11.5 Ruta sugerida para la próxima sesión

| Prioridad | Qué | Panel | Criterio de éxito |
|---|---|---|---|
| Al abrir | Comprobar la corrida del 2026-12-28 y que su PR esté mergeado (dudas 1 a 3) | No | el corte de Pages es el más reciente |
| 1 | **P-105:** rediseñar el barrido de dato personal | Sí, obligatorio | el de §11.1 |
| 2 | **P-94:** entidad temática, en sesión propia | Sí | el de §11.1 |

**Por qué este orden:** si la corrida del 28 falló, es un bug activo y pasa a ser el foco (criterio 1 de SETTINGS §1.2.4). Si no, P-105 es la única deuda técnica con rama viva y va antes que una funcionalidad nueva. **Conviene diferir:** P-94 a su propia sesión, porque abre con una decisión del titular; no va junto con P-105.
**Ruta alternativa:** empezar por P-94 si el titular prefiere avanzar en producto. P-105 no lo bloquea.

## 12. Instrucciones específicas para la próxima sesión

Heredadas y vigentes:

- ⚠️ **NO** afirmar la versión de un documento normativo sin transcribir su línea de encabezado leída en el turno.
- ⚠️ **NO** dar por vigente ninguna cifra de este traspaso: corte, hashes, conteos, estado de PR y cobertura se remiden.
- ⚠️ **NO** agrupar pendientes por afinidad temática: el criterio es cómo se verifica cada uno (A115).
- ⚠️ **NO** cerrar un falso positivo de una guarda sin medir antes si el código que audita puede producirlo.
- ⚠️ **NO** medir equivalencia de código con `deparse()`: no ve comentarios (A111).
- ⚠️ **NO** afirmar que un conjunto de defectos comparte causa sin medirlo (A113).
- ⚠️ **NO** usar `gh pr list` para el estado de un PR: endpoint propio (`gh api`, ruta `pulls` y su número).
- ⚠️ **NO** hacer `checkout` cruzando un commit que versiona o desversiona un path sin verificar si hay copia local ignorada ahí (A109).
- ⚠️ **NO** correr `git fetch`, `pull` ni nada que escriba en `.git` desde una carpeta montada; la sesión lee con `GIT_OPTIONAL_LOCKS=0` (A118).
- ⚠️ **NO** pedir al titular que actualice la knowledge base del Project: no es fuente (A120).
- ✅ **ANTES** de creerle un cero a un arnés de detección, calibrarlo con señuelos y declarar el volumen barrido en el mismo bloque (A106, A108).
- ✅ **ANTES** de aceptar un veredicto de panel, verificar que el panelista superó su control negativo.
- ⚠️ **NO** citar hashes del traspaso v24 ni de entradas antiguas del backlog sin pasarlos por la tabla de equivalencias del traspaso v25 §4.4: la historia fue reescrita (A117).
- ✅ **ANTES** de mergear cualquier PR, medir qué más arrastra su rama.
- ✅ **ANTES** de mergear un PR de refresh, medir su `merge-base` con `main`, las rutas fuera de datos y `20_insumos/territorio/` (§13).
- ✅ **ANTES** del primer acto de un turno cuya fecha cambió, remedir candado, último hash citado y normativos del kit (A116).
- 🔒 `fix/encargo-a-derivacion-y-barrido` queda en `e965649`: no se rebasea, no se borra, es el insumo de P-105.
- 🔒 `sellar()`, `leer_sellado()` y `validar_corte()` no se tocan.
- 🔒 `10_utils/10_utils.R` no adquiere dependencias de paquetes.
- 🔒 `DIRECTORIOS_CRUDO` es declaración única: ampliarla amplía lo que el bot versiona.
- 🔒 `20_insumos/territorio/` no lo commitea el bot (D5).
- 🔒 Los intermedios no se versionan (D24).
- 🔒 `main` no recibe escrituras automáticas ni push directo del bot.
- 🔒 Ninguna captura cruda ya escrita se modifica ni se borra.
- 🔒 `sin_registro` no se imputa, ni en el dato ni en la presentación.
- 🔒 R es el único lenguaje, en todo contexto.
- 🔒 `git` siempre con `-C` y ruta absoluta, `gh` siempre con `-R` salvo `gh api`, `git add` siempre con ruta acotada.

Nuevas de v26:

- ⚠️ **NO** proponer escribir al Senado ni a otra institución por el bloqueo del SIL: el titular lo descartó. Tampoco eludir el desafío de Cloudflare.
- ⚠️ **NO** redactar ni asignar una tarea que depende de una decisión que va en el mismo mensaje (error 5).
- ⚠️ **NO** correr el inventario de versionado en un clon y dar su resultado por el de la estación (A124).
- ⚠️ **NO** declarar cerrado un pendiente solo porque el arnés está en verde (A125).
- ✅ **ANTES** de agregar un paso al pipeline, registrarlo en los cuatro sitios que nombra `CLAUDE.md` (`PASOS`, `PASOS_EXTRACCION`, `INTERMEDIOS_PIPELINE`, `CAPTURAS_POR_PASO`).
- ✅ **ANTES** de versionar una fuente nueva, agregarla con su medición a `50_datos_versionados_autorizados.md`.
- ✅ **AL** recibir un reporte de Claude Code, abrir diciendo que se leyó y qué se verificó.
- 🔒 Las capturas `20_insumos/camara/*_diputados.rds` son el historial de quienes se fueron (D66).
- 🔒 La primera captura de un año cerrado hecha desde el 30 de enero es definitiva y no se borra (D67).
- 🔒 Ninguna persona, sesión, votación ni cese declarado ya publicado desaparece del portal (D66, D70).

## 13. Fragmentos de código de referencia

Revisión de un PR del refresh antes de mergearlo. Se corre en la estación, después de que Claude Code hizo `fetch`; la fecha es la del corte.

```bash
RAIZ="$HOME/Projects/transparencia_legislativa_chile"
g(){ GIT_OPTIONAL_LOCKS=0 git -C "$RAIZ" "$@"; }
r=origin/refresh/2026-12-28; mb=$(g merge-base "$r" origin/main)
g rev-list --left-right --count "$r"...origin/main
g diff --name-only "$mb" "$r" | grep -vE '^(20_insumos/(camara|senado)|40_salidas/json|docs/data)/'
g diff --name-only "$mb" "$r" | grep -c '^20_insumos/territorio/'
g diff --name-only --diff-filter=D "$mb" "$r" | wc -l
g show "$r:docs/data/indice_diputados.json" | jq -c '.[] | select(.id == "1054" or .id == "1119") | [.id, .partido, .tendencia]'
```

Esperado: 1 adelante y 0 atrás; solo `10_utils/10_configuracion.R`; 0; 0; tendencia `derecha` en los dos.

Auditoría independiente de lo publicado, con el corte ya en el árbol (el segundo comando consulta la API):

```bash
Rscript 50_documentacion/andamios/50_auditar_corte_publicado.R
Rscript 50_documentacion/andamios/50_auditar_corte_publicado.R --red
```

Los patrones estables del proyecto viven en `CLAUDE.md` y en `documentacion_tecnica_v1.md`.

## 14. Síntesis para la apertura

- **Dónde quedó:** el refresh está reparado y el portal publica el corte 2026-12-24, con el historial de quienes dejaron el cargo y listo para el cambio de año. La deuda documental y de ordenación que venía de v24 está cerrada. Falta ver el código final en una corrida programada, la del lunes 2026-12-28.
- **Foco propuesto:** P-105, rediseñar el barrido de dato personal de las capturas crudas. Criterio de éxito: un archivo ilegible, uno con UTF-8 inválido y uno con un byte nulo salen como `ilegible` y detienen el job, y un panelista construye un señuelo que el arnés detecta.
- **Acciones al abrir:** (1) `/apertura` en Claude Code; (2) leer este traspaso del disco; (3) medir las dudas 1 a 3 de §11.4 y confirmar que el PR del 2026-12-28 está mergeado; (4) proponer la ruta.
- **Contingencias:**
  - si la corrida del 2026-12-28 falló, entonces ese bug es el foco y P-105 espera.
  - si hay más de un PR de refresh abierto, entonces se mergea solo el más reciente y los demás se cierran sin merge.
  - si ya pasó el 2027-01-04, entonces se mide también la duda 4.
  - si el titular prefiere producto, entonces el foco es P-94 y la sesión abre con la decisión de rótulo.
- **Insumos de la próxima sesión:**
  1. *Normativos* (no se adjuntan; se leen de `gobernanza/` del kit o de `activa/`): `POLITICA_PROYECTO.md` (`> **Versión 6.9 — vigente.** Documento maestro único de arquitectura y`) y `SETTINGS_Y_PROMPTS_OPERACIONALES.md` (`> **Versión 57.** Emitida con el protocolo de encargos v1.18 por el encargo`).
  2. *Opcionales:* `CLAUDE.md` si la sesión corre en Claude Code; el protocolo de encargos del kit para P-105.
  3. *Específicos:* `traspaso_cierre_v26.md` (del disco con la carpeta conectada; si no, adjunto) y, para P-105, la rama `fix/encargo-a-derivacion-y-barrido` y la ficha de P-105 en `traspasos/archivo/traspaso_cierre_v24.md`.
- **Nota final obligatoria:** si algún archivo listado cambió entre sesiones, adjuntar la versión más actualizada al abrir y avisarlo debajo del mensaje de apertura.

## 15. Errores del asistente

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

### Fricciones (SETTINGS §2.2.17)

friccion: el titular preguntó dos veces si se había leído el reporte de Claude Code («leiste esto?», «esto lo viste?») → el turno que recibe un reporte abre diciendo que se leyó y qué se verificó.

friccion: el titular pidió juntar las dudas en una sola consulta → las decisiones abiertas se acumulan y se presentan una vez, con recomendación.

## 16. Fuera del repositorio

| qué | dónde quedó | por qué no hace falta, o cómo se vuelve a obtener |
|---|---|---|
| Historial del chat de la sesión 26 y los parches entregados ahí | conversación de Claude | no hace falta: lo aplicado está en los PR #34 y #36 a #39, y la evidencia, en el registro de la sesión |
| Capturas y corridas de ensayo (2026-12-23, 2026-12-24 y cortes simulados de 2027) | temporal de la sesión, que se borra | no hacen falta: el corte publicado lo produjo el bot; se repiten con `run_all()` y con el arnés de P-113 |
| Borrador de carta al Senado | conversación de Claude | descartado por el titular; no se retoma |
| Copias de los normativos y del protocolo de encargos | knowledge base del Project | no hacen falta: no es fuente desde SETTINGS v52; los vigentes están en el kit |
| Notas de la memoria del Project, casi todas del estado de la sesión 24 | memoria del Project en claude.ai | no hacen falta: no es fuente; el estado vigente está en este traspaso y en `ESTADO.md` |

La sesión no escribió en la knowledge base. En la memoria del Project corrigió una línea, la que decía que los normativos se leen de la knowledge base (`ways-of-working.md`, 2026-12-24).
