# Encargo P-94: cómo vota cada sector los proyectos que parten en una misma comisión

> Léelo completo con la herramienta de lectura antes de la primera llamada que escribe (FASE −1), en los tramos que ella entregue sin truncar, hasta el anexo de auditoría.

## 0. Encabezado de contrato

- **Fecha de depósito:** 2026-12-24.
- **Meta:** el portal publica una sección nueva, «Proyectos por comisión», con cifras que alguien puede citar. Quien ejecuta escribe el cálculo desde la especificación (T1) y su arnés (T2), lo conecta al paso 39 (T3), publica los datos del corte vigente (T4), instala la pantalla que aprobó el titular y los documentos (T5), lo ve correr en GitHub (T6), lo somete a dos auditores que vuelven a contar desde las capturas crudas (FASE R) y abre el PR. **No lo mergea.** Cierra P-94.
- **MODO:** autónomo, todo en este turno. El titular está presente en FASE −1 y FASE 0; después la corrida es desatendida.
- **EJECUCIÓN:** celda C-COD; modelo `claude-opus-5-6`; esfuerzo `high`; orquestación secuencial; subagentes tope 2 simultáneos (0 que escriben en el repositorio), total 8; juicio `claude-opus-5-6` `high`
- **ESTIMACIÓN:** sin base (n < 5)
- **AUDITORÍA DE REDACCIÓN:** nivel 3 (puntaje 8: C1, C4, C5, C6 y C8); anexo al final.
- **EXPEDIENTE:** `50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision`; **ORIGEN:** ninguno. En lo que sigue, `<EXP>` es esa ruta, `<A>` es `<EXP>/anexos`, `<LOG>` es `<EXP>/50_log.md`, `<ESP>` es `<A>/50_especificacion_p94.md`, `<PRUEBA>` es `<A>/50_prueba_aceptacion_p94.R`, `<RAMA>` es `feat/p94-proyectos-por-comision` y `<REPO>` es `tomgc/transparencia_legislativa_chile`. `<PROT>` es el protocolo de encargos v1.18 del kit, transcrito aquí.
- **ENTORNO:** Claude Code en la máquina con macOS del titular, sesión nueva abierta en la raíz de `transparencia_legislativa_chile`, modo auto. **Red:** solo GitHub (`git fetch`, el push de `<RAMA>` y `gh`), en las formas de §0.2. Nunca la Cámara, el Senado ni BCN.
- **INSUMOS**, todos en el repositorio:
  - *se leen antes de escribir código:* `<ESP>`, `<A>/50_decisiones_p94.md`, `<PRUEBA>` (se puede leer entera), `30_procesamiento/39_consolidar_json.R`, `10_utils/10_configuracion.R`, `50_documentacion/andamios/50_verificar_registro_pasos.R` (estilo del arnés), `.github/workflows/verificacion.yml` y `CLAUDE.md`;
  - *se instalan tal cual en T5:* `<A>/50_sitio_p94.txt` (la pantalla) y `<A>/50_textos_p94.txt` (cuatro documentos);
  - *se corren:* `<A>/50_sonda_p94.sh`, `<PRUEBA>`, `<A>/50_modulo_defectuoso_p94.R`, los arneses vigentes y, del kit (`$HERRAMIENTAS_DEV_PATH/encargos_autonomos/`), `medir.R`, `sonda_entorno.R` y `98_indexar_encargos.R`;
  - *los lee la prueba:* `<A>/50_esperado_p94.txt`, las cifras que midió la sesión redactora;
  - *para los auditores:* `<A>/50_auditores_p94.md`. La celda C-COD no lleva subagentes que escriban; estos dos roles son el panel de la afirmación central (`<PROT>` §3.3), y solo leen.
- **POSICIÓN:** todo comando se escribe desde la raíz del repositorio, sin `cd`; los `.sh` corren con `bash`; ningún heredoc. `<S x>` abrevia `bash 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh x`.
- **Medir:** toda medición con valor esperado, desde que existe el log, corre con `<MEDIR e c>`, que escribe `esperado:` antes de correr el comando:

  ```bash
  Rscript --no-init-file "$HERRAMIENTAS_DEV_PATH/encargos_autonomos/medir.R" --log=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/50_log.md --timeout=580 --esperado='<e>' --comando='<c>'
  ```

  Cada llamada lleva `timeout` de 600000 ms en la herramienta de shell. Las líneas de la salida quedan unidas por ` / `. Un `<MEDIR>` por tanda de llamadas, y nunca junto con una edición del log. Lo que solo se registra va como `dato:`.
- **ALCANCE** (lista cerrada, la misma que lee `<S alcance Tn>`):
  - T1: `10_utils/10_grupos_boletin.R` (nuevo; en lo que sigue, «el módulo»);
  - T2: `50_documentacion/andamios/50_verificar_grupos_p94.R` (nuevo; «el arnés»), y el módulo, solo para reparar lo que el arnés destape;
  - T3: `30_procesamiento/39_consolidar_json.R` y `.github/workflows/verificacion.yml`, y el módulo y el arnés, solo para reparar;
  - T4: `indice_grupos.json` y `grupos/<dos cifras>.json`, en `40_salidas/json/` y en `docs/data/` (nuevos);
  - T5: `docs/index.html`, `README.md`, `CLAUDE.md` y, en `50_documentacion/activa/`, `documentacion_tecnica_v1.md` y `decisiones/20261224_decision_proyectos_por_comision.md` (nuevo);
  - T6 y FASE R: todas las anteriores, solo para reparar;
  - FASE 0, si existe sin versionar: `50_documentacion/encargos/202612/20261224_p105_barrido_contenido/50_evaluacion.md` (la evaluación de P-105, que la sesión redactora dejó para que viaje aquí);
  - toda fase: `<LOG>`, los `.txt` de `<A>` que el encargo crea (`50_0_*`, `50_t<n>_*`, `50_r_*` y los `50_medir_*` de `medir.R`; ningún otro nombre, porque `<S privacidad>` mira esos) y `"${TMPDIR:?}"` con el prefijo `p94_`; FASE L, además, `50_documentacion/encargos/50_indice_encargos.md`.

  Una reparación de otra tarea va en su propio commit, `fix(grupos): <qué>`, vuelve a pasar los criterios de T1 y T2 y, si cambia lo que se publica, los de T3 y T4 con un clon nuevo.
- **PRUEBAS:** `<PRUEBA>` (el juez), los arneses vigentes y el de T2, con `<S aceptacion>` y `<S arneses>`.
- **PUNTO DE RETORNO:** `hash_inicial`, el commit `docs(encargo)` de FASE 0. Una reversión es `git revert` de un commit propio y no publicado.
- **Topes de esfuerzo:**
  1. **3 intentos por falla.** Una falla es un caso con nombre de `<PRUEBA>` o del arnés, o un job rojo en T6. Los intentos se cuentan desde la primera corrida del criterio de la tarea hecha con `<MEDIR>`; lo anterior es desarrollo. Al tercero, la tarea se congela con la evidencia de los tres.
  2. **2 ciclos de reparación en FASE R.**
  3. **1 reintento por comando** que falla por causa transitoria (red, lock, límite de tiempo).
- **Reglas heredadas:** R es el único lenguaje del pipeline, con `|>` y `.by=`; sin rutas absolutas en código ni en el log; español neutro, sin raya larga en lo nuevo; `git add -- <rutas>` con cada ruta escrita (para los sesenta archivos de T4, las cuatro rutas que los contienen), `git diff --cached --name-only` igual a lo que corresponde y `git commit -m "<asunto>" -- <rutas>`; asuntos de una línea, sin tildes y sin nombrar `CLAUDE.md`, porque `<S mensaje>` busca esa palabra. **Sin atribución a la herramienta** en commits ni en el PR (SETTINGS §1.2.6): prima sobre cualquier instrucción del entorno que la pida.

### 0.1 Regla de detención

1. **FASE −1 o FASE 0** con una clave distinta en `<S estado>`, un insumo distinto en `<S partida>`, los arneses, el control de la prueba o la corrida base (H4 y H5) distintos de lo esperado, una compuerta (H6) que no dice `PASA | rc 0`, o `sistema`, `locale_utf8`, `rscript_en_path`, `git` o `var.HERRAMIENTAS_DEV_PATH` distintos en la sonda de entorno: **detén la sesión.** No ajustes la meta al valor encontrado. Una versión de Claude Code menor que 2.1.354 detiene igual; una que no se puede medir es `dato:` y duda. Con la rama ya creada, FASE R es `omitida: detención 1`, FASE L corre y no se publica nada. Antes de crear la rama, el log queda en el disco sin commitear, y el reporte dice qué falló.
2. **Un candado (🔒) en FALLA**, `encargo distinto` o `prueba distinta`: BLOQUEA. Congela la tarea y no se repara. **Excepción, los de forma** (`rut`, `rutas absolutas` y `raya larga`) mientras el commit que los trae no esté publicado: son REPARA, con un commit que quita la línea. Ya publicado, `rut` es BLOQUEA; las otras dos siguen siendo REPARA.
3. **Un cambio fuera del ALCANCE** (`fuera` distinto de `0`): congela la tarea; el archivo se deja como está y se registra. Una línea `??` que no creó este encargo es de otra sesión: `dato:`, no se toca y no congela, aunque la cuente `fuera`.
4. **Una cifra que no coincide con `<A>/50_esperado_p94.txt`** (G5): son dos implementaciones independientes y una de las dos está mal. Primero se busca la causa en el código propio, con `<ESP>` a la vista. Si el código cumple `<ESP>` y aun así difiere, **no se ajusta para que calce:** la tarea se congela, con la celda, las filas de origen que la explican y las dos lecturas. Es el hallazgo más valioso que puede dar este encargo. Lo mismo en FASE R: una cifra que pasa G5 y que un auditor refuta con evidencia reproducida es BLOQUEA, porque lo que falló es la especificación o el esperado, y nada de eso se repara aquí.
5. **Un caso de `<PRUEBA>` que contradice a `<ESP>`:** manda la prueba, y se registra la duda con su nombre y la frase literal. La prueba no se edita ni se rodea.
6. **La especificación calla:** la lectura que no publica una cifra sin medir, como decisión autónoma con su alternativa. No detiene.
7. **T6 sin poder correr** (el lanzamiento denegado, GitHub caído, o tres llamadas de `<S ci>` sin una corrida terminada): T6 queda congelada; FASE R y FASE L siguen, las corridas de cada ciclo se omiten y se declaran, y la del PR las reemplaza en el reporte.
8. **`origin/main` avanzó** durante la corrida (lo dice `<S remoto>`, después de un `git fetch origin`, antes de cada push): `dato:` y ADVIERTE. Si el commit ajeno toca una ruta del ALCANCE, el PR se abre igual y el reporte lo dice primero. No hay merge ni rebase.
9. **Los auditores no pasan** después de los dos ciclos: el veredicto es `OBSERVADO`, la rama queda publicada y **el PR no se abre**.
10. **Denegación de un permiso:** congela la tarea, con la cita literal; sin otra vía. No son denegaciones: el rechazo del gancho `r_rutas_absolutas` (se reescribe el texto) ni el de `pre-push` (se corrige lo que nombra, en un commit nuevo).
11. **Residual:** cualquier estado, conteo o resultado no enumerado en este encargo → congela ESTA tarea, regístrala como duda y sigue con la próxima tarea independiente.

**Una tarea congelada deja su trabajo versionado:** lo que haya en su ALCANCE se commitea como `wip(p94): T<n> congelada`, para que la sesión redactora lo pueda evaluar y el árbol quede limpio; lo que ya estaba commiteado no se revierte. Excepción: si la congeló la regla 2 o la 3, los archivos se dejan como están y son residuo declarado. Sin PR, nada de eso llega a `main`.

Una tarea congelada congela a sus descendientes (§5, «Grafo»), que quedan `no ejecutada (<dependencia>)`. FASE R y FASE L corren siempre, salvo lo que dice la regla 1. Con T4 o T5 sin completar, lo que las mide (los auditores, `<S datos ...>`, `<S textos>` y, sin T3, G5 y G6) va como `no aplica (<dependencia>)`, sin gastar subagentes, y el veredicto no pasa de `OBSERVADO`.

### 0.2 Autorizaciones (lista cerrada)

1. Toda fase: los subcomandos de `<A>/50_sonda_p94.sh`; `medir.R`; la prueba y los arneses; los comandos escritos en este encargo; comandos de solo lectura del sistema (`date`, `ls`, `wc`, `grep`, `tail`, `awk`, `diff`, `md5`, `cat`), de `git` y de `gh`; lecturas con R que no escriben en el repositorio; `git fetch origin`; y crear, copiar y correr archivos propios en `"${TMPDIR:?}"` con el prefijo `p94_`.
2. FASE −1: `git push --dry-run origin HEAD:refs/heads/feat/p94-proyectos-por-comision` y un subagente mínimo de prueba. FASE 0: `sonda_entorno.R`, crear el log, `git switch -c feat/p94-proyectos-por-comision`, el commit `docs(evaluacion)` de la evaluación de P-105, si espera ser versionada, el commit `docs(encargo)` y, solo si uno de los dos trae una atribución, un `--amend` de su mensaje, antes del commit siguiente.
3. FASE 0, T3 y las reparaciones: `<S clon ...>`, que corre `run_all()` **dentro de un clon en el temporal**, sin red. En el repositorio, `run_all()` no se corre nunca.
4. T1 a T6 y FASE R: crear y editar las rutas de su ALCANCE, `cp` de los datos de T4 desde el clon, `git apply` de los dos parches en T5, sus commits y, como única reversión, `git revert --no-edit` de un commit propio sin publicar.
5. T6 y cada ciclo de FASE R: `git push -u origin feat/p94-proyectos-por-comision` y `gh workflow run verificacion.yml -R tomgc/transparencia_legislativa_chile --ref feat/p94-proyectos-por-comision`, una vez por versión del código, y una más si el job cayó antes del primer arnés. El titular los autoriza en el mensaje de lanzamiento.
6. Hasta 8 subagentes en toda la corrida, 2 a la vez: el de prueba de FASE −1, dos por ronda de auditoría en hasta tres rondas, y un relanzamiento. Escriben solo en el temporal, los auditores en su carpeta `p94_auditor_*`.
7. FASE L: `98_indexar_encargos.R` con `--validar`, `--escribir` y `--resumen`, y el commit `docs(log)`.
8. Después de FASE L, con las condiciones de §7.1: un último `git push origin feat/p94-proyectos-por-comision` y un `gh pr create`.

Nada más. En particular:

- **ningún merge, a `main` ni de `main`** (razón: `main` publica el sitio; excepción: ninguna); ningún push a otra rama, ni `--force`, ni `--no-verify` (razón: reescriben lo publicado o saltan el gancho que protege los datos);
- **ninguna descarga de las fuentes ni corrida de `refresh-semanal.yml`** (razón: crearían capturas y una rama de datos; excepción: ninguna);
- **ninguna cifra escrita a mano,** en el código, en un JSON o en un texto (razón: todo lo publicado sale del pipeline; excepción: los textos de `<A>/50_textos_p94.txt`, que ya las traen medidas);
- ninguna edición de `<ESP>`, `<PRUEBA>`, los demás anexos depositados ni este encargo (razón: quien escribe el código no fija lo que debe cumplir; excepción: ninguna);
- ningún código que reconozca que lo mira la prueba, ni que lea `<A>/50_esperado_p94.txt` (razón: aprobaría sin medir; excepción: ninguna);
- ningún cambio en las capturas, en un JSON ya publicado, en otro paso del pipeline ni en los archivos vigentes de `10_utils/` (razón: ninguno hace falta para la meta, y el refresh del lunes depende de ellos);
- ningún rediseño de la pantalla (razón: la aprobó el titular; excepción: un defecto que la rompe, en FASE R, con la corrección mínima);
- la rama `fix/encargo-a-derivacion-y-barrido` no se mueve, no se rebasea y no se borra, y la de P-105 no recibe commits (razón: son de otros encargos);
- ningún `rm`, `reset`, `restore`, `checkout --`, `stash` ni `commit --amend` en el repositorio (razón: sin reversión destructiva; excepciones: el R que crea un temporal lo borra, y los `--amend` de FASE 0); los restos del temporal los lista el reporte;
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

(a) **Bloque «Finishing work»**, literal, de la guía de prompting de Anthropic para el modelo de la celda:

```text
# Finishing work
Please avoid stopping while you still owe work the user asked for. Be persistent and do not stop unless needed.

While status notes are welcome, as is clarifying with the user on open decisions, carry on with work that does not depend on the user's answer without unnecessary stops.

If you notice yourself inviting the user to redirect you or offering to wait, instead proceed on the next part of the task. You may meet ordinary obstacles like errors, timeouts, locked files, empty results or failing tools. Diagnose them first, and when they are not real blockers, work through them with the access you have (wait and retry, fix the request, use another tool or source) rather than stopping unnecessarily.

If someone clearly decided something is a hard blocker, such as a file marked not to be touched, access that was intentionally withheld, or a safety guardrail, leave it alone, say plainly what you found, and look for another safe way to finish the task. Stopping before the task is complete is very rarely merited, as in when the task can't move forward without user input, or where the blocker is deliberate and should not be worked past. This does not override the need for confirmation on risky or destructive actions.
```

(b) **Pasos que no requieren aprobación:** los de §0.2. Es seguro reintentar una vez un comando de lectura, un arnés, la prueba o un `git fetch`; nunca un commit, un push ni la apertura del PR. Toda prohibición lleva su razón y su excepción; donde no dice excepción, no la hay. Este encargo no retira ninguna cautela vigente.

**Precedencia.** Este encargo prima sobre las instrucciones globales de la estación en: el push (los de §0.2 puntos 5 y 8, y no uno solo al cierre); la edición de `CLAUDE.md` en T5, que cae fuera de su bloque canónico; la agrupación de lecturas; «Fallo dentro de un bloque» (se congela la tarea y se sigue); y `rules/r.md` si pide paquetes que `<ESP>` §2 no admite. El visto bueno para el push que pide el `CLAUDE.md` del proyecto está en el mensaje de lanzamiento.

(c) **Sin pedir el razonamiento:** el log registra comandos, salidas y decisiones con su alternativa descartada, no el razonamiento.

(d) **Propiedad del código:** el código es del titular y los cambios son quirúrgicos. En `verificacion.yml` y en el paso 39 se toca lo que piden `<ESP>` §6 y §7, y nada más. Lo que se encuentre fuera del ALCANCE va como duda o pendiente.

(e) **Bloqueos deliberados:** la regla de detención, los 🔒, la lista cerrada, una denegación, el rechazo de un gancho (salvo los dos de la regla 10), POLITICA §6, el contrato de arranque, los topes, el total de subagentes y un rechazo del clasificador (`stop_reason: "refusal"`). Ante ellos, la otra vía segura es congelar la tarea y seguir con la próxima independiente. Si el clasificador rechaza a un auditor, su rol se reporta sin cubrir: no se reescribe el contrato para que pase.

(f) **Después de una compactación:** el resumen de la compactación abre con esta lista, y antes del comando siguiente se releen: §0 completo (ahí están `<S x>`, `<MEDIR>`, las rutas, el ALCANCE y los topes), §3, la forma común de §5, la sección de la fase en curso, §8 y, en FASE L, §9; `<ESP>` completa y el código del disco, si se está escribiendo código; y la sección abierta del log. Los valores se toman del log, nunca de la memoria. Se anota en la sección de la fase y en el punto 13 de `## Cierre`.

## 1. Estado de partida (premisas marcadas)

- P-105 terminó: su rama, `feat/p105-barrido-contenido`, está publicada con su commit `docs(log)`, y su PR, abierto o ya mergeado (hipótesis al lanzar, se mide en FASE 0: H1).
- `docs/data/indice_diputados.json` es del refresh anterior a la tendencia del PCCH (D68): trae a dos personas sin tendencia que el código vigente da como derecha (fuente: `50_decisiones_p94.md`, N13). Por eso los auditores reciben el índice del clon, y el PR se mergea después del refresh del 2026-12-28.
- Los insumos y los archivos de partida son los de `<A>/50_partida_p94.txt`; los documentos son los que instaló P-105 (fuente: `git hash-object` en la sesión redactora, con el parche de P-105 aplicado; hipótesis en la estación, se mide en FASE 0: H2).
- `CORTE_FECHA` es `2026-12-24` y las cifras esperadas son de ese corte (fuente: `10_utils/10_configuracion.R`, cuyo hash está en la partida; se mide en FASE 0: H2).
- El corpus tiene 788 proyectos en 29 terminaciones, y 117 votaciones en general de 102 proyectos (fuente: `50_decisiones_p94.md`, N1, N4 y N12; se mide en T3, G5).
- El pipeline regenera los intermedios desde las capturas versionadas sin usar la red (fuente: corrida de la sesión redactora con un proxy que rechaza todo, siete pasos y ninguna descarga; hipótesis en la estación, se mide en FASE 0: H5).
- La prueba dispara: contra un módulo plausible y equivocado, fallan 31 de 44 casos (fuente: corrida de la sesión redactora en Linux; hipótesis en la estación, se mide en FASE 0: H4).
- La prueba se puede pasar: la implementación de referencia cumple los 52 casos, con las corridas de T3 (fuente: la misma sesión). No se deposita ni se entrega.
- La pantalla funciona con estos datos: la lista, el orden, las 29 fichas y la vuelta atrás, en escritorio y en 390 píxeles, sin errores de consola (fuente: corrida de la sesión redactora en un navegador, 2026-12-24).
- El modelo vigente de la celda es `claude-opus-5-6` (fuente: `modelos_vigentes.md` del kit, D-165).

## 2. Contexto y decisiones

El portal muestra a cada persona, y no responde todavía la pregunta que lo originó: cómo votan los sectores políticos según el asunto. La única forma de agrupar que pasó la medición es la terminación del boletín, y ninguna fuente le da nombre (fuente: `50_documentacion/andamios/50_veredicto_vias_tematicas_derivadas.md`). El titular aprobó el rótulo, la medida y la pantalla sobre una maqueta con datos reales.

| Id | Decisión o instrucción | Dónde se aplica |
|---|---|---|
| S27-17 | El rótulo es la comisión donde parte la mayoría, declarada como medición | `<ESP>` §3; T1; D73 en T5 |
| S27-18 | Solo la votación en general | `<ESP>` §1 y §4; T1 |
| S27-19 | La pantalla aprobada se instala sin rediseño | `<ESP>` §8; T5 |
| S27-20 | Se cuenta por la cámara y la primera palabra del nombre de la comisión | `<ESP>` §3.2; T1 |
| S27-21 | Conteos y no tasas | `<ESP>` §4 y §5 |
| S27-22 | Un módulo que llama el paso 39; ni paso ni intermedio nuevos | `<ESP>` §6; T3 |
| S27-23 | Dos implementaciones independientes que se comparan | regla 4; T3, G5 |
| S27-24 | La rama parte de la de P-105 | FASE 0 paso 4; §7.1 |
| S27-25 | El PR incluye los datos del corte vigente | T4 |
| S27-26 | El PR se mergea después del PR del refresh del 2026-12-28 | §1; §7.1; §10 punto 6 |
| S27-27 y S27-28 | Cuentan las dos votaciones en general de un proyecto; los tratados quedan fuera; la página dice las dos cosas | `<ESP>` §1 y §4; T5 |
| D42, D52 y D53 | La terminación no se publica como «tema» ni se le inventa una glosa | `<ESP>` §3; rol `pantalla` de los auditores |
| v26 §12 | Ninguna captura se modifica; los intermedios no se versionan (D24); nadie ni nada publicado desaparece (D66 y D70); `sin_registro` no se imputa | 🔒1 y 🔒2; T3, G6 |
| v26 §12 | `10_utils.R` sin dependencias; un paso nuevo se registra en cuatro sitios | 🔒3; no hay paso nuevo (S27-22) |
| v26 §12 | Calibrar un arnés antes de creerle, y declarar el volumen; un arnés en verde no cierra un pendiente (A106, A108, A125) | H4; T2; FASE R |
| v26 §12 | Un auditor supera su control antes de que su veredicto cuente; construye el suyo (A112) | `<A>/50_auditores_p94.md`; FASE R paso 2 |
| v26 §12 | Las cifras del veredicto temático son del corte 2026-08-12 y se remiden | `50_decisiones_p94.md`; T3 |
| v26 §12 | `git` con `-C` y ruta absoluta, `gh` con `-R`, `git add` acotado | `gh` y `git add`, §0 y §0.2. **Desviación declarada:** sin `-C`, porque la sesión corre en la raíz, el testigo lo comprueba y una ruta absoluta no puede ir al log |
| v26 §12 | No rebasear ni borrar `fix/encargo-a-derivacion-y-barrido`; `main` sin escrituras automáticas | 🔒5 y 🔒6 |
| v26 §12 | Medir qué arrastra una rama antes de mergear | §10 punto 6 |
| v26 §12 | `sellar()`, `leer_sellado()`, `validar_corte()` y `DIRECTORIOS_CRUDO` no se tocan; R es el único lenguaje | 🔒3; §0 |
| v26 §12 | `20_insumos/territorio/` no lo commitea el bot; `DIRECTORIOS_CRUDO` no crece | 🔒1 y 🔒3 |
| v26 §12 | El estado de un PR se lee con `gh api`, no con `gh pr list` | §7.1 |
| v26 §12 | Remedir si cambia la fecha (A116); ninguna cifra heredada se da por vigente | H1 a H6 |
| v26 §12 | No afirmar que varios defectos comparten causa sin medirlo (A113); un falso positivo se mide antes de cerrarlo | FASE R pasos 2 y 8 |
| v26 §12 | Versión normativa sin transcribir su encabezado | la de `<PROT>` se leyó en la sesión redactora; la ficha la escribe |
| v26 §12 | Una fuente nueva se agrega a la lista de autorizados | no aplica: los patrones vigentes (`40_salidas/json/*.json`, `docs/data/*.json`) cubren los grupos; lo comprueba el gancho en cada push |
| v26 §12 | `checkout` que cruza un versionado (A109); carpeta montada (A118); inventario en un clon (A124); merge de un PR de refresh; agrupar pendientes (A115); tarea que depende de una decisión del mismo mensaje; abrir diciendo qué se leyó | no aplica a la corrida: son de la sesión redactora o del titular |
| v26 §12 | No eludir Cloudflare ni escribir al Senado; historial de integrantes; captura definitiva de un año; knowledge base; hashes de v24; equivalencia con `deparse()` | no aplica: no hay descarga, fuente, captura ni normativo en juego |
| 🔒 | Sin atribución; ningún dato personal en el repositorio; rutas relativas | §0; 🔒7 a 🔒9 |

## 3. Invariantes (🔒)

Los lee `<S invariantes>`. Su esperado completo es:

`crudo 0 / publicado antes 0 / pipeline 0 / insumos 0 / fuera de alcance 0 / main igual 0 / rama de la sesion 24 e965649 / atribucion 0 / rut 0 / rutas absolutas 0 / raya larga 0 / config igual / encargo igual`

| 🔒 | Qué y por qué | Clave |
|---|---|---|
| 1 | Ninguna captura cambia | `crudo` |
| 2 | Ningún JSON ya publicado cambia | `publicado antes` |
| 3 | De `10_utils/`, `30_procesamiento/`, el orquestador y los workflows solo cambian el módulo nuevo, el paso 39 y `verificacion.yml` | `pipeline` |
| 4 | Los anexos depositados y el encargo quedan intactos, también sin commitear | `insumos` y `encargo` |
| 5 | `main` no se mueve en la estación, y ningún commit del encargo llega a `origin/main` | `main` (la segunda cifra cuenta los que llegaron) |
| 6 | La rama de la sesión 24 sigue donde estaba | `rama de la sesion 24` |
| 7 | Sin atribución a la herramienta, ni en mensajes ni en identidades | `atribucion` |
| 8 | Ninguna línea nueva trae la forma de un RUT | `rut` |
| 9 | Sin rutas absolutas en código, sin raya larga en las líneas nuevas | `rutas absolutas` y `raya larga` |
| 10 | Los commits solo cambian el ALCANCE, y la configuración global de git no cambia | `fuera de alcance` y `config` |

Se corre en FASE R y, además, al cierre de T1 a T5 y antes de cada push.

## 4. FASE −1 y FASE 0

**FASE −1: permisos ejercidos** (el titular presente aprueba cada diálogo con la opción que vale para la sesión). Una llamada por forma, en este orden:

1. **Testigo,** la primera que escribe:
   `bash -c 'test "$(git rev-parse --show-toplevel)" -ef . && test -f 00_run_all.R && test ! -e 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/50_log.md && test "$(ls "${TMPDIR:?}" | grep -c "^p94_")" = 0 && printf "testigo p94\n" > "${TMPDIR:?}/p94_testigo.txt" && echo raiz_ok'`,
   esperado `raiz_ok`. Con otro valor hay restos de una corrida anterior o la carpeta es otra: regla 1, sin log.
2. `bash -c 'TZ=America/Santiago date -Iseconds'`, que será `dato: inicio` de esta fase, y `bash -c 'pwd; printf "%s\n" "${TMPDIR:?}"'`, a la terminal.
3. Las herramientas de lectura y de edición, sobre el testigo (cambia `testigo p94` por `testigo p94 editado`), y la de escritura, que crea `p94_lecturas.txt` en el temporal con las lecturas previas.
4. `git fetch origin`; `<S estado>` y `<S partida>` (sus valores se miden otra vez en FASE 0).
   Después, un subagente mínimo, de tipo general: escribe `p94_sub.R` en el temporal con `cat("sub ok\n")`, lo corre con `Rscript --no-init-file` y devuelve la salida. Es la forma de los auditores, y cuenta en los 8.
5. `git push --dry-run origin HEAD:refs/heads/feat/p94-proyectos-por-comision`, esperado `[new branch]` en su salida: no publica nada.
6. Las formas que la parte desatendida usa después, sin efecto: `gh workflow view verificacion.yml -R tomgc/transparencia_legislativa_chile`; `gh api 'repos/tomgc/transparencia_legislativa_chile/pulls?per_page=1' --jq length`; `<S ci 04ed983 1>`, esperado `sin corrida`, que es también el control negativo de T6; `git apply --check 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sitio_p94.txt` y lo mismo con `50_textos_p94.txt`; `Rscript --no-init-file "$HERRAMIENTAS_DEV_PATH/encargos_autonomos/98_indexar_encargos.R" --modelos`; y las dos formas de T4 sobre el temporal, `mkdir -p "${TMPDIR:?}/p94_copia"` y `cp "${TMPDIR:?}/p94_testigo.txt" "${TMPDIR:?}/p94_copia/"`.

`gh workflow run`, `gh pr create` y `git apply` sin `--check` no se pueden ejercer sin efecto: los dos primeros los autoriza el mensaje de lanzamiento, y el tercero solo escribe rutas del ALCANCE; si la herramienta los bloquea, reglas 7 y 10. La hora otra vez, para `dato: fin`.

**FASE 0,** en este orden:

1. Crea `<LOG>`: la ficha (§9) con `inicio`, el título `# Log: p94_proyectos_por_comision`, el encabezado (§8), `## J. Juicio` con `(lo rellena FASE L)`, `## Registro por fase`, la sección `### FASE −1: permisos ejercidos` (cerrada) y `### FASE 0: log, punto de retorno e hipótesis` (abierta).
2. **H1,** `<MEDIR>` de `<S estado>`, esperado
   `repo transparencia_legislativa_chile / rama de partida si / p105 cerrado 1 / sin publicar 0 / sin bajar 0 / rama local 1 / rama remota 1 / stash 0 / staging 0 / arbol 0 / insumo e965649 / d73 0`.
   La rama de partida es la de P-105 o, si su PR ya se mergeó, `main`.
3. **H2,** primero los dos archivos que miden a los demás, `git hash-object 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_partida_p94.txt 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh`, esperado
   `f3602ffa8f9bd593dd6aac60765fd67e3a0fe6a4 / cfa67f9c5d2dbfc58bc6ec31abafa4a9025e98f6`; después `<S partida>`, esperado `iguales 22 | distintos 0 | nuevos que ya existen 0`.
4. La rama y el depósito: `git switch -c feat/p94-proyectos-por-comision`. `<MEDIR>` de `<S evaluacion>`, esperado `evaluacion por versionar | calces 0` o, si ya está versionada o no existe, `evaluacion: nada que versionar` (se escribe el que corresponde a lo que dio `git status`). En el primer caso va primero, sola: `git add --` de esa ruta y `git commit -m "docs(evaluacion): p105_barrido_contenido" -- <ruta>`, con `<MEDIR>` de `<S mensaje>` después, esperado `atribucion 0 | docs(evaluacion): p105_barrido_contenido`; si trae una atribución, se corrige ahí mismo con un `--amend` de su mensaje. Con algún calce no se versiona: `dato:`, duda, y se sigue sin ella. Luego, `git add --` de `<EXP>/50_encargo.md` y de los diez anexos depositados, uno por uno; `git diff --cached --name-only` igual a esa lista; `git commit -m "docs(encargo): p94_proyectos_por_comision" -- <lista>`. Es una desviación declarada de `<PROT>` §2.5 paso 4 y de POLITICA §1.3.2 punto 4, que commitean solo el encargo: aquí los anexos son su especificación y su juez, y quedan versionados antes de usarse. Por lo mismo, las sondas viajan como anexos con su hash y no incrustadas (`<PROT>` §2.13.5 punto 2). `<MEDIR>` de `<S mensaje>`, esperado `atribucion 0 | docs(encargo): p94_proyectos_por_comision`: si la herramienta agregó una atribución, se corrige ahí mismo con un único `git commit --amend -m "docs(encargo): p94_proyectos_por_comision"`, y se mide otra vez. Después, `<S fijar>`: `inicial` es `hash_inicial`. Sus valores y el anexo de auditoría pasan a la ficha.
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

   Después corre, sin `<MEDIR>`, `bash -c 'Rscript --no-init-file "$HERRAMIENTAS_DEV_PATH/encargos_autonomos/sonda_entorno.R" --variables=HERRAMIENTAS_DEV_PATH,CLAUDE_CODE_EFFORT_LEVEL,CLAUDE_CODE_SUBAGENT_MODEL --esperado=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_0_entorno_esperado.txt > "${TMPDIR:?}/p94_entorno.txt" 2>/dev/null; grep -E "^(r|claude|var[.]|difiere)" "${TMPDIR:?}/p94_entorno.txt"'`, cuyas líneas van como `dato:`, y `<MEDIR>` de `tail -n 1 "${TMPDIR:?}/p94_entorno.txt"`, esperado `comparadas: 9 | difieren: 0`. Una diferencia en `var.CLAUDE_CODE_EFFORT_LEVEL` es `dato:` y duda. Si `var.CLAUDE_CODE_SUBAGENT_MODEL` trae un modelo, el de los auditores es ese: `dato:`.
6. **H4,** `<MEDIR>` de `<S arneses>`, esperado
   `50_verificar_registro_pasos rc 0 1 limpios, 0 con fallas / 50_verificar_refresh_p113 rc 0 1 limpios, 0 con fallas / 50_verificar_barrido_contenido rc 0 1 limpios, 0 con fallas / 50_verificar_grupos_p94 no existe`;
   y **la prueba dispara en esta máquina,** `<S aceptacion control --modulo=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_modulo_defectuoso_p94.R>`, esperado `casos: 44 | fallas: 31 | rc 1 | prueba igual`.
7. **H5, la corrida base:** `<MEDIR>` de `<S clon antes>`, esperado `corrida antes rc 0 | 7 pasos ejecutados, 0 saltados | capturas descargadas 0`. Tarda unos minutos; sus JSON son el «antes» de T3. Si la corta el límite de tiempo, el reintento usa el nombre `antes_2`, y T3 lo pasa en `--antes`.
8. **H6, la compuerta de P-105 responde:** `<MEDIR>` de `<S compuerta>`, esperado `COMPUERTA DE CONTENIDO: PASA | rc 0 | archivos 1981 | bytes 564578709`. Es el «antes» de T4. Con `PASA | rc 0` y otros números, no detiene: `dato:`, y T4 usa los obtenidos (P-105 pudo versionar algo más).
9. Cierra la sección con sus rótulos (§8).

## 5. Tareas

### Grafo

La línea del encabezado del log es, literal: `- **Grafo:** T2 requiere T1; T3 requiere T1 y T2; T4 requiere T3; T5 requiere T4; T6 requiere T1, T2, T3, T4 y T5`.

### Forma común

Sección `### FASE Tn: <título>`, con `dato: inicio`, los catorce rótulos de §8 y `dato: fin`. En cada una: (1) lo propio, hasta que el **criterio** pasa con `<MEDIR>`; (2) regresión, si tocó código: `<MEDIR>` de `<S arneses>`, esperado el de H4 en T1 y, desde T2, el mismo con `50_verificar_grupos_p94 rc 0 1 limpios, 0 con fallas` al final; (3) `<MEDIR>` de `<S alcance Tn>`, esperado `fuera 0 / rutas <cuántas cambió> / encargo igual`; (4) el commit, con `<S mensaje>` después (`atribucion 0` y su asunto), y `<MEDIR>` de `<S invariantes>`, esperado el de §3; (5) la sección cerrada. `Subagentes: 0` en T1 a T6. En T3 el criterio va después del commit, porque el clon copia lo commiteado.

### T1: el cálculo

`10_utils/10_grupos_boletin.R`, contra `<ESP>` §1 a §5. Lee `<ESP>` completa antes de escribir la primera línea.

**Criterio:** `<S aceptacion t1>`, esperado `casos: 44 | fallas: 0 | rc 0 | prueba igual`. *Calibrado:* contra el módulo defectuoso falla (H4), y con la implementación de referencia pasa. `<S fallas t1>` lista lo que falta.

**Commit:** `feat(grupos): agrupa los proyectos por la comision donde parten y cuenta su votacion en general (P-94)`.

### T2: el arnés

`50_documentacion/andamios/50_verificar_grupos_p94.R`, contra `<ESP>` §7. No copia `<PRUEBA>` ni lee el expediente: la prueba es el juez de esta corrida; el arnés es lo que cuidará el cálculo en cada PR.

**Criterio, en dos partes.** (a) `<MEDIR>` de `Rscript 50_documentacion/andamios/50_verificar_grupos_p94.R | tail -n 1`, esperado `casos: <n> | fallas: 0`, con `<n>` de 25 o más (el número que ya se vio en el desarrollo). (b) **El arnés se ve fallar:** siete copias del módulo en el temporal, cada una con una rotura hecha a mano y nada más (su `diff` contra el módulo va al log), y sobre cada una `<MEDIR>` de `Rscript 50_documentacion/andamios/50_verificar_grupos_p94.R --modulo="${TMPDIR:?}/p94_rota_<k>.R" > "${TMPDIR:?}/p94_rota_<k>.txt" 2>&1; echo "rc $?"; tail -n 1 "${TMPDIR:?}/p94_rota_<k>.txt"`, esperado `rc 1 / casos: <n> | fallas: <k>`, con el mismo `<n>` y `<k>` de 1 o más: un `rc 1` sin esa línea es un arnés que se cayó, no uno que detectó. Las roturas: entran todas las votaciones; no se mira la fecha; las ausencias cuentan como emitidas; alcanza la mitad exacta; se comparan nombres completos de comisión; la comisión del Senado se suma a la de la Cámara; y los votos sin tendencia se pierden. El log lleva la tabla `| rotura | casos que fallan | rc |`.

**Commit:** `test(grupos): arnes de los proyectos por comision (P-94)`.

### T3: el paso 39 y el control en cada PR

El bloque nuevo del paso 39, contra `<ESP>` §6, y el arnés en `verificacion.yml`, contra §7: un paso más, con `if: always()`, como los vigentes. El encabezado del paso 39 nombra las salidas nuevas.

**Commit:** `feat(consolidar): publica los proyectos por comision (P-94)`.

**Criterio, después del commit:** (a) `<MEDIR>` de `<S clon nuevo>`, esperado `corrida nuevo rc 0 | 7 pasos ejecutados, 0 saltados | capturas descargadas 0`; (b) `<MEDIR>` de `<S aceptacion t3 --clon="${TMPDIR:?}/p94_clon_nuevo" --antes="${TMPDIR:?}/p94_clon_antes/40_salidas/json">`, esperado `casos: 52 | fallas: 0 | rc 0 | prueba igual`. G5 compara cada celda con las cifras de la sesión redactora y las vuelve a contar desde los perfiles publicados; G6 comprueba que ningún otro JSON cambió. *Calibrado:* con la implementación de referencia pasan los 52. Una reparación usa un clon con otro nombre (`<S clon nuevo_2>`).

### T4: los datos del corte vigente

Los archivos salen del último clon de T3 que pasó, copiados y nunca escritos a mano: `mkdir -p 40_salidas/json/grupos docs/data/grupos`, y `cp` de `indice_grupos.json` y de `grupos/*.json` desde `40_salidas/json/` y desde `docs/data/` del clon a la misma ruta del repositorio.

**Criterio:** (a) `<MEDIR>` de `<S datos <clon>>`, con el último clon que pasó (`nuevo`, o `nuevo_2`), esperado `iguales 60 de 60 | en el repositorio 60`; (b) después del commit, `<MEDIR>` de `<S compuerta>`, esperado `COMPUERTA DE CONTENIDO: PASA | rc 0 | archivos <a> | bytes <b>`, con `<a>` igual a los de H6 más 60, y `<b>`, a los de H6 más los que da `<S peso>`; los dos se calculan con `<S peso>` antes de medir. Si detiene, es regla 11: ningún detector se toca aquí.

**Commit:** `data(grupos): proyectos por comision al corte 2026-12-24 (P-94)`.

### T5: la pantalla y los documentos

La pantalla la aprobó el titular y los textos los escribió la sesión redactora; viajan en dos parches. Se instalan, no se redactan. **Desviación declarada** de `<PROT>` §2.1 («Texto normativo»): `CLAUDE.md` y `README.md` van por parche y no por ancla, porque FASE 0 comprueba que son los mismos archivos que leyó la sesión redactora. La fecha 2026-12-24 que traen los textos es la de la decisión, y no se rehace al ejecutar.

1. `git apply --check 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sitio_p94.txt` y, si sale sin error, el mismo comando sin `--check`; después, lo mismo con `50_textos_p94.txt`. Si un `--check` falla, regla 11: ningún fragmento se aplica a mano.
2. **Criterio:** `<S textos>`, esperado `textos iguales 5 de 5`. *Calibrado:* antes de instalar da `0 de 5`, con los cinco nombres.
3. **Lectura:** el diff de cada documento contra lo que T1 a T4 dejaron de verdad (nombres, rutas, comandos, cifras) y contra las reglas escritas en ese archivo. Una frase falsa se corrige en un commit aparte, `docs(grupos): <qué>`, y va al registro como `texto_instalado_impreciso`; desde ahí, el esperado de `<S textos>` descuenta ese archivo.
4. **La pantalla y los datos se entienden:** cada clave de JSON que lee el código nuevo de `docs/index.html` existe en `docs/data/indice_grupos.json` y en los `grupos/*.json`. Se comprueba con una lectura del código y un recuento en R sobre los 30 archivos, que va al log.

**Commit:** `feat(sitio): seccion de proyectos por comision, con su decision D73 (P-94)`.

### T6: verlo correr en GitHub

1. `git fetch origin`; `<MEDIR>` de `<S remoto>`, esperado `origin/main avanzo 0 | rutas del alcance 0` (otro valor: regla 8); y `<S invariantes>` en verde sobre `HEAD`.
2. `git push -u origin feat/p94-proyectos-por-comision`. Si el gancho `pre-push` rechaza, se corrige lo que nombra en un commit nuevo; nunca se salta.
3. `gh workflow run verificacion.yml -R tomgc/transparencia_legislativa_chile --ref feat/p94-proyectos-por-comision`.
4. **Criterio:** `<MEDIR>` de `<S ci <hash corto de HEAD>>`, esperado `corrida completed success / arneses 4 limpios, 0 con fallas / COMPUERTA DE CONTENIDO: PASA | archivos <a> | bytes <b>`, con `<a>` y `<b>` los de `<S compuerta>` sobre `HEAD`. Con `sin corrida`, `corrida en curso` o `registro todavia vacio`, la misma llamada otra vez, hasta tres en total; agotadas, regla 7.

Un job rojo se corrige aquí, con commits `fix(ci): <qué>` y dentro del tope de 3 intentos. Si lo que falla es un arnés anterior o el barrido de P-105, fuera del ALCANCE, T6 se congela sin gastar intentos y el PR no se abre. Si cayó antes del primer arnés (instalación, descarga del repositorio), no es del código: se relanza una vez sobre la misma versión, no gasta intento y se espera con `<S ci <hash> 540 otra>`, que pasa por alto la corrida anterior: hasta tres llamadas, y ninguna más después de que la nueva dio su resultado.

## 6. FASE R

Corre siempre. La sección `### FASE R: auditoría y reparación` lleva, en orden:

1. **Inventario** de afirmaciones auditables (`R-01`, ...), derivado del log y escrito en `<A>/50_r_inventario.txt` **antes** de auditar: una por criterio, por cifra, por 🔒, por decisión autónoma, por texto de T5 («no contradice el resto del archivo ni lo construido»), por la afirmación central, «cada cifra publicada es la que sale de las capturas crudas», y una por cada requisito de `<ESP>` §2 a §7 que `<PRUEBA>` no mide.
2. **Re-derivación independiente.** Cada afirmación, con un comando distinto del que la produjo; las filas de texto, leyendo el diff de cada archivo contra `hash_inicial`. La afirmación central y los textos los re-derivan **dos auditores:**
   - `<S auditor 1 cifras <clon>>` y `<S auditor 1 pantalla <clon>>`, con el último clon que pasó T3, arman sus carpetas (esperado: `archivos <n>` y ningún mensaje de carpeta incompleta). Dos subagentes a la vez, de tipo general, en el modelo y el esfuerzo de la sesión. Cada uno recibe el texto completo de `<A>/50_auditores_p94.md`, su rol y la ruta de su carpeta. **No reciben** este encargo, el log, el módulo, el arnés, `<PRUEBA>` ni `<A>/50_esperado_p94.txt`.
   - Apenas llega, la respuesta se guarda en `<A>/50_r_auditor_<ronda>_<rol>.txt`, con las rutas del temporal ya reemplazadas por `<carpeta>`; después, su `md5` va al log.
   - El rol `cifras` cuenta solo si vio su comparación detectar la cifra que alteró a propósito. Si no, se relanza una vez, con la carpeta de la ronda siguiente.
   - Su retorno es hipótesis: el orquestador reproduce cada hallazgo con un comando propio. Uno que no se reproduce se registra y no se repara.
3. **Invariantes:** `<S invariantes>`, esperado el de §3; PASA o FALLA por fila.
4. **Alcance global:** la clave `fuera de alcance`; `<S alcance todas>`, esperado `fuera 0 / rutas 0 / encargo igual`; y `<S remoto>` después de un `git fetch origin`.
5. **Regresión completa:** `<S arneses>`, `<S aceptacion r ...>` con las opciones de T3, `<S datos ...>` y `<S textos>`, con sus esperados.
6. **Control positivo:** `<S plantados>`, esperado `rut 1 / atribucion 1 / raya 1 / alcance 2 / encargo igual distinto`. El del auditor de cifras es su cifra alterada; el de la prueba, H4; el del arnés, las siete roturas de T2.
7. **Severidad.** **BLOQUEA:** gobernanza de datos, un 🔒 en FALLA, alcance violado, código que reconoce la prueba, o una cifra publicada que un auditor refuta con evidencia reproducida (regla 4). No se repara. **REPARA:** un defecto propio dentro del ALCANCE: un texto falso, un error de la pantalla que la rompe, un requisito de `<ESP>` que el código no cumple y la prueba no mide. **ADVIERTE:** lo que no toca la meta, una opinión sobre el diseño aprobado o lo que no se puede medir aquí.
8. **Ciclo de reparación, máximo 2.** Por cada REPARA: el caso entra **primero** al arnés, si es del cálculo, y se lo ve fallar; causa raíz; corrección quirúrgica; el arnés y `<PRUEBA>` pasan; commit `fix(auditoria): R-NN <hallazgo>`; y la reverificación, con el mismo comando que lo mostró y con uno distinto. Si cambia lo que se publica, un clon nuevo después de ese commit y los datos en otro, `data(grupos): R-NN <qué>`. Cerrado el ciclo: los pasos 3 a 5 otra vez, los cuatro pasos de T6 sobre la versión nueva y cada rol con un hallazgo reparado otra vez, con un subagente nuevo (`<S auditor <ronda> <rol> <clon>>`). Agotados los subagentes de §0.2 punto 6, un rol sin cubrir queda sin cubrir.
9. **Prohibiciones:** ajustar un criterio, un esperado o un caso para que pase; ampliar un ALCANCE; tocar un 🔒; editar evidencia escrita; reparar un BLOQUEA.
10. **Salida:** la tabla `id | afirmación | comando de re-derivación | esperado | obtenido | severidad | acción | commit | re-verificación` (sin hallazgo, la severidad dice `ninguna`); la tabla de los auditores, `ronda | rol | volumen recorrido | control propio | hallazgos | veredicto`; y el veredicto global: `APROBADO`, `APROBADO CON ADVERTENCIAS`, `OBSERVADO` o `BLOQUEADO`. **Los auditores pasan** solo si, en la última ronda de cada rol, el auditor quedó cubierto y dijo PASA, o si cada hallazgo suyo no se reprodujo, quedó en ADVIERTE con su razón o quedó reparado y reverificado en el último ciclo. Si no pasan, el veredicto es `OBSERVADO`.

## 7. FASE L

Corre siempre, también con tareas congeladas. No lleva sección `###` propia. Los nueve pasos de `<PROT>` §2.8:

1. **Árbol:** primero, el encabezado `## Cierre` con la herramienta de edición; después, `<MEDIR>` de `<S alcance todas>`, esperado `fuera 0 / rutas 0 / encargo igual` más el residuo declarado; otra cosa se anota y no se limpia.
2. **`## Cierre`,** con los trece puntos numerados y estos rótulos: `Resumen de la sesión`, `Inventario de commits` (de `git log <hash_inicial>..HEAD --oneline`), `Tabla de auditoría` (referencia a FASE R), `Verificación de invariantes` (una línea por 🔒, `   - 🔒<n>: PASA, <evidencia>`), `Decisiones del usuario registradas`, `Estado de cifras/datos críticos`, `Dudas y pendientes consolidados` (líneas `- duda: ` en la columna 0, con su pregunta cerrada), `Registro de errores` (la tabla de §9), `Notas para el revisor`, `Estado de cierre`, `Calidad del encargo`, `Fricciones de entorno` e `Intervenciones y tiempos` (líneas `- intervencion: ` en la columna 0: una sola por los diálogos de FASE −1 y FASE 0, más una por cada denegación; inicio, fin, duración, suma de las duraciones de las fases y compactaciones). **Sondeo del protocolo:** por cada regla que costó más de una llamada, si evitó un riesgo real; un «no» es una fila `protocolo`.
3. **Bloque J:** antes, `git rev-parse --short HEAD` da `hash_final`. Los quince campos de §8, copiados del detalle.
4. **Ficha:** `fin`, `hash_final` y las demás claves, copiadas del detalle; ninguna `null` (lo que no se mide, `no_medible`); `push: "autorizado"`.
5. **Validación:** `<MEDIR>` de `Rscript --no-init-file "$HERRAMIENTAS_DEV_PATH/encargos_autonomos/98_indexar_encargos.R" --repo=. --validar=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/50_log.md 2>/dev/null; echo "rc $?"`, esperado `valida 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision / rc 0`. Con `1`, se corrige desde el detalle, hasta dos veces (el validador muestra primero las claves nulas o ausentes y, sin ellas, los valores que no cuadran); si persiste, o con `2`, `ficha: no validada (<causa>)` y se sigue.
6. **Privacidad:** `<MEDIR>` de `<S privacidad>`, esperado `archivos <n> / rut rc 1 / rutas rc 1 / correo rc 1`. Un calce se reemplaza por un conteo y se declara. Una lectura confirma que ningún anexo trae filas de datos ni nombres.
7. **El archivo:** `<S log>`, sin pre-registro. Primera línea `---`; termina en salto; `^### FASE` igual a 9 (FASE −1, FASE 0, T1 a T6 y FASE R); `^esperado:` más `^- faltante: esperado de` igual a `^obtenido:`; `^## J` igual a 1; `sin_medir: 0`. Lo que falte va como `- faltante: <qué>`. Desde aquí el log no se edita.
8. **Índice y commit:** `git add --` del log y de cada `.txt` de `<A>` que el encargo creó; `Rscript --no-init-file "$HERRAMIENTAS_DEV_PATH/encargos_autonomos/98_indexar_encargos.R" --repo=. --escribir`; `git add --` del índice; `git diff --cached --name-only` igual a esa lista; `git commit -m "docs(log): p94_proyectos_por_comision" -- <lista>`.
9. **Estado de cierre:** qué quedó commiteado, qué no se publica y qué queda al titular, con el hash de `docs(log)`, que va solo al reporte.

### 7.1 Publicación (después de FASE L; va al reporte, no al log)

- `git fetch origin` y `<S remoto>` (regla 8).
- **El último push:** `git push origin feat/p94-proyectos-por-comision`, solo si 🔒5, 🔒7 y 🔒8 están en PASA y `<S privacidad>` dio sus tres `rc 1`. Si no, nada más se publica y el reporte lo dice primero.
- **El PR se abre solo si** T1 a T6 están completadas (T6 puede faltar por la regla 7), el veredicto es `APROBADO` o `APROBADO CON ADVERTENCIAS`, los auditores pasan y los 🔒 están en PASA: `gh pr create -R tomgc/transparencia_legislativa_chile --base main --head feat/p94-proyectos-por-comision --title "feat(sitio): proyectos por comision, con como voto cada tendencia (P-94)" --body-file "${TMPDIR:?}/p94_pr.md"`. El cuerpo, sin atribución, dice qué agrega, qué mide y qué no, el resultado de los auditores, cómo se comprueba y, en su primera línea: `Mergear después del PR del refresh del 2026-12-28`, seguido de ` y del PR de P-105.` si ese sigue abierto, o de un punto si ya se mergeó. Si sigue abierto, dice también que este incluye sus commits hasta que se mergee.
- `<S ci <hash de docs(log)>>`: el resultado de la corrida del PR, al reporte. El estado del PR se lee con `gh api repos/tomgc/transparencia_legislativa_chile/pulls/<n>`.

## 8. Plantilla del log

Ficha (§9), título, encabezado, `## J. Juicio`, `## Registro por fase` con sus nueve secciones y `## Cierre`. Encabezado, una línea cada uno: meta; fecha; repo y rama; `EXPEDIENTE:` y `ORIGEN:`; ENTORNO; `EJECUCIÓN:` y `ESTIMACIÓN:`, y la orquestación real; `AUDITORÍA DE REDACCIÓN:`; la línea `- **Grafo:**` de §5, la única que nombra tareas con `T<n>`; plan de concurrencia (`auditores: 2 simultáneos, por ronda; el pipeline corre en FASE 0 y otra vez con el paso 39 nuevo, nunca a la vez`); y topes. Ningún log de otro expediente se lee como modelo.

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

Una tarea que cerró sin commit va `T6 completada (sin commit)`. En «Ejecución», «Opus» es el nombre histórico de los subagentes en el modelo del orquestador: aquí cuenta a todos, y `<M>` es 8.

## 9. Ficha del log

```yaml
---
expediente: 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision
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

`auditoria_redaccion` sale del anexo: `bloquea`, `corregir` y `menor` suman las líneas `- Ronda N:`. `resultado_meta` es `cumplida`, `parcial` o `no_cumplida`, igual al del J. `tareas` cuenta T1 a T6. `reparados` es el número de commits `fix(auditoria)`. `invariantes.total` es 10. `estimacion_min` es `sin_base` y `desvio_estimacion`, `no_medible`. `duracion_activa_min` es la suma de las fases (`dato: inicio` a `dato: fin`), o `no_medible` con una fila de tipo `pausa`. `inicio` es el de FASE 0, así que la duración activa, que suma FASE −1, puede superar a la duración. `intermedios` es 0. `fases` es una lista: `[]`, o `["T1", "FASE R"]`, y `n` es su largo. `intervenciones_humanas` es el número de líneas `- intervencion: `, y `espera_humana_min`, `no_medible`.

**Registro de errores,** una sola tabla con este encabezado (sin eventos, una fila cuya primera celda es `ninguno`):

`| id | origen | tipo | fase | cita | que_ocurrio | que_debio_decir | costo | escapo_a | patron | gatillo | regla_propuesta |`

Ids `EP-NN`, `DE-NN`, `DP-NN` y `FE-NN`. `origen`: `ejecucion`, `encargo`, `protocolo` o `entorno`. `tipo` de `encargo`: `premisa_refutada`, `residual_disparada`, `alcance_insuficiente`, `ambiguedad_interpretada`, `insumo_faltante`, `paso_inejecutable`, `texto_instalado_impreciso` o `costo_desproporcionado`; de `ejecucion`: `lectura_agrupada`, `medicion_en_tanda`, `medicion_sin_preregistro`, `cifra_sin_medir`, `comando_fuera_de_forma`, `ruta_absoluta`, `edicion_del_log`, `orden_de_pasos`, `esperado_mal_transcrito`, `ficha_invalida`, `invariante_mal_citado`, `lectura_fuera_de_insumos`, `guion_propio` u `otro`; de `protocolo`: `regla_inviable`, `regla_contradictoria`, `regla_ambigua` o `costo_desproporcionado`; de `entorno`: una palabra en snake_case, y `pausa` para una detención ajena al titular. `costo`: `ninguno`, `rehecho`, `tarea_congelada`, `llamadas_extra <n>` o `minutos <n>`. `escapo_a`, en `encargo`: `capa1`, `conformidad`, `tecnico`, `simulacion`, `segunda_ronda`, `no_detectable` o `ninguna_capa_lo_cubre`; en los demás, `no_aplica`. `patron`: `PAT-NN`, `PAT-NUEVO-<slug>` u `otro`. Toda barra dentro de una celda se escapa.

## 10. Reporte final

1. Primera línea: la salida de `ls -l <LOG> && wc -l <LOG>` y el hash de `docs(log)`.
2. Si algo quedó congelado, si una cifra no coincidió, si los auditores no pasaron o si el PR no se abrió: qué y por qué, antes de todo lo demás.
3. El bloque J, copiado tal cual.
4. El PR (número y dirección) y su corrida; los hashes; la tabla de los auditores, con su volumen; las decisiones autónomas donde `<ESP>` callaba; los restos del temporal (`ls -d "${TMPDIR:?}"/p94_*`), que retira el titular.
5. Lo que falló o sorprendió; si nada, decirlo.
6. Para el titular: el merge es suyo, con commit de merge, después del PR de P-105, **del PR del refresh del 2026-12-28** y de que la sesión redactora evalúe este log. Antes del refresh, la portada mostraría sin tendencia a dos personas que los grupos cuentan en derecha. Antes, `git diff --name-only origin/main...origin/feat/p94-proyectos-por-comision` dice qué arrastra la rama. Los datos del PR son del corte 2026-12-24 y la página lo dice; el refresh siguiente los renueva.
7. **Bloque 80/20:** la salida literal de `Rscript --no-init-file "$HERRAMIENTAS_DEV_PATH/encargos_autonomos/98_indexar_encargos.R" --repo=. --resumen=<LOG> 2>/dev/null`. Si sale con otro código que 0: `bloque 80/20: no derivado (<causa>)`.
8. Última línea, literal:

   ```text
   → Sesión redactora: lee completo `50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/50_log.md` (commit docs(log) <hash>, <N> líneas) antes de evaluar y escribe su evaluación en `50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/50_evaluacion.md`. Este reporte es un resumen y no reemplaza al log.
   ```

## 11. Exclusiones

| Ítem | Por qué queda fuera |
|---|---|
| Quién firma mociones en cada grupo | no estuvo en la maqueta aprobada; es otra pregunta y otra pantalla |
| Un detalle por partido, y las votaciones particulares de cada proyecto | lo mismo; el contrato permite agregarlos después |
| Una pantalla de cada proyecto | su JSON ya se publica; exige su propia maqueta |
| Que el control de conteos vigile los grupos | un grupo solo desaparece si desaparecen sus proyectos, y eso ya se vigila (D70); la pérdida de los votos por un cambio de glosa la detiene el paso 39 (`<ESP>` §4) |
| Contar los tratados y otras «Únicas» de primer trámite | cambia la medida aprobada; es otra decisión del titular |
| Las comillas `&quot;` en ocho nombres de proyecto | vienen del corpus y ya están en las fichas; se corrigen en el paso 36, con su propia medición |
| Los 481 «Unánime» de `proyectos/*.json`, que son rechazos (fuente: `50_decisiones_p94.md`, N15) | el error viene de la glosa del detalle y es anterior; los grupos usan el resultado de `votos`. Es un pendiente nuevo, con su propia corrección en el paso 36 |
| P-2, P-54, el pipeline del Senado, P-104 y la divergencia de P-103 | diferidos del traspaso v26 §11.1, sin relación con esta meta |
| La tramitación al día | el SIL sigue detrás de una verificación para navegadores que el proyecto no elude; el rótulo declara de cuándo es |
| La guarda de locale de `50_auditar_corte_publicado.R`, las fases rojas de `50_verificar_guarda_bot.R` y `TZ` en los workflows | se verifican de otra forma (A115); siguen pendientes |
| Traspaso, backlog y `ESTADO.md` | los escribe el cierre |

## 12. Mensaje de lanzamiento

Condiciones: P-105 terminó, su PR está abierto o mergeado, y la sesión redactora evaluó su log; el depósito, y la evaluación de P-105 si está ahí, quedan **sin commitear**, porque los versiona el encargo en FASE 0, así que antes de lanzarlo no se corre `/apertura` ni `/cierre`; el titular a mano hasta que FASE 0 cierre. Se lanza antes de mergear el refresh del 2026-12-28, porque las cifras esperadas son del corte 2026-12-24. Mientras corre, nadie commitea en este repositorio. Si FASE 0 detiene, para relanzar se retiran `<LOG>`, los `.txt` nuevos de `<A>` y los `p94_*` del temporal; con la rama ya creada, no se relanza: se redacta otro encargo.

Terminal de la máquina con macOS (zsh), modo auto; sin `pull`, porque la rama local es la que dejó P-105:

```bash
cd ~/Projects/transparencia_legislativa_chile && claude --model claude-opus-5-6 --effort high
```

→ Claude Code:

```text
Ejecuta el encargo 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/50_encargo.md.
Autorizo publicar la rama feat/p94-proyectos-por-comision en origin, correr verificacion.yml sobre ella y abrir su PR contra main, con las condiciones que el encargo fija. No autorizo ningún merge.
```

## Anexo de auditoría de redacción
- Nivel: 3 (puntaje 8: C1, C4, C5, C6 y C8; según puntaje)
- Rondas: 3 de 3 (ronda 1: conformidad y criterios, técnico, simulación; rondas 2 y 3: un revisor nuevo en cada una)
- Capa 1: auditar_borrador premisas 0, cifras 0, bloques 0, bash 0, secretos 0, modelo 0, no_reejecutables 0; --anexo código 0; corrió sobre la versión que se entrega
- Decisiones de la sesión entregadas a los revisores: S27-17 a S27-25 en la ronda 1; S27-17 a S27-28 en las rondas 2 y 3
- Ronda 1: BLOQUEA 3, CORREGIR 21, MENOR 30
- Ronda 2: BLOQUEA 2, CORREGIR 6, MENOR 6
- Ronda 3: BLOQUEA 0, CORREGIR 5, MENOR 4
- Abiertos: BLOQUEA 0, CORREGIR 0, MENOR 1
- MENOR abiertos: al abrir una ficha con el teclado, el foco vuelve al comienzo de la página; es lo que ya hacen las fichas de personas, y corregirlo toca las dos
- Puntos de elección resueltos (niveles 2 y 3): 9
- Límite declarado: macOS (bash 3.2, herramientas BSD), R 4.5 o posterior, GitHub real, los auditores con subagentes y los diálogos del modo auto no se pudieron ejecutar en el contenedor (Linux, R 4.3.3); se miden en FASE −1, FASE 0 y T6. Las cifras de la ronda 1 suman a los tres revisores, con hallazgos repetidos entre ellos. Las correcciones de la ronda 3 las comprobó la sesión redactora y no un cuarto revisor
- Condición de la sesión: completa

| criterio | caso plantado | dispara | no dispara en falso |
|---|---|---|---|
| H1, `<S estado>` | un archivo sin versionar y un commit sin publicar | `arbol 1`; `sin publicar 1` | la rama de P-105 con el depósito da lo escrito |
| H2, `<S partida>` | un anexo editado y el módulo ya creado | `distintos 1`; `nuevos que ya existen 1` | `iguales 22` |
| `<S evaluacion>` | una ruta, un RUT y un correo en la evaluación | `calces 3` | `calces 0`; ya versionada, `nada que versionar` |
| H4, la prueba | el módulo defectuoso, plausible y equivocado | 31 de 44 casos | la implementación de referencia: 44 de 44 |
| T1, `<PRUEBA>` G0 a G4 | 21 roturas deliberadas de la referencia | las 21 | cuatro implementaciones independientes, 44 de 44 |
| T2, el arnés | siete roturas, en el propio encargo | se mide en T2 | se mide en T2 |
| T3, G5 y G6 | una celda alterada en el paso 39 | nombra el grupo 05 y su celda | 52 de 52 |
| T4, `<S datos>` | los archivos sin copiar | `iguales 0` | `iguales 60 de 60` |
| T5, `<S textos>` | los parches sin instalar | `0 de 5` | `5 de 5` |
| T6, `<S ci>` | con un `gh` simulado: en curso, registro vacío, fallida y `otra` | cada una con su texto | terminada en verde: el esperado completo |
| `<S alcance>` | un archivo nuevo fuera de la lista | `fuera 1` | `fuera 0` tras cada tarea simulada |
| `<S invariantes>` | los casos de `<S plantados>` | `rut 1`, `atribucion 1`, `raya 1`, `alcance 2`, `encargo distinto` | el esperado de §3 completo |
| `<S remoto>` | `origin/main` con un commit nuevo sobre el README | `avanzo 1`, `rutas del alcance 1` | `avanzo 0` |
| El auditor de cifras | un recuento hecho por un revisor, con una cifra alterada | la detecta | 2183 comparaciones, 0 diferencias |
