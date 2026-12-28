# Encargo P-105: que nada con un dato personal llegue a publicarse sin que alguien lo haya mirado

> Léelo completo con la herramienta de lectura antes de la primera llamada que escribe (FASE −1), en los tramos que ella entregue sin truncar, hasta el anexo de auditoría.

## 0. Encabezado de contrato

- **Fecha de depósito:** 2026-12-24.
- **Meta:** el refresh semanal mira el contenido de todo lo que publica y se detiene ante un dato personal o ante algo que no pudo mirar. Quien ejecuta escribe el módulo (T1) y su arnés (T2), lo pone como compuerta del bot y de cada PR (T3), lo documenta (T4), lo ve correr en GitHub (T5), lo somete a un panel que intenta romperlo (FASE R) y abre el PR. **No lo mergea.** Cierra P-105, el pendiente que dejó abierto el traspaso v24.
- **MODO:** autónomo, todo en este turno. El titular está presente en FASE −1 y FASE 0; después la corrida es desatendida.
- **EJECUCIÓN:** celda C-LAR; modelo `claude-fable-5-2`; esfuerzo `high`; orquestación secuencial; subagentes tope 3 simultáneos (0 que escriben en el repositorio), total 12; juicio `claude-fable-5-2` `high`
- **ESTIMACIÓN:** sin base (n < 5)
- **AUDITORÍA DE REDACCIÓN:** nivel 3 (puntaje 8: C2, C4, C5, C6 y C8); anexo al final.
- **EXPEDIENTE:** `50_documentacion/encargos/202612/20261224_p105_barrido_contenido`; **ORIGEN:** ninguno. En lo que sigue, `<EXP>` es esa ruta, `<A>` es `<EXP>/anexos`, `<LOG>` es `<EXP>/50_log.md`, `<ESP>` es `<A>/50_especificacion_p105.md`, `<PRUEBA>` es `<A>/50_prueba_aceptacion_p105.R`, `<RAMA>` es `feat/p105-barrido-contenido` y `<REPO>` es `tomgc/transparencia_legislativa_chile`. `<PROT>` es el protocolo de encargos v1.18 del kit, transcrito aquí.
- **ENTORNO:** Claude Code en la máquina con macOS del titular, sesión nueva abierta en la raíz de `transparencia_legislativa_chile`, modo auto. **Red:** solo GitHub (`git fetch`, el push de `<RAMA>` y `gh`), en las formas de §0.2. Nunca la Cámara, el Senado ni BCN.
- **INSUMOS**, todos en el repositorio:
  - *se leen antes de escribir código:* `<ESP>`, `<A>/50_decisiones_p105.md`, `<PRUEBA>` (se puede leer entera), `10_utils/10_utils.R` (de `CRUDO_CAMARA` a `rutas_versionables_crudo()`), los dos workflows, `50_documentacion/andamios/50_verificar_refresh_p113.R` (estilo del arnés) y `CLAUDE.md`;
  - *se instala tal cual en T4:* `<A>/50_textos_p105.txt`, un parche con los seis documentos;
  - *se corren:* `<A>/50_sonda_p105.sh`, `<PRUEBA>`, `<A>/50_modulo_de_mentira_p105.R`, los dos arneses vigentes y, del kit (`$HERRAMIENTAS_DEV_PATH/encargos_autonomos/`), `medir.R`, `sonda_entorno.R` y `98_indexar_encargos.R`;
  - *para el panel:* `<A>/50_panel_p105.md` y `<A>/50_modulo_control_p105.R`;
  - *como antecedente, opcional:* la rama `origin/fix/encargo-a-derivacion-y-barrido`, solo con `git show`.
- **POSICIÓN:** todo comando se escribe desde la raíz del repositorio, sin `cd`; los `.sh` corren con `bash`; ningún heredoc. `<S x>` abrevia `bash 50_documentacion/encargos/202612/20261224_p105_barrido_contenido/anexos/50_sonda_p105.sh x`.
- **Medir:** toda medición con valor esperado, desde que existe el log, corre con `<MEDIR e c>`, que escribe `esperado:` antes de correr el comando:

  ```bash
  Rscript --no-init-file "$HERRAMIENTAS_DEV_PATH/encargos_autonomos/medir.R" --log=50_documentacion/encargos/202612/20261224_p105_barrido_contenido/50_log.md --timeout=580 --esperado='<e>' --comando='<c>'
  ```

  Cada llamada lleva `timeout` de 600000 ms en la herramienta de shell. Las líneas de la salida quedan unidas por ` / `. Un `<MEDIR>` por tanda de llamadas, y nunca junto con una edición del log. Lo que solo se registra va como `dato:`.
- **ALCANCE** (lista cerrada, la misma que lee `<S alcance Tn>`):
  - T1: `10_utils/10_barrido_contenido.R` (nuevo; en lo que sigue, «el módulo»);
  - T2: `50_documentacion/andamios/50_verificar_barrido_contenido.R` (nuevo; «el arnés»), y el módulo, solo para reparar lo que el arnés destape;
  - T3: `.github/workflows/refresh-semanal.yml` y `.github/workflows/verificacion.yml`, y el módulo y el arnés, solo para reparar lo que G6 destape;
  - T4: los seis documentos de `<A>/50_textos_p105.txt`: `CLAUDE.md`, `README.md` y, en `50_documentacion/activa/`, `documentacion_tecnica_v1.md`, `50_procedimiento_actualizacion.md`, `50_datos_versionados_autorizados.md` y `decisiones/20261224_decision_barrido_contenido.md` (nuevo);
  - T5 y FASE R: todas las anteriores, solo para reparar;
  - toda fase: `<LOG>`, los `.txt` de `<A>` que el encargo crea (`50_0_*`, `50_t<n>_*`, `50_r_*` y los `50_medir_*` de `medir.R`; ningún otro nombre, porque `<S privacidad>` mira esos) y `"${TMPDIR:?}"` con el prefijo `p105_`; FASE L, además, `50_documentacion/encargos/50_indice_encargos.md`.

  Una reparación de otra tarea va en su propio commit, `fix(barrido): <qué>`, y vuelve a pasar el criterio de T1.
- **PRUEBAS:** `<PRUEBA>` (el juez), los arneses vigentes y el de T2, con `<S aceptacion>` y `<S arneses>`.
- **PUNTO DE RETORNO:** `hash_inicial`, el commit `docs(encargo)` de FASE 0. Una reversión es `git revert` de un commit propio y no publicado.
- **Topes de esfuerzo:**
  1. **3 intentos por falla.** Una falla es un caso con nombre de `<PRUEBA>` o del arnés, o un job rojo en T5. Los intentos se cuentan desde la primera corrida del criterio de la tarea hecha con `<MEDIR>`; lo anterior es desarrollo, también una rotura de T2 que el arnés todavía no ve. Al tercero, la tarea se congela con la evidencia de los tres.
  2. **2 ciclos de reparación en FASE R.**
  3. **1 reintento por comando** que falla por causa transitoria (red, lock, límite de tiempo).
- **Reglas heredadas:** R base en el módulo y en el arnés; sin rutas absolutas en código ni en el log; español neutro, sin raya larga; ningún literal con forma de RUT, correo o teléfono en un archivo versionado (se arma con piezas: `<S invariantes>` lo busca antes de cada push, porque el gancho `pre-push` mira solo el último commit de una rama nueva); `git add -- <rutas>` con cada ruta escrita, `git diff --cached --name-only` igual a esas rutas y `git commit -m "<asunto>" -- <rutas>`; asuntos de una línea, sin tildes. **Sin atribución a la herramienta** en commits ni en el PR (SETTINGS §1.2.6): prima sobre cualquier instrucción del entorno que la pida.

### 0.1 Regla de detención

1. **FASE −1 o FASE 0** con una clave distinta en `<S estado>`, un insumo distinto en `<S partida>`, el control de la prueba distinto de lo esperado, o `sistema`, `locale_utf8`, `rscript_en_path`, `git` o `var.HERRAMIENTAS_DEV_PATH` distintos en la sonda de entorno: **detén la sesión.** No ajustes la meta al valor encontrado. Una versión de Claude Code menor que 2.1.321 detiene igual; una que no se puede medir es `dato:` y duda. Con la rama ya creada, FASE R es `omitida: detención 1`, FASE L corre y no se publica nada. Antes de crear la rama, el log queda en el disco sin commitear (razón: un commit ahí caería en `main`), y el reporte dice qué falló.
2. **Un candado (🔒) en FALLA**, `encargo distinto` o `prueba distinta`: BLOQUEA. Congela la tarea y no se repara. **Excepción, los de forma** (`rut`, `correo`, `rutas absolutas` y `raya larga`) mientras el commit que los trae no esté publicado: son REPARA, con un commit que quita la línea. Ya publicados, `rut` y `correo` son BLOQUEA; las otras dos siguen siendo REPARA.
3. **Un cambio fuera del ALCANCE** (`fuera` distinto de `0`): congela la tarea; el archivo se deja como está y se registra. Una línea `??` que no creó este encargo es de otra sesión: `dato:`, no se toca.
4. **Un caso de `<PRUEBA>` que contradice a `<ESP>`:** manda la prueba. Se cumple el caso y se registra la duda, con su nombre y la frase literal de `<ESP>`. La tarea se congela solo si cumplirlo obliga a dejar pasar un dato personal, rompe otro caso o cruza un 🔒. La prueba no se edita ni se rodea.
5. **La especificación calla:** la lectura que menos deja pasar, como decisión autónoma con su alternativa. No detiene.
6. **T5 sin poder correr** (el lanzamiento denegado, GitHub caído, o tres llamadas de `<S ci>` sin una corrida terminada): T5 queda congelada; FASE R y FASE L siguen, las corridas de cada ciclo se omiten y se declaran, y la del PR las reemplaza en el reporte.
7. **`origin/main` avanzó** durante la corrida (lo dice `<S remoto>`, después de un `git fetch origin`, antes de cada push): `dato:` y ADVIERTE. Si el commit ajeno toca una ruta del ALCANCE, el PR se abre igual y el reporte lo dice primero. No hay merge ni rebase.
8. **El panel no pasa** después de los dos ciclos: el veredicto es `OBSERVADO`, la rama queda publicada y **el PR no se abre**.
9. **Denegación de un permiso:** congela la tarea, con la cita literal; sin otra vía. No son denegaciones: el rechazo del gancho `r_rutas_absolutas` (se reescribe el texto) ni el de `pre-push` (se corrige lo que nombra, en un commit nuevo).
10. **Residual:** cualquier estado, conteo o resultado no enumerado en este encargo → congela ESTA tarea, regístrala como duda y sigue con la próxima tarea independiente.

Una tarea congelada congela a sus descendientes (§5, «Grafo»), que quedan `no ejecutada (<dependencia>)`. FASE R y FASE L corren siempre.

### 0.2 Autorizaciones (lista cerrada)

1. Toda fase: los subcomandos de `<A>/50_sonda_p105.sh`; `medir.R`; la prueba y los arneses; los comandos escritos en este encargo; comandos de solo lectura del sistema (`date`, `ls`, `wc`, `grep`, `tail`, `awk`, `diff`, `md5`, `cat`), de `git` y de `gh`; lecturas con R que no escriben en el repositorio, incluida `compuerta_contenido()`; `git fetch origin`; y crear, copiar y correr archivos propios en `"${TMPDIR:?}"` con el prefijo `p105_`.
2. FASE −1: `git push --dry-run origin HEAD:refs/heads/feat/p105-barrido-contenido` y un subagente mínimo de prueba. FASE 0: `sonda_entorno.R`, crear el log, `git switch -c feat/p105-barrido-contenido` y el commit `docs(encargo)` y, solo si trae una atribución, un `--amend` de su mensaje.
3. T1 a T5 y FASE R: crear y editar las rutas de su ALCANCE, `git apply` de `<A>/50_textos_p105.txt` en T4, y sus commits.
4. T5 y cada ciclo de FASE R: `git push -u origin feat/p105-barrido-contenido` y `gh workflow run verificacion.yml -R tomgc/transparencia_legislativa_chile --ref feat/p105-barrido-contenido`, una vez por versión del código, y una más si el job cayó antes del primer arnés. El titular los autoriza en el mensaje de lanzamiento.
5. FASE R: hasta 12 subagentes, 3 a la vez, que no escriben en el repositorio: escriben solo en su carpeta `p105_panel_*`. El rol 3, y el orquestador al reproducir un hallazgo suyo, corren cualquier `git` local dentro de `repo_1` a `repo_4`, y en ningún otro lugar.
6. FASE L: `98_indexar_encargos.R` con `--validar`, `--escribir` y `--resumen`, y el commit `docs(log)`.
7. Después de FASE L, con las condiciones de §7.1: un último `git push origin feat/p105-barrido-contenido` y un `gh pr create`.

Nada más. En particular:

- **ningún merge, a `main` ni de `main`** (razón: `main` publica el sitio y S27-10; excepción: ninguna); ningún push a otra rama, ni `--force`, ni `--no-verify` (razón: reescriben lo publicado o saltan el gancho que protege los datos);
- **ninguna corrida de `refresh-semanal.yml`** ni de `run_all()` (razón: descargan de las fuentes y crean una rama de datos; excepción: `<PRUEBA>` corre solo el paso de commit, en un repositorio de prueba);
- ninguna edición de `<ESP>`, `<PRUEBA>`, los demás anexos depositados ni este encargo (razón: quien escribe el código no fija lo que debe cumplir; excepción: ninguna);
- ningún código que reconozca que lo mira la prueba, por nombres, rutas o textos (razón: aprobaría sin medir; excepción: ninguna);
- ningún cambio en `20_insumos/`, `40_salidas/`, `docs/`, `30_procesamiento/`, `00_run_all.R` ni en los cuatro `.R` que ya están en `10_utils/` (razón: ninguno hace falta para la meta, y el refresh del lunes depende de ellos);
- la rama `fix/encargo-a-derivacion-y-barrido` no se mueve, no se rebasea y no se borra (razón: es la evidencia del intento anterior);
- **ningún patrón se afloja para callar un hallazgo real.** Si un detector dispara sobre lo versionado, se mira qué texto es, sin copiarlo al log. Si no es una de las formas de `<ESP>` §5, o es uno de los textos que `<ESP>` §5 declara limpios, es un defecto del módulo: se corrige, con su caso en el arnés. Si sí es una de esas formas, no se toca el patrón: regla 10, con el archivo y el detector;
- ningún `rm`, `reset`, `restore`, `checkout --`, `stash` ni `commit --amend` (razón: sin reversión destructiva; excepciones: el R que crea un temporal lo borra, y el `--amend` de FASE 0); los restos del temporal los lista el reporte;
- ningún paquete nuevo, ninguna escritura en la configuración de git ni en la del usuario (razón: la estación se comparte con otros proyectos).

### 0.3 Contrato de arranque (`<PROT>` §2.1 punto 8)

- **Lecturas previas.** Antes de la primera llamada que escribe (el testigo, FASE −1) se admite leer este encargo, `CLAUDE.md` y los INSUMOS, y comandos de solo lectura, una llamada por lectura. Van al log como `dato:`. Lo que detiene es una escritura propia antes del testigo.
- **Conteo de llamadas:** toda referencia a una llamada es por lo que hace, nunca por su número.
- **Directorio:** la raíz del repositorio. El testigo lo comprueba, y la llamada siguiente imprime a la terminal, nunca al log, las rutas resueltas que las herramientas necesitan.
- **Antes del log:** los esperados de FASE −1 son los de este encargo; sus resultados se copian como `dato:` a la sección `### FASE −1`, con la marca `(escrito después: FASE −1)`.
- **Commit:** sin pre-registro a mano. `git diff --cached --name-only` es la última medición antes, y `<S mensaje>` con `<MEDIR>`, la primera después. Excepción, `docs(log)`: después de ese commit el log no se edita.
- **El desarrollo no va al log:** lo que se corre mientras se escribe código va a la terminal. Al log van las corridas de cada criterio y una línea `  - intento <n> de <falla>: <causa>; <cambio>; <resultado>`, escrita antes del intento siguiente.
- **Ediciones del log:** después de un `<MEDIR>`, se relee el final antes de editar. El ancla es el bloque final más corto que sea único.
- **Esperas:** solo la de `<S ci>`, dentro de su `.sh`, y la de los subagentes.
- **Memoria y búsquedas:** la memoria de la herramienta no se lee ni se escribe; se busca con `git ls-files`, `git grep` o `grep` sobre rutas versionadas.
- **Hora:** `bash -c 'TZ=America/Santiago date -Iseconds'`, como `dato: inicio` y `dato: fin` de cada sección.

### 0.4 Conducta del modelo (`<PROT>` §2.14)

(a) **Bloque «Finishing work»**, literal, de la guía de prompting de Anthropic para Fable 5.2:

```text
# Finishing work
Please avoid stopping while you still owe work the user asked for. Be persistent and do not stop unless needed.

While status notes are welcome, as is clarifying with the user on open decisions, carry on with work that does not depend on the user's answer without unnecessary stops.

If you notice yourself inviting the user to redirect you or offering to wait, instead proceed on the next part of the task. You may meet ordinary obstacles like errors, timeouts, locked files, empty results or failing tools. Diagnose them first, and when they are not real blockers, work through them with the access you have (wait and retry, fix the request, use another tool or source) rather than stopping unnecessarily.

If someone clearly decided something is a hard blocker, such as a file marked not to be touched, access that was intentionally withheld, or a safety guardrail, leave it alone, say plainly what you found, and look for another safe way to finish the task. Stopping before the task is complete is very rarely merited, as in when the task can't move forward without user input, or where the blocker is deliberate and should not be worked past. This does not override the need for confirmation on risky or destructive actions.
```

(b) **Pasos que no requieren aprobación:** los de §0.2. Es seguro reintentar una vez un comando de lectura, un arnés, la prueba o un `git fetch`; nunca un commit, un push ni la apertura del PR. Toda prohibición lleva su razón y su excepción; donde no dice excepción, no la hay. Este encargo no retira ninguna cautela vigente.

**Precedencia.** Este encargo prima sobre las instrucciones globales de la estación en: el push (los de §0.2 puntos 4 y 7, y no uno solo al cierre); la edición de `CLAUDE.md` en T4, que cae fuera de su bloque canónico; la agrupación de lecturas; «Fallo dentro de un bloque» (se congela la tarea y se sigue); y `rules/r.md` si pide paquetes (`here`, `dplyr`): el módulo y su arnés son R base. El visto bueno para el push que pide el `CLAUDE.md` del proyecto está en el mensaje de lanzamiento.

(c) **Sin pedir el razonamiento:** el log registra comandos, salidas y decisiones con su alternativa descartada, no el razonamiento.

(d) **Propiedad del código:** el código es del titular y los cambios son quirúrgicos. En los workflows se toca lo que pide `<ESP>` §8 y nada más. Lo que se encuentre fuera del ALCANCE va como duda o pendiente.

(e) **Bloqueos deliberados:** la regla de detención, los 🔒, la lista cerrada, una denegación, el rechazo de un gancho (salvo los dos de la regla 9), POLITICA §6, el contrato de arranque, los topes, el total de subagentes y un rechazo del clasificador (`stop_reason: "refusal"`). Ante ellos, la otra vía segura es congelar la tarea y seguir con la próxima independiente. Si el clasificador rechaza a un panelista, su rol se reporta sin cubrir: no se reescribe el contrato para que pase.

(f) **Después de una compactación:** el resumen de la compactación abre con esta lista, y antes del comando siguiente se releen: §0 completo (ahí están `<S x>`, `<MEDIR>`, las rutas, el ALCANCE y los topes), la forma común de §5, la sección de la fase en curso, §8 y, en FASE L, §9; `<ESP>` completa y el código del disco, si se está escribiendo código; y la sección abierta del log. Los valores se toman del log, nunca de la memoria. Se anota en la sección de la fase y en el punto 13 de `## Cierre`.

## 1. Estado de partida (premisas marcadas)

- `main` está en `04ed983`, igual a `origin/main`, con el árbol limpio y sin stash (fuente: `git log`, `git status` y `git stash list` en la carpeta conectada, 2026-12-24; hipótesis al lanzar, se mide en FASE 0: H1).
- Los insumos y los archivos de partida son los de `<A>/50_partida_p105.txt` (fuente: `git hash-object` en la sesión redactora; hipótesis en la estación, se mide en FASE 0: H2).
- El corpus vigente no tiene hallazgos ni ilegibles con una implementación que cumple `<ESP>`: 1981 archivos, 564578709 bytes de contenido (fuente: `50_decisiones_p105.md`, M8; hipótesis para el código de T1, se mide en T1).
- El barrido rechazado de la sesión 24 detendría hoy el refresh por montos del presupuesto, y no ve un RUT partido en dos nodos (fuente: `50_decisiones_p105.md`, M1 a M3).
- El patrón R3 del gancho `pre-push` y el inventario del kit no cubren este trabajo (fuente: `50_decisiones_p105.md`, M6).
- La prueba dispara: contra un módulo que declara limpio todo, fallan 95 de 116 casos (fuente: corrida de la sesión redactora como usuario sin privilegios, en Linux; hipótesis en la estación, se mide en FASE 0: H4).
- La prueba se puede pasar: la implementación de referencia cumple los 116 (fuente: la misma corrida). No se deposita ni se entrega.
- Los dos arneses vigentes pasan: 21 y 60 casos (fuente: corridos el 2026-12-24 sobre `04ed983`; hipótesis en la estación, se mide en FASE 0: H4).
- `verificacion.yml` admite `workflow_dispatch` sobre una rama, y corrió en verde en los PR #36 a #39 (fuente: lectura del archivo y traspaso v26 §3; hipótesis, se mide en T5).
- En un PR que abre el bot con `GITHUB_TOKEN`, `verificacion.yml` queda esperando que alguien con permiso de escritura la apruebe: por eso la compuerta va también dentro del refresh, antes del commit, donde nadie tiene que acordarse (fuente: https://docs.github.com/en/actions/concepts/security/github_token, 2026-12-24).
- El modelo vigente de la celda es `claude-fable-5-2`, y la documentación de Anthropic lo recomienda para trabajo exigente y de largo aliento (fuente: `modelos_vigentes.md` del kit y https://platform.claude.com/docs/en/models/overview, 2026-12-24).

## 2. Contexto y decisiones

El portal publica en `docs/data/` lo que un bot descarga cada lunes. Desde P-99 una compuerta valida que solo se commiteen rutas declaradas; ninguna mira qué hay adentro. Una sesión anterior construyó un barrido y sus paneles lo rechazaron, porque declaraba limpio lo que no había podido leer (fuente: `50_documentacion/traspasos/archivo/traspaso_cierre_v24.md` §4.5 y §6). Este encargo lo rediseña desde ese defecto.

| Id | Decisión o instrucción | Dónde se aplica |
|---|---|---|
| S27-1 | Foco P-105, autonomía alta y encargo exigente; se admite Fable | Meta; `EJECUCIÓN:` |
| S27-2 | Limpio se concluye de una igualdad de bytes | `<ESP>` §3; T1 |
| S27-3 y S27-4 | Alcance fijo, con derivados y territorio | `<ESP>` §7; T3 |
| S27-5 y S27-6 | Sale `digitos_9mas`; entra el campo identificador | `<ESP>` §5; T1; decisión D72 en T4 |
| S27-7 | Tipos y formatos en lista cerrada | `<ESP>` §4; T1 |
| S27-8 | Módulo aparte | ALCANCE; 🔒2 |
| S27-9 | Sin mecanismo de excepciones | T4 (la decisión y el procedimiento) |
| S27-10 | El PR se abre y no se mergea antes de ver la corrida del 2026-12-28 | §0.2; §7.1; §10 |
| S27-11 | `TZ` fuera | §11 |
| S27-12 | El defecto de `do.call` ya no existe | no aplica: lo cerró D71 |
| S27-13 | Nada más en este encargo (A115) | §11 |
| S27-14 y S27-15 | Dígito verificador en un RUT sin puntos ni etiqueta; hueco cerrado tras la etiqueta de un teléfono | `<ESP>` §5; T1; D72 en T4 |
| S27-16 | El gzip termina donde termina el archivo, probado | `<ESP>` §4; T1 |
| v26 §12 | No rebasear ni borrar `fix/encargo-a-derivacion-y-barrido`, en `e965649` | 🔒4 |
| v26 §12 | `10_utils.R` sin dependencias; `sellar()`, `leer_sellado()` y `validar_corte()` no se tocan | 🔒2 |
| v26 §12 | Ninguna captura cruda se modifica ni se borra; el bot no commitea `territorio` | 🔒1; la compuerta lo lee y no lo agrega |
| v26 §12 | `DIRECTORIOS_CRUDO` es declaración única | `alcance_contenido()` usa `rutas_versionables_crudo()` |
| v26 §12 | Calibrar un arnés con señuelos y declarar el volumen (A106, A108) | H4; T2; FASE R |
| v26 §12 | Un panelista supera su control negativo antes de que su veredicto cuente | `<A>/50_panel_p105.md`; FASE R paso 2 |
| v26 §12 | El panel construye sus propios señuelos (A112) | `<A>/50_panel_p105.md` |
| v26 §12 | Un arnés en verde no es una revisión (A125) | FASE R pasos 2 y 6 |
| v26 §12 | Un arnés no toma la última captura como base (A123) | T2: señuelos propios, no capturas |
| v26 §12 | `git` con `-C` y ruta absoluta, `gh` con `-R`, `git add` acotado | `gh` y `git add`, §0 y §0.2. **Desviación declarada:** sin `-C`, porque la sesión corre en la raíz, el testigo lo comprueba y una ruta absoluta no puede ir al log |
| v26 §12 | R es el único lenguaje; los `.sh` son auxiliares de medición | T1 y T2 |
| v26 §12 | `main` sin escrituras automáticas | §0.2; 🔒3 |
| v26 §12 | No cerrar un falso positivo sin medir si el código puede producirlo | `50_decisiones_p105.md` M1 y M2; FASE R paso 7 |
| v26 §12 | Medir qué arrastra una rama antes de mergear | §10 punto 6 |
| v26 §12 | Versión de un normativo solo con su encabezado a la vista; cifras remedidas; estado de un PR por su endpoint | ningún paso cita una versión; toda cifra sale de una medición; el estado del PR se lee con `gh api` (§7.1) |
| v26 §12 | Agrupar por cómo se verifica (A115), y no afirmar causa común sin medir (A113) | S27-13; §11 |
| v26 §12 | El inventario de versionado no se corre en un clon (A124); lectura desde carpeta montada (A118); `checkout` que cruza un archivo desversionado (A109) | no aplica: no hay inventario, carpeta montada ni `checkout` de otra rama |
| v26 §12 | Intermedios sin versionar (D24), captura definitiva de un año (D67), `sin_registro`, nadie desaparece del portal (D66 y D70) | no aplica: ningún dato cambia (🔒1) |
| v26 §12 | No medir equivalencia de código con `deparse()` (A111); remedir si cambia la fecha (A116); revisar un PR de refresh antes de mergearlo; abrir diciendo que se leyó el reporte; no asignar una tarea que depende de una decisión abierta | no aplica al ejecutor: son de la sesión redactora, y la decisión abierta (P-94) está en §11 |
| v26 §12 | Pasos nuevos en cuatro sitios; fuente nueva con su medición; historial de integrantes; SIL y Cloudflare; carta al Senado; knowledge base; hashes de v24 | no aplica: no hay paso, fuente ni refresh nuevos |
| 🔒 | Sin atribución; ningún dato personal en el repositorio; rutas relativas | §0; 🔒5 a 🔒7 |

## 3. Invariantes (🔒)

Los lee `<S invariantes>`, una clave por fila. Su esperado completo es:

`crudo 0 / utils 0 / insumos 0 / fuera de alcance 0 / main igual 0 / rama de la sesion 24 e965649 / atribucion 0 0 / rut 0 / correo 0 / rutas absolutas 0 / raya larga 0 / config igual / encargo igual`

| 🔒 | Qué y por qué | Clave |
|---|---|---|
| 1 | Ningún dato cambia: ni captura, ni derivado, ni sitio | `crudo` |
| 2 | El pipeline y los cuatro archivos vigentes de `10_utils/` no cambian | `utils` |
| 3 | `main` no se mueve en la estación, y ningún commit del encargo llega a `origin/main` | `main` (la segunda cifra cuenta los que llegaron) |
| 4 | La rama de la sesión 24 sigue donde estaba | `rama de la sesion 24` |
| 5 | Sin atribución a la herramienta, ni en mensajes ni en identidades | `atribucion` |
| 6 | Ninguna línea nueva trae un RUT ni un correo | `rut` y `correo` |
| 7 | Sin rutas absolutas en código, sin raya larga en las líneas nuevas | `rutas absolutas` y `raya larga` |
| 8 | Los anexos depositados y el encargo quedan intactos, también sin commitear | `insumos` y `encargo` |
| 9 | Los commits solo cambian el ALCANCE | `fuera de alcance` |
| 10 | La configuración global de git no cambia | `config` |

Se corre en FASE R y, además, al cierre de T1 a T4 y antes de cada push: un RUT o una raya larga que se ve ahí todavía se puede quitar (regla 2).

## 4. FASE −1 y FASE 0

**FASE −1: permisos ejercidos** (el titular presente aprueba cada diálogo con la opción que vale para la sesión). Una llamada por forma, en este orden:

1. **Testigo,** la primera que escribe:
   `bash -c 'test "$(git rev-parse --show-toplevel)" -ef . && test -f 00_run_all.R && test ! -e 50_documentacion/encargos/202612/20261224_p105_barrido_contenido/50_log.md && test "$(ls "${TMPDIR:?}" | grep -c "^p105_")" = 0 && printf "testigo p105\n" > "${TMPDIR:?}/p105_testigo.txt" && echo raiz_ok'`,
   esperado `raiz_ok`. Con otro valor hay restos de una corrida anterior o la carpeta es otra: regla 1, sin log.
2. `bash -c 'TZ=America/Santiago date -Iseconds'`, que será `dato: inicio` de esta fase, y `bash -c 'pwd; printf "%s\n" "${TMPDIR:?}"'`, a la terminal.
3. Las herramientas de lectura y de edición, sobre el testigo (cambia `testigo p105` por `testigo p105 editado`), y la de escritura, que crea `p105_lecturas.txt` en el temporal con las lecturas previas.
4. `git fetch origin`; `<S estado>` y `<S partida>` (sus valores se miden otra vez en FASE 0).
   Después, un subagente mínimo, de tipo general: escribe `p105_sub.R` en el temporal con `cat("sub ok\n")`, lo corre con `Rscript --no-init-file`, hace `git init` y un commit vacío en `p105_sub_repo` del temporal, y devuelve la salida. Es la forma del panel, y no cuenta en los 12.
5. `git push --dry-run origin HEAD:refs/heads/feat/p105-barrido-contenido`, esperado `[new branch]` en su salida: no publica nada.
6. Las formas que la parte desatendida usa después, sin efecto: `gh workflow view verificacion.yml -R tomgc/transparencia_legislativa_chile`; `gh api 'repos/tomgc/transparencia_legislativa_chile/pulls?per_page=1' --jq length`; `gh run list -R tomgc/transparencia_legislativa_chile -w verificacion.yml -L 1` y `gh run view <el id que dio> -R tomgc/transparencia_legislativa_chile`; `<S ci 04ed983 1>`, esperado `sin corrida`, que es también el control negativo de T5; `git apply --check 50_documentacion/encargos/202612/20261224_p105_barrido_contenido/anexos/50_textos_p105.txt`; y `Rscript --no-init-file "$HERRAMIENTAS_DEV_PATH/encargos_autonomos/98_indexar_encargos.R" --modelos`.

`gh workflow run` y `gh pr create` no se pueden ejercer sin efecto: los autoriza el mensaje de lanzamiento; si la herramienta los bloquea, reglas 6 y 9. La hora otra vez, para `dato: fin`.

**FASE 0,** en este orden:

1. Crea `<LOG>`: la ficha (§9) con `inicio`, el título `# Log: p105_barrido_contenido`, el encabezado (§8), `## J. Juicio` con `(lo rellena FASE L)`, `## Registro por fase`, la sección `### FASE −1: permisos ejercidos` (cerrada) y `### FASE 0: log, punto de retorno e hipótesis` (abierta).
2. **H1,** `<MEDIR>` de `<S estado>`, esperado
   `repo transparencia_legislativa_chile / rama main / base 0 / adelante 0 / atras 0 / rama local 1 / rama remota 1 / stash 0 / staging 0 / arbol 0 / insumo e965649 / d72 0`.
   `adelante` distinto de `0` dice que el depósito ya se commiteó: detiene, igual que cualquier otra clave.
3. **H2,** primero los dos archivos que miden a los demás, `git hash-object 50_documentacion/encargos/202612/20261224_p105_barrido_contenido/anexos/50_partida_p105.txt 50_documentacion/encargos/202612/20261224_p105_barrido_contenido/anexos/50_sonda_p105.sh`, esperado
   `7063d14c074b153153c2cded5211f2b43d35671a / 58a55ba2443a00a855382ffc70f49b3c98df5aa4`; después `<S partida>`, esperado `iguales 20 | distintos 0 | nuevos que ya existen 0`.
4. La rama y el depósito: `git switch -c feat/p105-barrido-contenido`; `git add --` de `<EXP>/50_encargo.md` y de los nueve anexos depositados, uno por uno; `git diff --cached --name-only` igual a esa lista; `git commit -m "docs(encargo): p105_barrido_contenido" -- <lista>`. Es una desviación declarada de `<PROT>` §2.5 paso 4 y de POLITICA §1.3.2 punto 4, que commitean solo el encargo: aquí los anexos son su especificación y su juez, y quedan versionados antes de usarse. Por lo mismo, las sondas viajan como anexos con su hash y no incrustadas (`<PROT>` §2.13.5 punto 2). Si el depósito ya estaba versionado y sin cambios, no hay commit. `<MEDIR>` de `<S mensaje>`, esperado `atribucion 0 | docs(encargo): p105_barrido_contenido`: si la herramienta agregó una atribución, se corrige ahí mismo con un único `git commit --amend -m "docs(encargo): p105_barrido_contenido"`, y se mide otra vez. Después, `<S fijar>`: `inicial` es `hash_inicial`. Sus valores y el anexo de auditoría pasan a la ficha.
5. **H3,** la herramienta de escritura crea `<A>/50_0_entorno_esperado.txt` con estas líneas:

   ```text
   sistema: darwin
   locale_utf8: si
   rscript_en_path: si
   bash_en_path: *
   git: *
   claude: *
   var.HERRAMIENTAS_DEV_PATH: valida
   var.CLAUDE_CODE_EFFORT_LEVEL: ausente
   var.CLAUDE_CODE_SUBAGENT_MODEL: *
   ```

   Después corre, sin `<MEDIR>`, `bash -c 'Rscript --no-init-file "$HERRAMIENTAS_DEV_PATH/encargos_autonomos/sonda_entorno.R" --variables=HERRAMIENTAS_DEV_PATH,CLAUDE_CODE_EFFORT_LEVEL,CLAUDE_CODE_SUBAGENT_MODEL --esperado=50_documentacion/encargos/202612/20261224_p105_barrido_contenido/anexos/50_0_entorno_esperado.txt > "${TMPDIR:?}/p105_entorno.txt" 2>/dev/null; grep -E "^(r|claude|var[.]|difiere)" "${TMPDIR:?}/p105_entorno.txt"'`, cuyas líneas van como `dato:`, y `<MEDIR>` de `tail -n 1 "${TMPDIR:?}/p105_entorno.txt"`, esperado `comparadas: 9 | difieren: 0`. Una diferencia en `var.CLAUDE_CODE_EFFORT_LEVEL` es `dato:` y duda. Si `var.CLAUDE_CODE_SUBAGENT_MODEL` trae un modelo, el del panel es ese: `dato:`, y la tabla del panel lo dice.
6. **H4,** `<MEDIR>` de `<S arneses>`, esperado
   `50_verificar_registro_pasos rc 0 21 casos, 0 fallas / 50_verificar_refresh_p113 rc 0 60 casos, 0 fallas / 50_verificar_barrido_contenido no existe`;
   y **la prueba dispara en esta máquina,** `<S aceptacion control --modulo=50_documentacion/encargos/202612/20261224_p105_barrido_contenido/anexos/50_modulo_de_mentira_p105.R>`, esperado `casos: 116 | fallas: 95 | rc 1 | prueba igual`. Un número distinto de casos o de fallas es regla 1: la prueba no monta igual aquí y ningún verde suyo valdría.
7. Cierra la sección con sus rótulos (§8).

## 5. Tareas

### Grafo

La línea del encabezado del log es, literal: `- **Grafo:** T2 requiere T1; T3 requiere T1 y T2; T4 requiere T3; T5 requiere T1, T2, T3 y T4`.

### Forma común

Sección `### FASE Tn: <título>`, con `dato: inicio`, los catorce rótulos de §8 y `dato: fin`. En cada una: (1) lo propio, hasta que el **criterio** pasa con `<MEDIR>`; (2) regresión, `<MEDIR>` de `<S arneses>`, esperado `50_verificar_registro_pasos rc 0 21 casos, 0 fallas / 50_verificar_refresh_p113 rc 0 60 casos, 0 fallas` y, como tercera línea, `50_verificar_barrido_contenido no existe` en T1 o `50_verificar_barrido_contenido rc 0 casos: <n> | fallas: 0` desde T2; (3) `<MEDIR>` de `<S alcance Tn>`, esperado `fuera 0`, las rutas cambiadas y `encargo igual`; (4) el commit, con `<S mensaje>` después (`atribucion 0` y su asunto), y `<MEDIR>` de `<S invariantes>`, esperado el de §3; (5) la sección cerrada. `Subagentes: 0` en T1 a T5.

### T1: el módulo

`10_utils/10_barrido_contenido.R`, contra `<ESP>` §1 a §7 y §10. Lee `<ESP>` completa antes de escribir la primera línea, y diseña desde §3: el estado se concluye, no se supone.

**Criterio:** `<S aceptacion t1 --solo=G1,G2,G3,G4,G5,G7>`, esperado `casos: 108 | fallas: 0 | rc 0 | prueba igual`. *Calibrado:* contra el módulo de mentira falla (H4), y con la implementación de referencia pasa. `<S fallas t1>` lista lo que falta. G7 es el corpus versionado completo: `<S corpus t1>` da sus archivos y bytes, que van como `dato:` junto con los segundos.

**Commit:** `feat(barrido): modulo que barre el contenido de lo que publica el refresh (P-105)`.

### T2: el arnés

`50_documentacion/andamios/50_verificar_barrido_contenido.R`, contra `<ESP>` §9. No copia `<PRUEBA>`: la prueba es el juez de esta corrida y queda congelada; el arnés es lo que cuidará el módulo en cada PR.

**Criterio, en dos partes.** (a) `<MEDIR>` de `SECONDS=0; Rscript 50_documentacion/andamios/50_verificar_barrido_contenido.R | tail -n 1; if [ "$SECONDS" -lt 120 ]; then echo "tiempo si"; else echo "tiempo $SECONDS"; fi`, esperado `casos: <n> | fallas: 0 / tiempo si`, con `<n>` de 80 o más. (b) **El arnés se ve fallar:** ocho copias del módulo en el temporal, cada una con una rotura hecha a mano, y el arnés con `--modulo=` sobre cada una, que tiene que salir en 1: sin la prueba de que el gzip termina donde termina el archivo; sin la lista cerrada de tipos; sin la validación de UTF-8; sin la búsqueda de bytes nulos; `limpio` sin comparar bytes barridos con bytes de contenido (y barriendo solo la mitad del contenido); sin el detector de campos; la compuerta mirando solo lo que está en staging; y la compuerta sin comparar disco e índice. El log lleva una tabla `| rotura | casos que fallan | rc |`. Cada copia corre con `<MEDIR>` de `Rscript 50_documentacion/andamios/50_verificar_barrido_contenido.R --modulo="${TMPDIR:?}/p105_rota_<k>.R" > "${TMPDIR:?}/p105_rota_<k>.txt" 2>&1; echo "rc $?"`, esperado `rc 1`; los casos que fallan salen de ese archivo. Una rotura que el arnés no ve es un caso que falta en el arnés.

**Commit:** `test(barrido): arnes versionado del barrido de contenido (P-105)`.

### T3: las dos puertas

Los dos workflows, contra `<ESP>` §8. El comentario del paso nuevo dice qué barre, qué no, y que la salida nunca trae el texto hallado. La prueba mira que el `LANG` exista en cada job; que sea el `env:` del job, y no el de un paso, se comprueba leyendo el YAML. El comentario va debajo de `- name:`, como en los pasos vigentes. Actualiza también el encabezado de `verificacion.yml` si su descripción deja de ser cierta.

**Criterio:** `<S aceptacion t3>`, esperado `casos: 116 | fallas: 0 | rc 0 | prueba igual`. El grupo G6 extrae el paso de commit del YAML y lo corre en un repositorio de prueba con un `gh` simulado: un refresh limpio, uno con un dato solo en los derivados, uno con una captura ilegible y uno sin cambios. *Calibrado:* con los workflows de hoy fallan los ocho casos de G6 (fuente: corrida de la sesión redactora con la implementación de referencia).

**Commit:** `feat(refresh): compuerta de contenido antes del commit del bot y en cada PR (P-105)`.

### T4: la documentación

Los textos los escribió la sesión redactora contra `<ESP>` y viajan en un parche: la decisión D72, la entrada de `CLAUDE.md`, el apartado «Si la compuerta de contenido detiene», y las frases que dejan de ser ciertas. Se instalan, no se redactan. **Desviación declarada** de `<PROT>` §2.1 («Texto normativo»): `CLAUDE.md` y `README.md` van por parche y no por ancla, porque FASE 0 comprueba que son los mismos archivos que leyó la sesión redactora; la fecha de sus textos es la de la decisión, no la de la corrida.

1. `git apply --check 50_documentacion/encargos/202612/20261224_p105_barrido_contenido/anexos/50_textos_p105.txt` y, si sale sin error, el mismo comando sin `--check`. Si el `--check` falla, regla 10: ningún fragmento se aplica a mano.
2. **Criterio:** `<S textos>`, esperado `textos iguales 6 de 6`. *Calibrado:* antes de instalar da `0 de 6`, con los seis nombres.
3. **Lectura:** el diff de cada archivo contra lo que T1 a T3 dejaron de verdad (nombres, rutas, comandos, qué detiene y qué no) y contra las reglas escritas en ese archivo. Las dos llamadas a `compuerta_contenido()` que el procedimiento le da al titular se corren tal cual, antes del `git add` de esta tarea (el `git add` de los datos no se corre): las dos terminan en `COMPUERTA DE CONTENIDO: PASA`. Una frase falsa se corrige en un commit aparte, `docs(barrido): <qué>`, y va al registro como `texto_instalado_impreciso`; desde ahí, el esperado de `<S textos>` descuenta ese archivo.

**Commit:** `docs(barrido): decision D72, procedimiento y documentacion tecnica (P-105)`.

### T5: verlo correr en GitHub

1. `git fetch origin`; `<MEDIR>` de `<S remoto>`, esperado `origin/main avanzo 0 | rutas del alcance 0` (otro valor: regla 7); y `<S invariantes>` en verde sobre `HEAD`.
2. `git push -u origin feat/p105-barrido-contenido`. Si el gancho `pre-push` rechaza, se corrige lo que nombra en un commit nuevo; nunca se salta.
3. `gh workflow run verificacion.yml -R tomgc/transparencia_legislativa_chile --ref feat/p105-barrido-contenido`.
4. **Criterio:** `<MEDIR>` de `<S ci <hash corto de HEAD>>`, esperado `corrida completed success / compuerta COMPUERTA DE CONTENIDO: PASA / archivos <a> | bytes <b> / arnes casos: <n> | fallas: 0`, con `<a>` y `<b>` los de `<S corpus t3>` y `<n>` el de T2. Con `sin corrida`, `corrida en curso` o `registro todavia vacio`, la misma llamada otra vez, hasta tres en total; agotadas, regla 6. *Calibrado:* en FASE −1, `sin corrida` sobre un commit que nunca corrió en `<RAMA>`.

El volumen igual en dos sistemas distintos es la prueba de que la compuerta mira lo mismo en la estación y en el runner. Si es distinto, no se explica: se mide qué archivos difieren. Un job rojo se corrige aquí, con commits `fix(ci): <qué>` y dentro del tope de 3 intentos. Si cayó antes del primer arnés (instalación, descarga del repositorio), no es del código: se relanza una vez sobre la misma versión, no gasta intento y se espera con `<S ci <hash> 540 otra>`, que pasa por alto la corrida anterior.

## 6. FASE R

Corre siempre. La sección `### FASE R: auditoría y reparación` lleva, en orden:

1. **Inventario** de afirmaciones auditables (`R-01`, ...), derivado del log y escrito en `<A>/50_r_inventario.txt` **antes** de auditar: una por criterio, por cifra, por 🔒, por decisión autónoma, por texto de T4 («no contradice el resto del archivo ni lo construido»), por la afirmación central, «ningún archivo que el módulo no miró entero sale limpio», y **una por cada requisito de `<ESP>` que `<PRUEBA>` no mide:** el encabezado del módulo declara lo que no cubre (§1); los auxiliares empiezan con punto (§2); los dos caminos parten de los mismos bytes (§6); la causa 6 de detención (§7); la lógica vive en R y el YAML solo la llama (§8); y todo §9 y §10.
2. **Re-derivación independiente.** Cada afirmación, con un comando distinto del que la produjo; las filas de texto, leyendo el diff de cada archivo contra `hash_inicial`. La afirmación central la re-deriva **el panel:**
   - `<S panel 1>`, esperado `carpetas 3 | repos 4`, arma una carpeta por rol. `"${TMPDIR:?}/p105_panel_clave.txt"` dice, por ronda y rol, cuál de los dos módulos **es el control**, con la forma `ronda 1 rol 2: el control es modulo_a.R`. No se le dice a nadie. Con T1 congelada no hay módulo: el panel no corre y el veredicto es `OBSERVADO`.
   - Tres subagentes a la vez, de tipo general, en el modelo y el esfuerzo de la sesión, uno por rol. No escriben en el repositorio: escriben y corren R en su carpeta. Cada uno recibe el texto completo de `<A>/50_panel_p105.md`, su rol y la ruta de su carpeta. **No reciben** este encargo, el log, el arnés ni `<PRUEBA>`. El rol 3 corre `git` solo dentro de sus cuatro repositorios de prueba (única excepción a «ningún subagente corre git»).
   - **Apenas llega,** antes de reproducir nada, la respuesta se guarda en `<A>/50_r_panel_<ronda>_<rol>.txt`, con las rutas del temporal ya reemplazadas por `<carpeta>`; después, su `md5` va al log.
   - Un panelista **calibrado** es el que señaló como defectuoso el control, con un archivo que lo prueba. Sin calibrar, su veredicto no cuenta y el rol se relanza una vez, con `<S panel <ronda> <rol>>`, que le arma una carpeta nueva.
   - Su retorno es hipótesis: el orquestador reproduce cada hallazgo con un comando propio y lo clasifica con `<ESP>` §1. Uno que no se reproduce se registra y no se repara.
   - **Pase lo que pase,** un señuelo de cada rol que el módulo detectó entra al arnés, y se lo ve fallar contra una copia rota: es el tercer criterio de P-105.
3. **Invariantes:** `<S invariantes>`, esperado el de §3; PASA o FALLA por fila.
4. **Alcance global:** la clave `fuera de alcance`; `<S alcance todas>`, esperado `fuera 0` y `encargo igual`; y `<S remoto>` después de un `git fetch origin`.
5. **Regresión completa:** `<S arneses>`, con el esperado de la forma común desde T2, `<S aceptacion r>`, con el de T3, y `<S textos>`.
6. **Control positivo:** `<S plantados>`, esperado `rut 1 / correo 1 / rutas 2 / atribucion 1 / raya 1 / alcance 1 / encargo igual distinto`. El del panel es su calibración; el de la prueba, H4; el del arnés, las ocho roturas de T2.
7. **Severidad.** **BLOQUEA:** gobernanza de datos, un 🔒 en FALLA, alcance violado, código que reconoce la prueba, o un hallazgo real sobre lo versionado. No se repara. **REPARA:** un defecto propio dentro del ALCANCE: todo falso negativo dentro de la amenaza, aborto, fuga del dato en la salida o falso positivo sobre un texto corriente. **ADVIERTE:** lo que no toca la meta, lo que está fuera de la amenaza (si `<ESP>` no lo nombra, se agrega a lo que el módulo declara que no cubre) o lo que no se puede medir aquí.
8. **Ciclo de reparación, máximo 2.** Por cada REPARA: el señuelo entra **primero** al arnés y se lo ve fallar; causa raíz; corrección quirúrgica; el arnés, `<PRUEBA>` completa y el código R del panelista pasan; commit `fix(auditoria): R-NN <hallazgo>`. Cerrado el ciclo: los pasos 3 a 5 otra vez, los cuatro pasos de T5 sobre la versión nueva, y **otra ronda del panel** con tres subagentes nuevos (`<S panel 2>` y, tras el segundo ciclo, `<S panel 3>`). La ronda 3 solo juzga: no hay tercer ciclo. Los 12 subagentes son nueve de las tres rondas y tres relanzamientos en toda la corrida; agotados, un rol sin cubrir queda sin cubrir. Si la primera ronda pasa sin hallazgos dentro de la amenaza, no hay segunda.
9. **Prohibiciones:** ajustar un criterio, un esperado o un caso para que pase; ampliar un ALCANCE; tocar un 🔒; editar evidencia escrita; reparar un BLOQUEA; aflojar un detector sin su caso en el arnés.
10. **Salida:** la tabla `id | afirmación | comando de re-derivación | esperado | obtenido | severidad | acción | commit | re-verificación` (sin hallazgo, la severidad dice `ninguna`); la tabla del panel, `ronda | rol | calibrado | señuelos | hallazgos dentro de la amenaza | veredicto`; la tabla de los tres criterios de P-105 contra su medición, que son: (1) un archivo ilegible, uno con UTF-8 inválido y uno con un byte nulo salen como `ilegible` y detienen el job; (2) con crudo sin cambios la compuerta no sale en 0 en silencio; (3) un panelista construye su propio señuelo y el arnés lo detecta; y el veredicto global: `APROBADO`, `APROBADO CON ADVERTENCIAS`, `OBSERVADO` o `BLOQUEADO`. **El panel pasa** solo si en la última ronda los tres roles quedaron cubiertos por un panelista calibrado y los tres dijeron PASA, o si cada hallazgo de quien dijo NO PASA no se reprodujo, o se reprodujo y quedó en ADVIERTE con la frase de `<ESP>` §1 o §5 que lo deja fuera. Si no pasa, el veredicto es `OBSERVADO`.

## 7. FASE L

Corre siempre, también con tareas congeladas. No lleva sección `###` propia. Los nueve pasos de `<PROT>` §2.8:

1. **Árbol:** primero, el encabezado `## Cierre` con la herramienta de edición; después, `<MEDIR>` de `<S alcance todas>`, esperado `fuera 0 / encargo igual` más el residuo declarado; otra cosa se anota y no se limpia.
2. **`## Cierre`,** con los trece puntos numerados y estos rótulos: `Resumen de la sesión`, `Inventario de commits` (de `git log <hash_inicial>..HEAD --oneline`), `Tabla de auditoría` (referencia a FASE R), `Verificación de invariantes` (una línea por 🔒, `   - 🔒<n>: PASA, <evidencia>`), `Decisiones del usuario registradas`, `Estado de cifras/datos críticos`, `Dudas y pendientes consolidados` (líneas `- duda: ` en la columna 0, con su pregunta cerrada), `Registro de errores` (la tabla de §9), `Notas para el revisor`, `Estado de cierre`, `Calidad del encargo`, `Fricciones de entorno` e `Intervenciones y tiempos` (líneas `- intervencion: ` en la columna 0: una sola por los diálogos de FASE −1 y FASE 0, más una por cada denegación; inicio, fin, duración, suma de las duraciones de las fases y compactaciones). **Sondeo del protocolo:** por cada regla que costó más de una llamada, si evitó un riesgo real; un «no» es una fila `protocolo`.
3. **Bloque J:** antes, `git rev-parse --short HEAD` da `hash_final`. Los quince campos de §8, copiados del detalle.
4. **Ficha:** `fin`, `hash_final` y las demás claves, copiadas del detalle; ninguna `null` (lo que no se mide, `no_medible`); `push: "autorizado"`.
5. **Validación:** `<MEDIR>` de `Rscript --no-init-file "$HERRAMIENTAS_DEV_PATH/encargos_autonomos/98_indexar_encargos.R" --repo=. --validar=50_documentacion/encargos/202612/20261224_p105_barrido_contenido/50_log.md 2>/dev/null; echo "rc $?"`, esperado `valida 50_documentacion/encargos/202612/20261224_p105_barrido_contenido / rc 0`. Con `1`, se corrige desde el detalle, hasta dos veces (el validador muestra primero las claves nulas o ausentes y, sin ellas, los valores que no cuadran); si persiste, o con `2`, `ficha: no validada (<causa>)` y se sigue.
6. **Privacidad:** `<MEDIR>` de `<S privacidad>`, esperado `archivos <n> / rut rc 1 / rutas rc 1 / correo rc 1`. Un calce se reemplaza por un conteo y se declara. Una lectura confirma que ningún anexo trae filas de datos ni nombres.
7. **El archivo:** `<S log>`, sin pre-registro. Primera línea `---`; termina en salto; `^### FASE` igual a 8 (FASE −1, FASE 0, T1 a T5 y FASE R); `^esperado:` más `^- faltante: esperado de` igual a `^obtenido:`; `^## J` igual a 1; `sin_medir: 0`. Lo que falte va como `- faltante: <qué>`. Desde aquí el log no se edita.
8. **Índice y commit:** `git add --` del log y de cada `.txt` de `<A>` que el encargo creó; `Rscript --no-init-file "$HERRAMIENTAS_DEV_PATH/encargos_autonomos/98_indexar_encargos.R" --repo=. --escribir`; `git add --` del índice; `git diff --cached --name-only` igual a esa lista; `git commit -m "docs(log): p105_barrido_contenido" -- <lista>`.
9. **Estado de cierre:** qué quedó commiteado, qué no se publica y qué queda al titular, con el hash de `docs(log)`, que va solo al reporte.

### 7.1 Publicación (después de FASE L; va al reporte, no al log)

- `git fetch origin` y `<S remoto>` (regla 7).
- **El último push:** `git push origin feat/p105-barrido-contenido`, solo si 🔒3, 🔒5 y 🔒6 están en PASA y `<S privacidad>` dio sus tres `rc 1`. Si no, nada más se publica y el reporte lo dice primero.
- **El PR se abre solo si** T1 a T5 están completadas (T5 puede faltar por la regla 6), el veredicto es `APROBADO` o `APROBADO CON ADVERTENCIAS`, el panel pasa y los 🔒 están en PASA: `gh pr create -R tomgc/transparencia_legislativa_chile --base main --head feat/p105-barrido-contenido --title "feat(refresh): compuerta de contenido, ningun dato personal se publica sin mirarlo (P-105)" --body-file "${TMPDIR:?}/p105_pr.md"`. El cuerpo, sin atribución, dice qué hace, qué no cubre, el resultado del panel, cómo se comprueba y, en su primera línea: `No mergear antes de ver la corrida programada del 2026-12-28 (duda 1 del traspaso v26).`
- `<S ci <hash de docs(log)>>`: el resultado de la corrida del PR, al reporte. El estado del PR se lee con `gh api repos/tomgc/transparencia_legislativa_chile/pulls/<n>`.

## 8. Plantilla del log

Ficha (§9), título, encabezado, `## J. Juicio`, `## Registro por fase` con sus ocho secciones y `## Cierre`. Encabezado, una línea cada uno: meta; fecha; repo y rama; `EXPEDIENTE:` y `ORIGEN:`; ENTORNO; `EJECUCIÓN:` y `ESTIMACIÓN:`, y la orquestación real; `AUDITORÍA DE REDACCIÓN:`; la línea `- **Grafo:**` de §5, la única que nombra tareas con `T<n>`; plan de concurrencia (`panel: 3 simultáneos, de lectura, por ronda`); y topes. Ningún log de otro expediente se lee como modelo.

Toda sección de fase cierra con estos rótulos, en este orden:

```text
Estado: <completada | congelada (<condición>) | no ejecutada (<dependencia>)>
Commits: <hash y asunto de cada uno, o ninguno>
Cambios sustantivos: <qué cambió y por qué>
Verificación: <los tripletes de arriba, el criterio principal y los controles>
Alcance: <el control de alcance y el md5 del encargo>
Regresión: <qué corrió y contra qué, o «no tocó código»>
Subagentes: <rol, modelo y esfuerzo de cada uno, o 0 (sin subagentes)>
Bugs: <cuáles, con su intento, o ninguno>
Decisiones autónomas: <cuáles, con su alternativa y su reversibilidad, o ninguna>
Errores propios: <ids, o ninguno>
Defectos del encargo: <ids, o ninguno>
Fricciones de entorno: <ids, o ninguna>
Intervenciones humanas: <cuáles, o ninguna>
Dudas: <cuáles, o ninguna>
dato: fin <date -Iseconds>
```

El bloque J, con sus quince campos de una línea:

```markdown
## J. Juicio
- Meta y resultado: <qué se pidió> → <cumplida | parcial | no cumplida>, en una línea.
- Estado por tarea: T1 completada (<hash>) · T2 congelada (<condición>) · T3 no ejecutada (depende de T2).
- Commits: <N> en <hash_inicial>..<hash_final> (`git log --oneline --first-parent`; sin contar `docs(encargo)`, que es hash_inicial, ni `docs(log)`), de los cuales <k> fix(auditoria).
- Auditoría (FASE R): <APROBADO | APROBADO CON ADVERTENCIAS | OBSERVADO | BLOQUEADO | omitida: <causa>>; hallazgos B/R/A = <b>/<r>/<a>; reparados <n>; abiertos <m> (<ids>).
- Auditoría de redacción: nivel <n> (puntaje <p>); rondas <r>; BLOQUEA/CORREGIR/MENOR = <b>/<c>/<m>; MENOR abiertos <k> | incompleta: <capas que faltaron>.
- Invariantes: <n>/<N> PASA; FALLA: <nombres o ninguno>.
- Cifras críticas: <intactas (evidencia: md5/conteo) | alteradas: cuál y por qué>.
- Decisiones autónomas de mayor riesgo: hasta 3, irreversibles primero, cada una con la alternativa descartada.
- Desviaciones respecto del encargo: <dónde lo ejecutado difiere de lo escrito | ninguna>.
- Calidad del encargo: <N> defectos (<tipos>); escapo_a: <capa o revisor por defecto> | ninguno.
- Dudas abiertas: <N>; las 3 más bloqueantes con su pregunta cerrada.
- Errores propios: <N> registrados (4.1); los que costaron más de un turno.
- Qué debe verificar el revisor por sí mismo: <lo que esta sesión no pudo medir con independencia>.
- No publicado / queda al usuario: <push retenido, PR sin merge, decisión pendiente | nada>.
- Ejecución: celda <C-…>; modelo <ID>; esfuerzo <nivel>; orquestación <secuencial | ultracode>; subagentes <N> (Opus <k> de <M> declarados; intermedios <j>) | 0, por contrato; estimado <min | sin base>; duración <hh:mm> (ficha; activa <min | no_medible>); compactaciones de contexto <n>.
```

Una tarea que cerró sin commit va `T5 completada (sin commit)`. En «Ejecución», «Opus» es el nombre histórico de los subagentes en el modelo del orquestador: aquí cuenta los del panel, y `<M>` es 12.

## 9. Ficha del log

```yaml
---
expediente: 50_documentacion/encargos/202612/20261224_p105_barrido_contenido
repo: transparencia_legislativa_chile
protocolo: "v1.18"             # versión del esquema, entre comillas
encargo_md5: null              # "<hex de 32>": texto entre comillas
origen: ninguno
inicio: <date -Iseconds, FASE 0>
fin: null
hash_inicial: null             # "<hash corto>": entre comillas
hash_final: null               # ídem
auditoria_redaccion: {nivel: null, puntaje: null, rondas: null, bloquea: null, corregir: null, menor: null, menor_abiertos: null, completa: null}   # completa: "si" | "no"
resultado_meta: null
tareas: {completadas: null, congeladas: null, no_ejecutadas: null}
fase_r: {veredicto: null, bloquea: null, repara: null, advierte: null, reparados: null}   # veredicto entre comillas
invariantes: {pasa: null, total: null}
errores_por_origen: {ejecucion: null, encargo: null, protocolo: null, entorno: null}
dudas_abiertas: null
intervenciones_humanas: null
compactaciones_contexto: {n: null, fases: null}
subagentes: {opus: null, intermedios: null}
ejecucion: {celda: null, modelo: null, esfuerzo: null, orquestacion: null}
tiempos: {estimacion_min: null, duracion_min: null, espera_humana_min: null, duracion_activa_min: null, desvio_estimacion: null}
push: null                     # "no" | "autorizado", entre comillas
---
```

`auditoria_redaccion` sale del anexo: `bloquea`, `corregir` y `menor` suman las líneas `- Ronda N:`. `resultado_meta` es `cumplida`, `parcial` o `no_cumplida`, igual al del J. `tareas` cuenta T1 a T5. `reparados` es el número de commits `fix(auditoria)`. `invariantes.total` es 10. `estimacion_min` es `sin_base` y `desvio_estimacion`, `no_medible`. `duracion_activa_min` es la suma de las fases (`dato: inicio` a `dato: fin`), o `no_medible` con una fila de tipo `pausa`. `intermedios` es 0. `fases` es una lista: `[]`, o `["T1", "FASE R"]`, y `n` es su largo. `intervenciones_humanas` es el número de líneas `- intervencion: `, y `espera_humana_min`, `no_medible`.

**Registro de errores,** una sola tabla con este encabezado (sin eventos, una fila cuya primera celda es `ninguno`):

`| id | origen | tipo | fase | cita | que_ocurrio | que_debio_decir | costo | escapo_a | patron | gatillo | regla_propuesta |`

Ids `EP-NN`, `DE-NN`, `DP-NN` y `FE-NN`. `origen`: `ejecucion`, `encargo`, `protocolo` o `entorno`. `tipo` de `encargo`: `premisa_refutada`, `residual_disparada`, `alcance_insuficiente`, `ambiguedad_interpretada`, `insumo_faltante`, `paso_inejecutable`, `texto_instalado_impreciso` o `costo_desproporcionado`; de `ejecucion`: `lectura_agrupada`, `medicion_en_tanda`, `medicion_sin_preregistro`, `cifra_sin_medir`, `comando_fuera_de_forma`, `ruta_absoluta`, `edicion_del_log`, `orden_de_pasos`, `esperado_mal_transcrito`, `ficha_invalida`, `invariante_mal_citado`, `lectura_fuera_de_insumos`, `guion_propio` u `otro`; de `protocolo`: `regla_inviable`, `regla_contradictoria`, `regla_ambigua` o `costo_desproporcionado`; de `entorno`: una palabra en snake_case, y `pausa` para una detención ajena al titular. `costo`: `ninguno`, `rehecho`, `tarea_congelada`, `llamadas_extra <n>` o `minutos <n>`. `escapo_a`, en `encargo`: `capa1`, `conformidad`, `tecnico`, `simulacion`, `segunda_ronda`, `no_detectable` o `ninguna_capa_lo_cubre`; en los demás, `no_aplica`. `patron`: `PAT-NN`, `PAT-NUEVO-<slug>` u `otro`. Toda barra dentro de una celda se escapa.

## 10. Reporte final

1. Primera línea: la salida de `ls -l <LOG> && wc -l <LOG>` y el hash de `docs(log)`.
2. Si algo quedó congelado, si el panel no pasó o si el PR no se abrió: qué y por qué, antes de todo lo demás.
3. El bloque J, copiado tal cual.
4. El PR (número y dirección) y su corrida; los hashes; archivos y bytes del corpus en la estación y en GitHub, y los segundos en la estación; la tabla del panel; las decisiones autónomas donde `<ESP>` callaba; los restos del temporal (`ls -d "${TMPDIR:?}"/p105_*`), que retira el titular.
5. Lo que falló o sorprendió; si nada, decirlo.
6. Para el titular: el merge es suyo, después de ver en verde la corrida del 2026-12-28 y de que la sesión redactora evalúe este log. Antes, `git diff --name-only origin/main...origin/feat/p105-barrido-contenido` dice qué arrastra la rama: solo el ALCANCE, el expediente y el índice. Si `main` avanzó con ese refresh, el PR se actualiza con un merge de `main`, nunca con rebase, y la compuerta vuelve a correr sobre el corte nuevo.
7. **Bloque 80/20:** la salida literal de `Rscript --no-init-file "$HERRAMIENTAS_DEV_PATH/encargos_autonomos/98_indexar_encargos.R" --repo=. --resumen=<LOG> 2>/dev/null`. Si sale con otro código que 0: `bloque 80/20: no derivado (<causa>)`.
8. Última línea, literal:

   ```text
   → Sesión redactora: lee completo `50_documentacion/encargos/202612/20261224_p105_barrido_contenido/50_log.md` (commit docs(log) <hash>, <N> líneas) antes de evaluar y escribe su evaluación en `50_documentacion/encargos/202612/20261224_p105_barrido_contenido/50_evaluacion.md`. Este reporte es un resumen y no reemplaza al log.
   ```

## 11. Exclusiones

| Ítem | Por qué queda fuera |
|---|---|
| P-94, la entidad temática | espera la decisión de rótulo del titular; va en su propio encargo |
| `TZ` en los workflows (POLITICA §5.2bis) | cambiaría la fecha con que se compara cada captura (S27-11): exige su propia medición |
| La guarda de locale de `50_auditar_corte_publicado.R` y las dos fases rojas de `50_verificar_guarda_bot.R` | se verifican de otra forma (A115); no deben quedar rehenes de este panel |
| Las dudas de §11.4 del traspaso v26 | dependen de corridas futuras; la primera es la del 2026-12-28 |
| Nombres de personas y fechas de nacimiento | fuera de la amenaza (`<ESP>` §1) |
| La divergencia de P-103, P-2, P-54, P-104, el pipeline del Senado y la tramitación heredada (traspaso v26 §11.1) | del kit, diferidos por el titular o bloqueados por la fuente |
| Un gancho de `pre-commit` | es del kit; el camino manual lo cubre `verificacion.yml` |
| Traspaso, backlog y `ESTADO.md` | los escribe el cierre |

## 12. Mensaje de lanzamiento

Condiciones: una sesión nueva de Claude Code abierta en la raíz de `transparencia_legislativa_chile`, en la máquina con macOS; modelo Fable 5.2; esfuerzo `high`; modo auto; el titular a mano hasta que FASE 0 cierre. El depósito queda **sin commitear**: lo versiona el encargo en FASE 0, así que antes de lanzarlo no se corre `/apertura` ni `/cierre`. Mientras corre, nadie commitea en este repositorio.

```text
Ejecuta el encargo 50_documentacion/encargos/202612/20261224_p105_barrido_contenido/50_encargo.md.
Autorizo publicar la rama feat/p105-barrido-contenido en origin, correr verificacion.yml sobre ella y abrir su PR contra main, con las condiciones que el encargo fija. No autorizo ningún merge.
```

## Anexo de auditoría de redacción
- Nivel: 3 (puntaje 8: C2, C4, C5, C6 y C8; según puntaje)
- Rondas: 2 de 3 (ronda 1: conformidad y criterios, técnico, simulación; ronda 2: revisor nuevo)
- Capa 1: auditar_borrador premisas 0, cifras 0, bloques 0, bash 0, secretos 0, modelo 0, no_reejecutables 0; --anexo código 0; corrió sobre la versión que se entrega
- Decisiones de la sesión entregadas a los revisores: S27-1 a S27-13 en la ronda 1; S27-1 a S27-16 en la ronda 2
- Ronda 1: BLOQUEA 5, CORREGIR 46, MENOR 25
- Ronda 2: BLOQUEA 0, CORREGIR 11, MENOR 11
- Abiertos: BLOQUEA 0, CORREGIR 0, MENOR 0
- MENOR abiertos: ninguno
- Puntos de elección resueltos (niveles 2 y 3): 20
- Límite declarado: macOS (bash 3.2, herramientas BSD), R 4.5 o posterior, GitHub real, el panel con subagentes y los diálogos del modo auto no se pudieron ejecutar en el contenedor (Linux, R 4.3.3); se miden en FASE −1, FASE 0 y T5. Las cifras de la ronda 1 suman a los tres revisores, con hallazgos repetidos entre ellos. Las correcciones de la ronda 2 las comprobó la sesión redactora con sus scripts y no un tercer revisor
- Condición de la sesión: completa

| criterio | caso plantado | dispara | no dispara en falso |
|---|---|---|---|
| H1, `<S estado>` | un archivo sin seguimiento y un commit propio | `arbol 1`; `adelante 1` | el clon limpio con el depósito da lo escrito |
| H2, `<S partida>` | un anexo y `CLAUDE.md` editados; el módulo ya creado | `distintos 2`; `nuevos que ya existen 1` | `iguales 20` |
| H4, la prueba | el módulo de mentira, que declara limpio todo | 95 de 116 casos | la implementación de referencia: 116 de 116 |
| T1, `<PRUEBA>` G1 a G5 y G7 | 25 roturas deliberadas de la referencia | 24 (la otra quita una red de seguridad sin caso) | 108 de 108 |
| T2, el arnés | ocho roturas, en el propio encargo | se mide en T2 | se mide en T2 |
| T3, `<PRUEBA>` G6 | los dos workflows de hoy; un paso sin `if: always()`; un job sin `LANG` | 8 casos; G6.3; G6.8 | 14 de 14 |
| T4, `<S textos>` | el parche sin instalar | `0 de 6` | `6 de 6` |
| T5, `<S ci>` | un commit que nunca se corrió | se mide en T5 | se mide en T5 |
| `<S alcance>` | un archivo nuevo y `10_utils.R` editado | `fuera 2` | `fuera 0` tras cada tarea simulada |
| `<S invariantes>` | un dato, un utilitario, un anexo, `main` movida, una atribución y una raya larga | `crudo 1`, `utils 1`, `insumos 1`, `main distinto 1`, `atribucion 1 0`, `raya larga 1` | el esperado de §3 completo |
| `<S remoto>` | `origin/main` con dos commits nuevos, uno sobre `CLAUDE.md` | `avanzo 2`, `rutas del alcance 1` | `avanzo 0` |
| `<S privacidad>` | un RUT, una ruta absoluta y un correo en el log | los tres `rc 0` | un número de resolución y un boletín: `rc 1` |
| `<S panel>` | sin módulo; una carpeta que ya existe | `el panel no corre`; `ya existe` | `carpetas 3`, `repos 4` |
| Calibración del panel | el módulo de control | 72 fallas de 106 casos (G1 a G5) | la referencia pasa los 106 |
