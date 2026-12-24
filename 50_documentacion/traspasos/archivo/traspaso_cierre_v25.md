# Traspaso de cierre v25: transparencia_legislativa_chile

## 1. Identificación

- **Proyecto:** `transparencia_legislativa_chile` (portal de transparencia legislativa del Congreso de Chile, serverless, GitHub Pages).
- **Versión:** v25. **Fecha de cierre:** 2026-12-23. **Sesión:** 25.
- **Foco:** sesión de diagnóstico, sin cambios de código. Abrió el 2026-09-17, remidió las premisas del encargo E (2026-09-17 y 2026-09-23), quedó detenida antes de ejecutar nada, el titular cerró su candado el 2026-10-07 y se retomó el 2026-12-23 solo para medir el estado tras tres meses y cerrar con traspaso.
- **Entorno:** Claude conversacional (Cowork, cloud) como redactor, con la carpeta del repositorio y la del kit conectadas desde la estación macOS (lectura, más un borrado autorizado de dos residuos propios en `.git`). Claude Code no ejecutó encargos en esta sesión; corrió `/apertura` (2026-09-17) y una medición de solo lectura (2026-12-23).
- **Normativos usados:** al abrir, `> **Versión 5.8 — vigente.**` (POLITICA) y `> **Versión 37.**` (SETTINGS), y luego `> **Versión 38.** Un cambio respecto a v37, en §2.2.15: …` (2026-09-23). Al cerrar, desde `gobernanza/` del kit: POLITICA `> **Versión 6.9 — vigente.** Documento maestro único de arquitectura y` y SETTINGS `> **Versión 57.** Emitida con el protocolo de encargos v1.18 por el encargo`, con el instrumento `cierre_sesion_autonomo_cc_v20.md`. Las copias versionadas en `50_documentacion/activa/` siguen en `> **Versión 5.8 — vigente.**` y `> **Versión 38.** …` hasta el próximo `/apertura` o `/cierre` (fuente: `grep -m1` sobre kit y `activa/`, 2026-12-23).
- **Archivos principales modificados:** ninguno por la sesión. `main` previo al commit de cierre: `c4fa0b9` (fuente: `git rev-parse --short origin/main`, 2026-12-23).

## 2. Resumen ejecutivo

La sesión se abrió para ejecutar el encargo E (gobernanza documental) y su Fase A ya cambió el encargo: el gatillo 4ter estaba apagado (la guarda de locale existe y es idéntica a la plantilla), P-112 no era una divergencia de redacción sino una tabla que el `diferido` congela y que se desfasa más con cada cierre, P-111 citaba 42 archivos y no 36, y P-60 se reducía a cinco renombres porque el único archivo con espacios vive en `andamios/`, que está congelado. La revisión que pidió el titular el 2026-09-23 destapó lo más importante: `main` seguía en el corte 2026-08-20 con varias ramas de refresh sin mergear, y la knowledge base iba una versión de SETTINGS detrás del kit. La sesión no ejecutó nada después de eso. Tres meses más tarde, al retomarla, la medición mostró que el contexto entero había cambiado. La historia del repositorio fue reescrita para quitar la atribución a la herramienta (todos los hashes de v24 quedaron invalidados), el titular cerró el candado de esta sesión el 2026-10-07, los normativos volvieron a versionarse en `activa/` (en versiones viejas), el kit avanzó a POLITICA 6.9 y SETTINGS 57, y el refresh no produce ramas desde el 2026-11-09, con `main` todavía en el corte 2026-08-20. Dos hallazgos nuevos son materiales: el portal publica datos de agosto, y 18 de los 33 refs de PR en GitHub siguen alcanzando commits con atribución, de modo que la reescritura no cumplió su objetivo en el remoto. La sesión cierra con diez errores del asistente registrados, de los cuales siete son de la familia afirmar sin medir o sin leer la fuente vigente.

## 3. Estado al cierre

**Qué funciona.**

| Componente | Última evidencia |
|---|---|
| Refresh semanal (bot) | produjo `refresh/2026-11-09` (commit `74c8ddb` del bot, head de PR #33 por coincidencia de sha en `git ls-remote origin 'refs/pull/*/head'`); ninguna rama posterior (fuente: `for-each-ref --sort=-committerdate`, 2026-12-23) |
| Guarda de locale | `10_utils/10_locale.R` idéntico a `plantillas/10_locale.R` del kit, invocada en `10_configuracion.R:24`, marcador `50_locale_utf8.md` presente (fuente: `diff -q`, `grep -n`, `test -f`, 2026-12-23) |
| `main` sin atribución | 0 trailers `Co-Authored-By` en `origin/main` y 0 en las refs remotas locales (fuente: `git log … --format=%B | grep -ci co-authored-by`, 2026-12-23) |
| Árbol | limpio, `HEAD` = `origin/main` = `c4fa0b9` (fuente: `git status --porcelain`, `rev-parse`, 2026-12-23) |

**Qué no funciona.**

| Síntoma observable | Dónde |
|---|---|
| `main` sigue en `CORTE_FECHA <- "2026-08-20"`; 11 ramas `refresh/*` sin mergear, de 2026-08-24 a 2026-11-09 | `origin/main`, `10_utils/10_configuracion.R` (fuente: `git show`, bucle `merge-base --is-ancestor`, 2026-12-23) |
| Ninguna rama de refresh después del 2026-11-09, con el `cron` intacto (`"0 11 * * 1"`) y el workflow sin cambios desde el 2026-08-19 | `.github/workflows/refresh-semanal.yml` (fuente: `git show`, `git log -1 -- <workflow>`); causa no medida (sin acceso a `gh` desde la sesión) |
| 18 de 33 refs `refs/pull/*/head` del remoto alcanzan commits con `Co-Authored-By` (29 presentes como objeto local; 4 no medibles) | GitHub (fuente: `git ls-remote` y `git log <sha> --format=%B`, 2026-12-23) |
| `CLAUDE.md` L6 afirma que los normativos «no se versionan» desde `c1e18fd`: es falso desde `c4fa0b9`, que los versiona otra vez, y ese hash ya no existe en `main` | `CLAUDE.md` |
| Copias versionadas de los normativos desfasadas del kit (`Versión 5.8`/`Versión 38.` contra `Versión 6.9`/`Versión 57.`) | `50_documentacion/activa/` (las sincroniza `/apertura`) |
| Los defectos de v24 sin tocar: barrido de dato personal (P-105) fuera de `main`, falsos negativos heredados del localizador (P-107), cuatro referencias de gobernanza | ver §11 |

**Delta respecto a v24.** Ningún cambio hecho por la sesión. En el repositorio, fuera de sesión: reescritura de historia sin atribución, CLAUDE.md v7, migración del legado de encargos a `50_documentacion/encargos/historico/`, alineación de `.gitignore` con la cartera (con re-versionado de los normativos y escáner nuevo), y cierre del candado de esta sesión (§4.4).

## 4. Registro detallado de cambios

**4.1 Fase A de apertura y su revisión (2026-09-17 y 2026-09-23).**
*Archivos:* ninguno. *Categoría:* diagnóstico/exploración.
*Qué se hizo:* lectura completa del traspaso v24, lectura del backlog por capas, verificación de normativos por línea de encabezado, gatillos 4bis y 4ter, auditoría de apertura 5.6, y remedición de las premisas del encargo E sobre el disco.
*Hallazgos (medidos esa vez, hoy históricos):* 4ter apagado; 72 entradas contiguas en el Detalle contra una columna N que suma 68; 42 archivos versionados citaban los normativos; 5 archivos sin prefijo en `activa/`; el archivo con espacios vive en `andamios/`; 13 rutas absolutas del repo, todas en `andamios/`; `main` en corte 2026-08-20 con 5 ramas de refresh sin mergear al 2026-09-23; knowledge base en SETTINGS 37 con el kit en 38; instrumento de cierre v14 ya reemplazado por v15.
*Por qué importa:* la ruta propuesta en el traspaso v24 (encargo E primero) se apoyaba en premisas que la medición cambió; la ruta revisada puso primero la puesta al día de producción.
*Cómo se verificó:* comandos de solo lectura en la estación (`ls`, `diff -q`, `git grep -l`, `git ls-files`, `merge-base`, recuento en awk sobre el backlog).

**4.2 Retiro de dos residuos que dejó la propia sesión (2026-09-23).**
*Archivos:* `.git/objects/maintenance.lock` (0 bytes) y `.git/objects/pack/pack-f81d0075….keep` (23 bytes). *Categoría:* integración/repo (no cuenta en el backlog: es error del asistente corregido de inmediato).
*Qué se hizo:* un `git fetch` corrido desde la VM sobre la carpeta montada, sin permiso de borrado, dejó los dos archivos; se pidió el permiso de borrado, se borraron esos dos y solo esos, y se verificó `git status --porcelain` vacío.
*Ver:* error E5 (§15) y A118.

**4.3 Diagnóstico de reanudación (2026-12-23).**
*Archivos:* ninguno. *Categoría:* diagnóstico/exploración.
*Qué se hizo:* lectura de la knowledge base (sin cambios desde 2026-09-23), medición del repositorio y del kit en solo lectura (`GIT_OPTIONAL_LOCKS=0`, sin `fetch`; Claude Code había hecho el `fetch`), lectura de SETTINGS v57 (§1.2.1, encabezado, §2.1, §2.1bis, §2.2, §2.2.14 a §2.4) y de las precondiciones de F0 del instrumento v20.
*Hallazgos:* §3 y §11. El más grave para el portal, P-113; el más grave para la gobernanza, P-114.

**4.4 Cambios en el repositorio hechos fuera de esta sesión (observados, no son autoría de la sesión ni cuentan en su backlog).**

| Commit (historia nueva) | Fecha | Qué hizo | Archivos |
|---|---|---|---|
| `c31f58c7` | 2026-10-07 | cierra el candado de esta sesión («sesion cerrada confirmada por el titular») | `ESTADO.md` |
| `b22d1c2c` | 2026-10-07 | migra el legado de encargos a `50_documentacion/encargos/historico/` (61 rutas versionadas bajo `historico`, fuente: `git ls-files | grep -ci historico`) | `activa/`, `andamios/logs/` |
| `121564b7`, `4f507073` | 2026-10-28 | CLAUDE.md v7 y la excepción de push con visto bueno por GitHub Pages | `CLAUDE.md` |
| `74964525`, `7eac8995` | 2026-11-04 | sin atribución de la herramienta (`.claude/settings.json`) y `commit_cierre` tras la reescritura de historia | `.claude/settings.json`, `ESTADO.md` |
| `c4fa0b9d` | 2026-12-08 | alinea `.gitignore` con la cartera (kit `b3ee416`): vuelve a versionar los normativos en `activa/`, reemplaza el escáner y sus retratos | `.gitignore`, `00_escanear_proyecto.R`, `activa/`, `estructura/` |

Equivalencias de hash útiles para leer el traspaso v24 (historia vieja → nueva, por mensaje de commit): `c1e18fd` → `bd58cacf`; `1bc9d3e` → `d8ca21e`; `0497799` → `d4146e72`; `c4a9323` → `c0518db5`; `ff71730` (rama del barrido) → `e965649` (fuente: `git log --format=%h %s` y `rev-parse`, 2026-12-23).

## 5. Backlog acumulativo

Una entrada nueva, numeración provisional 73 (el ejecutor renumera desde disco). Ver `50_documentacion/activa/backlog_acumulativo.md`. `recuento_tematico: diferido`: la columna N suma 68 y la última entrada en disco es la 72 (fuente: recuento sobre el archivo, 2026-12-23), lo que SETTINGS §2.1 licencia (población declarada menor) y el instrumento v20 acepta (N ≠ U). El costo de seguir difiriendo es P-112.

## 6. Bugs de la sesión

No aplica en esta sesión: no se escribió código. Los bugs de código vivos son los de v24 (§11, P-105 y P-107 a P-109).

## 7. Aprendizajes y restricciones descubiertas

**A116: una sesión de chat puede sobrevivir al estado que la sostiene.** Entre dos turnos de esta sesión pasaron tres meses; en ese tiempo cambiaron los hashes, el protocolo y el candado. *Regla:* cuando la fecha del entorno cambia entre turnos, el primer acto del turno es remedir candado (`ESTADO.md` en `origin/main`), ancestro del último hash citado y línea de encabezado de los normativos del kit, antes de emitir cualquier instrucción que dependa de ellos. *Principio:* B.1. *Ejemplo:* la instrucción a Claude Code del 2026-09-23 esperaba `c4a9323` y Claude Code se detuvo bien en su paso 1.

**A117: reescribir la historia rompe toda cita de hash en archivos vivos.** *Regla:* tras una reescritura, las citas de hash en documentos vivos (`CLAUDE.md`, `ESTADO.md`) se inventarían y se corrigen; las de documentos históricos (traspasos archivados, entradas antiguas del backlog) no se reescriben, y la tabla de equivalencias va en el traspaso siguiente. *Ejemplo:* `CLAUDE.md` L6 cita `c1e18fd`.

**A118: en una carpeta montada sin permiso de borrado, git no se escribe.** `git fetch` crea y borra locks; sin `unlink` deja `maintenance.lock` y `.keep` en el `.git` del titular. *Regla:* desde la sesión, git corre solo en lectura, con `GIT_OPTIONAL_LOCKS=0` y sin `fetch`, `pull` ni índice (lo mismo que SETTINGS §2.4 exige para verificar el eco); el `fetch` lo hace Claude Code en la estación.

**A119: reescribir la historia local no reescribe los refs de PR de GitHub.** `refs/pull/NN/head` conserva el sha del PR original, y con él toda su historia. *Regla:* un encargo que quita atribución termina midiendo `git ls-remote origin 'refs/pull/*/head'` contra los trailers; sin eso, su criterio de éxito mide un proxy (las ramas) y no el riesgo (lo alcanzable en el remoto). *Ejemplo:* 18 de 33 refs con trailers.

**A120: la knowledge base del Project dejó de ser fuente (SETTINGS v52).** *Regla:* los normativos se leen de `gobernanza/` del kit o de `activa/`; pedir al titular que actualice la knowledge base es una acción que el protocolo ya no admite.

## 8. Decisiones de diseño

**D62: la sesión 25 cierra como sesión de diagnóstico, sin ejecutar ni el refresh ni el encargo E.**
*Alternativas:* (a) reabrir el candado desde este chat y ejecutar el paso 1 (refresh); (b) cerrar con traspaso y abrir una sesión nueva.
*Justificación:* el candado ya estaba cerrado por el titular, el protocolo vigente (SETTINGS 57) no es el que la sesión usó (37 y 38), y nada de lo medido antes del 2026-12-23 seguía vigente. Ejecutar sobre ese contexto repite el modo de fallo de A116.
*Decisión del titular:* «si, cierra la sesión, deja todo muy bien documentado y partimos en una sesion fresca» (2026-12-23).
*Implicancia:* la sesión 26 hereda una ruta medida hoy, no la del traspaso v24.

## 9. Constantes y parámetros

Sin cambios. `CORTE_FECHA` sigue en `"2026-08-20"` en `main`; las vigentes viven en `10_utils/10_configuracion.R` y `10_utils/10_utils.R`.

## 10. Arquitectura de archivos

El escáner se regenera en este cierre (`sello_escaner: regenerar`); el último retrato en `main` es `20261208_134728`, producido por `c4fa0b9` fuera de sesión. Cambios de estructura desde v24, todos fuera de sesión: `50_documentacion/encargos/historico/` nuevo, con el legado de encargos y logs; `encargo_*.md` fuera de `activa/`; normativos de nuevo versionados en `activa/`. Verificación contra la política: P-60 (§11).

## 11. Pendientes y ruta sugerida

### 11.1 Inventario

**P-113: el portal publica el corte 2026-08-20 y el refresh no produce ramas desde el 2026-11-09.** (nuevo)
*Contexto:* 11 ramas `refresh/*` sin mergear, de 2026-08-24 a 2026-11-09, todas con base en la historia nueva. La más reciente, `refresh/2026-11-09` (PR #33, `74c8ddb`), está 1 commit adelante y 1 atrás de `main`, toca 1 669 archivos, la única ruta fuera de datos es `10_utils/10_configuracion.R` (corte 2026-11-09), 0 rutas de `territorio/`, y `merge-tree` no muestra conflictos con `main` (fuente: comandos de §3, 2026-12-23). Tampoco hay rama del 2026-10-05.
*Tipo:* bug activo probable (hipótesis: falla del job o workflow deshabilitado; verificar con `gh run list -R tomgc/transparencia_legislativa_chile -w refresh-semanal.yml -L 12`). *Impacto:* alto: es lo único que el público ve. *Dependencias:* ninguna. *Complejidad:* baja si el job corre; media si falla.
*Precauciones:* ✅ antes de mergear, medir qué trae la rama (§12); estado de PR por endpoint propio, nunca `gh pr list`; los PR superados se cierran sin merge, no se borran ramas.
*Enfoque sugerido:* (1) diagnosticar las corridas posteriores al 2026-11-09; (2) `workflow_dispatch` para un corte fresco; (3) si corre, revisar y mergear ese PR; si no, diagnosticar la falla por frontera; (4) cerrar sin merge los PR superados; (5) verificar el corte servido por Pages.
*Criterio de éxito:* `CORTE_FECHA` en `main` y el corte servido por Pages iguales al corte más reciente, y la causa de la detención escrita con su evidencia.

**P-114: la reescritura sin atribución no alcanzó los refs de PR de GitHub.** (nuevo)
*Contexto:* 18 de 33 `refs/pull/*/head` alcanzan commits con `Co-Authored-By`; 29 refs presentes como objeto local, 4 no medibles (fuente: §3). `quitar_atribucion_repo_v1.md` del kit edita títulos y cuerpos de PR (F6), pero no trata los refs.
*Tipo:* decisión de alcance y gobernanza (titular, con alcance de cartera). *Impacto:* medio. *Complejidad:* baja de medir, alta de resolver (hipótesis: GitHub no deja borrar `refs/pull/*` a su dueño; verificar con la documentación de GitHub o con su soporte).
*Criterio de éxito:* decisión del titular registrada (aceptar el residuo, pedir purga a GitHub o recrear el repositorio) y, si se actúa, 0 refs de PR con trailers medidos con el fragmento de §13.

**P-111 (reformulado): referencias a la gobernanza en archivos vivos.**
*Contexto:* `c4fa0b9` volvió a versionar los normativos (los dos en `git ls-files`, no ignorados), así que el problema de v24 («ausentes de un clon fresco») ya no existe tal como se escribió. Queda que `CLAUDE.md` L6 afirma que no se versionan y cita `c1e18fd`, que no existe en `main`. 43 archivos versionados citan los normativos; 3 citan `c1e18fd` (`CLAUDE.md`, el traspaso v24 y el backlog, y solo el primero es vivo) (fuente: `git grep -l`, 2026-12-23).
*Tipo:* documentación. *Impacto:* medio. *Complejidad:* baja.
*Criterio de éxito:* `CLAUDE.md` describe el régimen vigente sin hashes pre-reescritura, y un clon fresco no tiene rutas citadas inexistentes (medido sobre el clon).

**P-103 (remedir): SETTINGS contra el instrumento de cierre vigente.**
*Contexto:* la comparación se hace ahora contra `> **Versión 57.** …` e instrumento `> **Versión 20.** …`. Una divergencia ya medida: SETTINGS §2.1 licencia `diferido` con «población menor» y el instrumento lo decide por «N ≠ U» (F0 5ter).
*Tipo:* documentación (cartera). *Criterio de éxito:* comparación escrita con ambas líneas de encabezado transcritas y la divergencia reportada a `herramientas_dev`.

**P-112: la Clasificación temática está congelada en 68 y el archivo crece.**
*Contexto:* con `diferido`, el instrumento deja la tabla byte a byte (I2ter); la suma es 68 (las entradas 1-67 más el +1 heredado de v06) y el Detalle va en 72, 73 tras este cierre. La prosa bajo la tabla aún dice 67.
*Tipo:* deuda heredada. *Impacto:* medio. *Dependencias:* §2.2.5 (la corrección entra como entrada nueva, nunca reescribiendo).
*Criterio de éxito:* columna N igual al recuento del Detalle, y el siguiente cierre sale con `recuento_tematico` ausente sin que bloquee I2bis.

**P-60: ordenación del repositorio.**
*Contexto:* sin `50_ordenacion_repositorio.md`. Re-medido tras la migración de encargos: en `activa/` quedan 2 archivos sin prefijo ni excepción (`exploracion_api_camara.md`, `procedimiento_actualizacion.md`); el único nombre con espacio del árbol está en `andamios/` y no se toca (fuente: `ls`, `git ls-tree`, 2026-12-23). SETTINGS v57 §4.7.2 tiene ahora siete bloques (con el de versionado de v53).
*Criterio de éxito:* auditoría de apertura #4 y #8 en «sí» y marcador creado, por el protocolo `prompt_ordenacion_repositorio_v4.md`.

**Gatillo 4ter:** cerrado. El marcador existe y la guarda es idéntica a la plantilla (§3). No vuelve a la ruta.

**Sin cambio desde v24 (ficha completa en `50_documentacion/traspasos/archivo/traspaso_cierre_v24.md` §11.1):** P-105 (barrido de dato personal; la rama `fix/encargo-a-derivacion-y-barrido` es hoy `e965649`), P-107 (falsos negativos heredados del localizador), P-108 (DE-2), P-109 (`argumento_vacio()` inerte), P-110 (arnés fuera de CI), P-94 (entidad temática), P-106 (trámite con año implausible). Diferidos sin cambio: P-2, P-54, pipeline del Senado, P-104.

### 11.2 Evaluación de deuda técnica

*Zonas frágiles.* La publicación depende de un merge manual que nadie hizo en cuatro meses: el bot funcionó hasta el 2026-11-09, pero ningún mecanismo avisa cuando sus PR se acumulan (principio violado: validación que alerta, C.8). El localizador y el barrido siguen como en v24. La gobernanza cita estados que cambiaron fuera de sesión.
*Oportunidades.* Una alerta de PR de refresh abiertos por más de N días, o que el cierre de sesión cuente los PR del bot sin mergear, convertiría P-113 en un síntoma visible y no en un hallazgo de auditoría.

### 11.3 Auditoría de cierre (POLITICA 5.6, preguntas «Cierre»)

| # | Pregunta | Respuesta |
|---|---|---|
| 2 | ¿El pipeline corre de cero sin intervención? | **Hipótesis, verificar con:** `gh run list -R tomgc/transparencia_legislativa_chile -w refresh-semanal.yml -L 12`. La última corrida que produjo rama es la del 2026-11-09 |
| 5 | ¿Cada transformación crítica tiene check? | **Parcial**, sin cambio desde v24 (P-105) |
| 6 | ¿Outputs reproducibles e idempotentes? | No medido en esta sesión: no hubo corrida |
| 7 | ¿Decisiones metodológicas como constantes? | **Sí**, sin cambios |
| 8 | ¿Nombres sin tildes, ñ ni espacios? | **Sí en el árbol vivo**; 1 nombre con espacio, dentro de `andamios/` congelado (fuente: `git ls-tree -r`, 2026-12-23) |
| 9 | ¿Guarda de locale instalada, idéntica y vista fallar? | **Sí** en instalación e identidad (fuente: `diff -q`); la prueba de verla fallar no se repitió en esta sesión |
| 4 | ¿Estructura conforme a la política? | **No** → P-60 |

### 11.4 Compuerta de dudas (SETTINGS §2.1)

Siete dudas registradas; ninguna se cierra en sesión, porque ninguna antecede a una operación irreversible de esta sesión.

| # | `supuesto` | `predicado` | `medicion` |
|---|---|---|---|
| 1 | La falta de ramas de refresh después del 2026-11-09 es una falla del job, no un workflow deshabilitado | el workflow está `active` y sus corridas posteriores al 2026-11-09 terminan en `failure` | `gh api repos/tomgc/transparencia_legislativa_chile/actions/workflows --jq '.workflows[]|[.path,.state]'` y `gh run list -R tomgc/transparencia_legislativa_chile -w refresh-semanal.yml -L 12` |
| 2 | Pages sirve `docs/` de `main` con el corte 2026-08-20 | el corte que lee el JSON publicado es `2026-08-20` | `gh api repos/tomgc/transparencia_legislativa_chile/pages --jq .html_url`, y `curl` del JSON de `docs/data/` que declara el corte |
| 3 | El PR #33 es el PR abierto de `refresh/2026-11-09` | `gh api repos/tomgc/transparencia_legislativa_chile/pulls/33` da `state = open` y `head.ref = refresh/2026-11-09` | ese comando |
| 4 | Los 4 refs de PR cuyo sha no está en local tampoco alcanzan commits con atribución | 0 trailers en esos 4 | `git -C <raíz> fetch origin '+refs/pull/*/head:refs/remotes/pr/*'` en Claude Code y el fragmento de §13 |
| 5 | Los tres falsos negativos de P-107 siguen inalcanzables desde `capturas_crudas_de_paso()` | 0 `do.call`, 0 `(switch)(...)` y 0 `quote(switch(...))` en el cuerpo de la función en `main` | recuento en R sobre el AST de la función leída desde `main` |
| 6 | El arnés del localizador sigue en verde sobre `main` tras la reescritura y los commits fuera de sesión | `Rscript 50_verificar_localizador_p100.R` sale en 0 con 32 casos `[ok]` | correr el arnés sobre `main` al día |
| 7 | `ventana_insumos: ./20_insumos` describe todo lo que el pipeline lee | ninguna ruta de lectura de los pasos 32-39 cae fuera de `20_insumos/` | inventario en R de las rutas que los pasos abren para lectura |

No existe `50_documentacion/andamios/logs/auditorias_log.md`, así que la subsección «Auditoría de cifras» se omite (hipótesis, verificar con: `ls 50_documentacion/andamios/logs/auditorias_log.md`).

### 11.5 Ruta sugerida para la próxima sesión

| Prioridad | Qué | Panel | Criterio de éxito |
|---|---|---|---|
| 1 | **P-113:** diagnosticar el refresh detenido, producir un corte fresco y publicarlo; cerrar los PR superados | No (operación con verificación por hash y corte) | `CORTE_FECHA` de `main` y de Pages = corte más reciente; causa de la detención escrita |
| 2 | **Encargo E reducido:** P-111 reformulado, P-103 contra v57/v20, P-112 y P-60 | No | los criterios de §11.1 |
| 3 | **P-114:** decisión del titular sobre los refs de PR | No | decisión registrada |
| 4 | Encargo C (P-105) en sesión aparte | Sí, obligatorio | el de v24 |

**Por qué este orden:** P-113 es lo único que afecta lo publicado y es probable bug activo (criterio 1 de §1.2.4); el encargo E es deuda documental que ya no bloquea el clon fresco; P-114 pide una decisión y no trabajo. **Conviene diferir:** C y D, que exigen panel y no van juntos; F en sesión propia.

## 12. Instrucciones específicas para la próxima sesión

Heredadas de v24 (con su vigencia actualizada):

- ⚠️ **NO** afirmar la versión de un documento normativo sin transcribir su línea de encabezado leída en el turno (SETTINGS §2.1, regla de forma). Ocurrió en v24 y sobrevivió doce turnos.
- ⚠️ **NO** dar por vigente ninguna cifra de este traspaso: `CORTE_FECHA`, hashes, conteos de `20_insumos/`, estado de PR y cobertura se remiden.
- ⚠️ **NO** agrupar pendientes por afinidad temática: el criterio es cómo se verifica cada uno (A115).
- ⚠️ **NO** cerrar un falso positivo de una guarda sin medir antes si el código que audita puede producirlo (Bug 6 de v24).
- ⚠️ **NO** medir equivalencia de código con `deparse()`: no ve comentarios (A111).
- ⚠️ **NO** afirmar que un conjunto de defectos comparte causa sin medirlo (A113).
- ⚠️ **NO** usar `gh pr list` para el estado de un PR: endpoint propio (`gh api .../pulls/<N>`).
- ⚠️ **NO** hacer `checkout` cruzando un commit que versiona o desversiona un path sin verificar si hay copia local ignorada ahí (A109).
- ✅ **ANTES** de creerle un cero a un arnés de detección, calibrarlo con señuelos sintéticos y uno inyectado en el dato real, y declarar el volumen barrido en el mismo bloque (A106, A108).
- ✅ **ANTES** de aceptar un veredicto de panel, verificar que el panelista superó su control negativo.
- ✅ **ANTES** de mergear un PR, medir qué más arrastra su rama.
- ✅ **ANTES** de restaurar un normativo compartido, identificar el canónico por md5 mayoritario en la cartera (A110).
- 🔒 `fix/encargo-a-derivacion-y-barrido` queda en `e965649` (era `ff71730` antes de la reescritura): no se rebasea, no se borra, es el insumo del encargo C.
- 🔒 `sellar()`, `leer_sellado()` y `validar_corte()` no se tocan.
- 🔒 `10_utils/10_utils.R` no adquiere dependencias de paquetes.
- 🔒 `DIRECTORIOS_CRUDO` es declaración única: ampliarla amplía lo que el bot versiona.
- 🔒 `20_insumos/territorio/` no lo commitea el bot (D5).
- 🔒 Los intermedios no se versionan (D24).
- 🔒 `main` no recibe escrituras automáticas ni push directo del bot.
- 🔒 Ninguna captura cruda ya escrita se modifica ni se borra.
- 🔒 `sin_registro` no se imputa, ni en el dato ni en la presentación.
- 🔒 R es el único lenguaje, en todo contexto.
- 🔒 `git` siempre con `-C <ruta absoluta>`, `gh` siempre con `-R tomgc/...` salvo `gh api`, `git add` siempre con ruta acotada.

Nuevas de v25:

- ⚠️ **NO** citar hashes del traspaso v24 ni de su backlog sin pasarlos por la tabla de equivalencias de §4.4: la historia fue reescrita el 2026-11-04 (A117).
- ⚠️ **NO** pedir al titular que actualice la knowledge base del Project: no es fuente desde SETTINGS v52 (A120).
- ⚠️ **NO** correr `git fetch`, `pull` ni nada que escriba en `.git` desde una carpeta montada; la sesión lee con `GIT_OPTIONAL_LOCKS=0` (A118).
- ✅ **ANTES** de mergear cualquier PR de refresh, medir su `merge-base` con `main`, las rutas fuera de datos y `20_insumos/territorio/` (fragmento de §13).
- ✅ **ANTES** de dar por cumplida una tarea de quitar atribución, medir los `refs/pull/*/head` del remoto (A119).
- ✅ **ANTES** del primer acto de un turno cuya fecha cambió respecto del anterior, remedir candado, ancestro del último hash citado y normativos del kit (A116).

## 13. Fragmentos de código de referencia

Patrón nuevo: **medición en solo lectura desde una carpeta montada**, y comprobación de atribución alcanzable desde los refs de PR. Se corre en la estación (bash), con la raíz del repositorio como variable.

```bash
# raiz del repositorio en la estacion; GIT_OPTIONAL_LOCKS=0 evita escribir en .git
RAIZ="$HOME/Projects/transparencia_legislativa_chile"
g(){ GIT_OPTIONAL_LOCKS=0 git -C "$RAIZ" "$@"; }

# 1. que trae una rama de refresh antes de mergearla
r=origin/refresh/2026-11-09; mb=$(g merge-base "$r" origin/main)
g rev-list --left-right --count "$r"...origin/main             # adelante / atras
g diff --name-only "$mb" "$r" | grep -vE '^(20_insumos/(camara|senado)|40_salidas/json|docs/data)/'  # esperado: solo 10_utils/10_configuracion.R
g diff --name-only "$mb" "$r" | grep -c '^20_insumos/territorio/'  # esperado: 0

# 2. refs de PR del remoto que todavia alcanzan commits con atribucion
git -C "$RAIZ" ls-remote origin 'refs/pull/*/head' | while read sha ref; do
  g cat-file -e "$sha^{commit}" 2>/dev/null || { echo "$ref sin objeto local"; continue; }
  n=$(g log "$sha" --format=%B | grep -ci 'co-authored-by'); [ "$n" -gt 0 ] && echo "$ref $n"
done
```

Los patrones estables del proyecto viven en `CLAUDE.md`.

## 14. Síntesis para la apertura

- **Dónde quedó:** la sesión 25 fue de diagnóstico y no tocó código. `main` está limpio en `c4fa0b9`, pero publica el corte 2026-08-20, y el refresh no produce ramas desde el 2026-11-09. La historia fue reescrita sin atribución, aunque 18 de 33 refs de PR en GitHub todavía alcanzan commits con atribución.
- **Foco propuesto:** P-113, diagnosticar el refresh detenido, publicar un corte fresco y cerrar los PR superados. Criterio de éxito: `CORTE_FECHA` de `main` y el corte servido por Pages iguales al más reciente, con la causa de la detención escrita y su evidencia.
- **Acciones al abrir:** (1) `/apertura` en Claude Code, que sincroniza `activa/` con el kit (POLITICA 6.9, SETTINGS 57); (2) leer este traspaso del disco; (3) medir las dudas 1 a 3 de §11.4 con `gh` en la estación antes de proponer la ruta.
- **Contingencias:** si `gh run list` muestra corridas fallidas después del 2026-11-09, entonces el foco es la falla, diagnosticada por frontera, antes de cualquier merge. Si el workflow está deshabilitado, entonces habilitarlo es decisión del titular y se pide en una línea. Si `refresh/2026-11-09` ya no es la rama más reciente, entonces se mide la más reciente con el fragmento de §13 y no se mergea ninguna más antigua.
- **Insumos de la próxima sesión:**
  1. *Normativos* (no se adjuntan; se leen de `gobernanza/` del kit o de `activa/`): `POLITICA_PROYECTO.md` (`> **Versión 6.9 — vigente.** Documento maestro único de arquitectura y` en el kit; la copia de `activa/` dirá eso después del `/apertura`), `SETTINGS_Y_PROMPTS_OPERACIONALES.md` (`> **Versión 57.** Emitida con el protocolo de encargos v1.18 por el encargo`).
  2. *Opcionales:* `CLAUDE.md` si la sesión corre en Claude Code; `encargos_autonomos/encargo_autonomo_claude_code_v1.md` del kit si se redacta un encargo.
  3. *Específicos:* `traspaso_cierre_v25.md` (del disco con la carpeta conectada; si no, adjunto). El traspaso v24 queda en `traspasos/archivo/` para las fichas que §11.1 remite.
- **Nota final obligatoria:** si algún archivo listado cambió entre sesiones, adjuntar la versión más actualizada al abrir y avisarlo debajo del mensaje de apertura.

## 15. Errores del asistente

**Error 1**

| Campo | Contenido |
|---|---|
| `momento` | Acuse de recibo, «Insumos verificados» (2026-09-17) |
| `disparador` | asistente lo señaló espontáneamente (2026-09-23) |
| `que_paso` | Comunicó los conteos del traspaso v24 con «lectura del adjunto» como fuente, y uno era falso: 13 pendientes donde §11.1 tiene 12 fichas |
| `regla_violada` | userPreferences, marcador de fuente, tipo 3: las cifras solo admiten recuento programático del mismo turno |
| `causa_raiz` | Contó leyendo y le dio a una lectura la forma del marcador, que la hace parecer medida |
| `salvaguarda_presente` | userPreferences, SETTINGS §1.2.6, POLITICA 0.6 |
| `patron` | PAT-01, recuento de secciones de un traspaso |
| `gatillo_observable` | `cifras-datos`: el marcador de la cifra cita una lectura y no un comando |
| `intentos_previos` | 0 |
| `costo` | 1 cifra falsa en el acuse |

**Error 2**

| Campo | Contenido |
|---|---|
| `momento` | Fase A y «Delta comprendido» del acuse (2026-09-17) |
| `disparador` | usuario lo señaló sin nombrarlo error («revisa nuevamente», 2026-09-23) |
| `que_paso` | No remidió `CORTE_FECHA` ni las ramas y PR del bot, y afirmó qué PR «entraron a producción» sin medirlo (omitiendo #21) |
| `regla_violada` | traspaso v24 §12, ⚠️ «CORTE_FECHA, estado de PR se remiden»; userPreferences, marcador, tipo 2 |
| `causa_raiz` | Reprodujo la ⚠️ literal en el acuse, pero la Fase A midió solo lo que la ruta heredada ya proponía |
| `salvaguarda_presente` | traspaso v24, userPreferences |
| `patron` | PAT-07, ⚠️ reproducida y no ejecutada |
| `gatillo_observable` | `restriccion-no-propagada`: el acuse dice «CORTE_FECHA se remide» y ningún comando del turno lo lee |
| `intentos_previos` | 0 |
| `costo` | 1 ruta propuesta sin el estado de producción; 1 turno de revisión pedido por el titular |

**Error 3**

| Campo | Contenido |
|---|---|
| `momento` | Acuse, tabla de correcciones, P-112 (2026-09-17) |
| `disparador` | asistente lo señaló espontáneamente (2026-09-23) |
| `que_paso` | Afirmó cómo actúa el ejecutor con `diferido` y que la divergencia de redacción no existía, sin leer el instrumento de cierre |
| `regla_violada` | userPreferences, marcador, tipo 1 (contenido de un archivo no leído) |
| `causa_raiz` | Dedujo el comportamiento desde la advertencia R11 del eco, no desde el archivo |
| `salvaguarda_presente` | userPreferences, SETTINGS |
| `patron` | PAT-01, contenido del instrumento de cierre |
| `gatillo_observable` | `afirmar-sin-leer`: el instrumento no se había abierto en la sesión |
| `intentos_previos` | 0 |
| `costo` | 1 reformulación de P-112 parcialmente falsa en la ruta |

**Error 4**

| Campo | Contenido |
|---|---|
| `momento` | Auditoría de apertura #4 (2026-09-17) |
| `disparador` | asistente lo señaló espontáneamente (2026-09-23) |
| `que_paso` | Marcó como deuda el hueco `31_` de `30_procesamiento/`, un salto interno que POLITICA 1.2 punto 1 permite |
| `regla_violada` | SETTINGS §1.2.6, la política es contrato (se le atribuyó una exigencia que no tiene) |
| `causa_raiz` | No cotejó la cláusula de numeración en el turno |
| `salvaguarda_presente` | POLITICA, SETTINGS |
| `patron` | PAT-01, regla de numeración |
| `gatillo_observable` | `afirmar-sin-leer`: POLITICA 1.2 no se citó |
| `intentos_previos` | 0 |
| `costo` | ninguno |

**Error 5**

| Campo | Contenido |
|---|---|
| `momento` | Revisión de la ruta (2026-09-23), `git fetch` desde la VM |
| `disparador` | asistente lo señaló espontáneamente |
| `que_paso` | Corrió `git fetch` sobre una carpeta montada sin permiso de borrado, y quedaron `maintenance.lock` y un `.keep` en el `.git` del titular |
| `regla_violada` | SETTINGS §1.2.6, «Ningún comando asume el entorno» |
| `causa_raiz` | Trató la carpeta montada como un clon normal; la restricción de borrado estaba en la descripción de la herramienta |
| `salvaguarda_presente` | SETTINGS, descripción de la herramienta |
| `patron` | PAT-03, carpeta montada sin `unlink` |
| `gatillo_observable` | `comando-entorno`: operación git que crea y borra locks donde no se puede borrar |
| `intentos_previos` | 0 |
| `costo` | 2 archivos residuales en `.git`, retirados con un permiso de borrado (§4.2) |

**Error 6**

| Campo | Contenido |
|---|---|
| `momento` | Ruta propuesta (2026-09-17), títulos propios |
| `disparador` | asistente lo señaló espontáneamente |
| `que_paso` | Usó rayas en títulos propios («Encargo E — …») |
| `regla_violada` | userPreferences, Language: nunca rayas |
| `causa_raiz` | Copió el patrón del título de la plantilla del acuse a los títulos propios |
| `salvaguarda_presente` | userPreferences |
| `patron` | PAT-06, forma del output |
| `gatillo_observable` | `otro`: hay «—» fuera de la línea `Recomendación` |
| `intentos_previos` | 0 |
| `costo` | ninguno |

**Error 7**

| Campo | Contenido |
|---|---|
| `momento` | Turno de reanudación (2026-12-23), propuesta de cierre |
| `disparador` | asistente lo señaló espontáneamente, al leer SETTINGS v57 para el paquete |
| `que_paso` | Recomendó como primer paso actualizar la knowledge base desde el kit, cuando SETTINGS v52 en adelante declara que la knowledge base no es fuente |
| `regla_violada` | SETTINGS v57, encabezado, «Orden de lectura» y tabla «Dónde vive cada normativo» |
| `causa_raiz` | Leyó solo la línea de encabezado del kit para comparar versiones y propuso sobre el protocolo que conocía (v38), no sobre el vigente |
| `salvaguarda_presente` | SETTINGS |
| `patron` | PAT-01, protocolo vigente leído solo por su encabezado |
| `gatillo_observable` | `afirmar-sin-leer`: la versión leída (57) difiere de la usada en la sesión (38) y su cuerpo no se abrió antes de proponer |
| `intentos_previos` | 0 |
| `costo` | 1 acción al abrir que el protocolo ya no admite, corregida antes de que el titular la ejecute |

**Error 8**

| Campo | Contenido |
|---|---|
| `momento` | Turno de reanudación (2026-12-23) |
| `disparador` | asistente lo señaló espontáneamente |
| `que_paso` | Afirmó que el protocolo de encargos v1.18 «reemplaza a» `encargo_autonomo_claude_code_v1.md`; el archivo existe con ese nombre, en `encargos_autonomos/` del kit |
| `regla_violada` | userPreferences, marcador, tipo 1 |
| `causa_raiz` | Infirió el reemplazo de que el archivo no estaba en `prompts/`, sin buscar en el resto del kit |
| `salvaguarda_presente` | userPreferences, SETTINGS |
| `patron` | PAT-01, ausencia en una carpeta leída como ausencia en el kit |
| `gatillo_observable` | `afirmar-sin-leer`: se afirmó el destino de un archivo con un solo `ls` de una carpeta |
| `intentos_previos` | 0 |
| `costo` | 1 instrucción falsa en la propuesta de cierre |

**Error 9**

| Campo | Contenido |
|---|---|
| `momento` | Turno de cierre interrumpido por un mensaje del titular (2026-12-23) |
| `disparador` | usuario lo señaló sin nombrarlo error («que paso?») |
| `que_paso` | Tras la interrupción respondió sin contenido, abandonando el cierre en curso en vez de retomarlo |
| `regla_violada` | SETTINGS §1.2.6, «El turno termina proponiendo» |
| `causa_raiz` | Trató el mensaje intercalado como si cerrara la tarea, no como una instrucción para continuarla |
| `salvaguarda_presente` | SETTINGS |
| `patron` | PAT-04, iniciativa cedida tras una interrupción |
| `gatillo_observable` | `otro`: un turno termina sin propuesta ni compuerta con una tarea aprobada en curso |
| `intentos_previos` | 0 |
| `costo` | 1 turno del titular |

**Error 10**

| Campo | Contenido |
|---|---|
| `momento` | Turno de reanudación (2026-12-23) |
| `disparador` | asistente lo señaló espontáneamente |
| `que_paso` | Comunicó «19 versiones de SETTINGS detrás» y «los seis errores» por aritmética y conteo manual |
| `regla_violada` | userPreferences, marcador, tipo 3 |
| `causa_raiz` | Restó dos números de encabezado leídos y contó filas de vista, sin comando |
| `salvaguarda_presente` | userPreferences, SETTINGS |
| `patron` | PAT-01, cifra por aritmética manual |
| `gatillo_observable` | `cifras-datos`: cifra comunicada sin comando que la produzca en el turno |
| `intentos_previos` | 0 |
| `costo` | ninguno |

### Fricciones (SETTINGS §2.2.17)

friccion: el titular tuvo que pedir dos veces «revisa nuevamente» para que la ruta y el estado se remidieran → revisar una ruta pasa a incluir remedir repositorio y kit antes de confirmarla.

friccion: un turno interrumpido terminó en una respuesta vacía y el titular preguntó «que paso?» → ante una interrupción, el turno siguiente retoma la tarea en curso y lo declara en una línea.

## 16. Fuera del repositorio

| qué | dónde quedó | por qué no hace falta, o cómo se vuelve a obtener |
|---|---|---|
| Copias de `POLITICA_PROYECTO.md` (`Versión 5.8`), `SETTINGS_Y_PROMPTS_OPERACIONALES.md` (`Versión 38.`) y `encargo_autonomo_claude_code_v1.md` (v1.6) | knowledge base del Project «Transparencia legislativa» | no hace falta: desde SETTINGS v52 la knowledge base no es fuente y una copia ahí no se lee; los vigentes están en `gobernanza/` y `encargos_autonomos/` del kit |
| Historial del chat de la sesión 25 (acuse, rutas, tablas de medición) | conversación de Cowork | no hace falta: lo necesario está en este traspaso (§4, §7, §11 y §15) |
| Notas de la memoria del Project con estado anterior a la sesión (protocolo v8, SETTINGS v34, `main` en `ff71730`) | memoria del Project en claude.ai | no hace falta: no es fuente; el estado vigente está en este traspaso y en `ESTADO.md` |

La sesión no escribió en la knowledge base ni en la memoria. El titular reemplazó la copia de SETTINGS en la knowledge base el 2026-09-23 a pedido de la sesión.
