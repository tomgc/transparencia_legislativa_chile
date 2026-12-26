# Procedimiento de actualización semanal

Cómo refrescar el corpus publicado a un corte temporal nuevo. Manual, en
Positron. El pipeline NO se auto-actualiza: el corte es explícito
(`CORTE_FECHA`) para que cada refresh sea reproducible y auditable, sin drift
silencioso (la API de la Cámara crece día a día).

## Concepto: el corte temporal (`CORTE_FECHA`)

`CORTE_FECHA` (en `10_utils/10_configuracion.R`, formato `AAAA-MM-DD`) es la
fecha "as-of" del refresh. La clave de caché (`con_cache`) la usa **en vez de
`Sys.Date()`**, así que:

- Dos corridas con el **mismo** `CORTE_FECHA` reutilizan el snapshot (cache-hit),
  sin re-descargar ni cambiar conteos — reproducible entre días.
- Cambiar `CORTE_FECHA` a un corte **nuevo** genera claves nuevas → el pipeline
  re-descarga el corpus de ese corte (refresh real, controlado).

La clave codifica además el tope de extracción (`sufijo_tope`), así que un
snapshot queda identificado por `<CORTE>_<fuente>_<tope>.rds`.

## Procedimiento (semanal, manual en Positron)

1. **Respaldar el JSON vigente** (para el diff del paso 4). Copiar el directorio
   de salida actual a una ubicación temporal, p. ej. en R:
   ```r
   fs::dir_copy(here::here("40_salidas", "json"),
                here::here("40_salidas", "_json_previo"), overwrite = TRUE)
   ```

2. **Fijar el corte nuevo.** Editar `CORTE_FECHA` en
   `10_utils/10_configuracion.R` a la fecha del corte de esta semana
   (`AAAA-MM-DD`). Es el único cambio manual del refresh.

3. **Correr el pipeline completo.**
   ```r
   source(here::here("00_run_all.R"))
   run_all()
   ```
   Como el corte es nuevo, `con_cache` no encuentra snapshots previos de ese
   corte y re-descarga (roster, asistencia, votaciones, proyectos, detalle) —
   varios minutos. Si `CORTE_FECHA` no está fijada, `run_all()` se detiene al
   inicio con mensaje claro (nunca a mitad de corrida).

4. **Verificación programática de conteos ANTES de publicar.** Correr el script
   de diff comparando el JSON anterior (respaldo del paso 1) contra el nuevo:
   ```r
   source(here::here("10_utils", "10_diff_conteos.R"))
   diff_conteos_json(here::here("40_salidas", "_json_previo"),
                     here::here("40_salidas", "json"))
   ```
   (o standalone desde la terminal:
   `Rscript 10_utils/10_diff_conteos.R 40_salidas/_json_previo 40_salidas/json`).
   Imprime a consola el diff de los totales clave (perfiles, votaciones,
   mociones, split con/sin proyecto). **Revisar el diff antes de continuar:** un
   crecimiento moderado es esperado (la API acumula datos); un salto anómalo o
   una caída (menos de 155 perfiles, un perfil publicado que falta, votaciones que
   bajan en los perfiles comunes) es señal de problema: no publicar, investigar. `39` ya copia el JSON a `docs/data/` al final; el diff
   es el gate de sanidad previo a versionar.

5. **Compuerta de contenido.** Agregar los archivos del corte y barrer lo que se va a
   commitear, desde la raíz del repositorio:
   ```bash
   git add -- 20_insumos/camara 20_insumos/senado 40_salidas/json docs/data 10_utils/10_configuracion.R
   Rscript -e 'source("10_utils/10_utils.R"); source("10_utils/10_barrido_contenido.R"); quit(status = compuerta_contenido(exigir_staged = TRUE))'
   ```
   Tiene que terminar en `COMPUERTA DE CONTENIDO: PASA`. Si detiene, no hay commit:
   ver «Si la compuerta de contenido detiene», más abajo.

6. **Commit atómico con el corte en el mensaje.**
   ```
   data: refresh corte AAAA-MM-DD
   ```
   Incluir el resumen del diff (conteos nuevos vs previos) en el cuerpo del
   commit. Borrar el respaldo `40_salidas/_json_previo` (no se versiona).

## Verificación de reproducibilidad (cualquier día, sin refrescar)

Para confirmar que el corpus publicado se regenera idéntico desde los
intermedios congelados (sin re-descargar), con el `CORTE_FECHA` vigente:
```r
source(here::here("00_run_all.R")); run_all(only = 39)
```
Debe reproducir todos los perfiles idénticos salvo el timestamp `generado`.

### Después de mergear un refresh del bot, el orquestador se realinea solo (P-65)

Los intermedios de `40_salidas/intermedios/` **no se versionan** (`.gitignore`), y
el workflow commitea `10_utils/10_configuracion.R`, `20_insumos/camara`,
`40_salidas/json` y `docs/data` — **no los intermedios**. Al mergear un refresh,
`CORTE_FECHA` avanza en tu árbol pero los `.rds` locales siguen sellados con el
corte de tu última corrida local (diagnóstico de P-62).

**Desde P-65 no hay paso manual que recordar.** `run_all()` — en cualquiera de sus
formas, incluida `run_all(only = 39)` — pasa por una guarda
(`regenerar_intermedios_si_desalineados()`, invocada en `00_run_all.R`) que compara
el sello de los 6 intermedios contra `CORTE_FECHA` y, si detecta el desfase,
**regenera los pasos 32–36 antes de seguir**, anunciándolo por consola:

```
[guarda_intermedios] [WARN] Intermedios desalineados con el corte vigente (AAAA-MM-DD): 6 de 6.
[guarda_intermedios] [WARN] Regenerando los pasos 32, 33, 34, 35, 36 desde la captura
                            cruda del corte AAAA-MM-DD (cache hit, sin red).
```

Con los sellos alineados no hace nada ni imprime: es idempotente.

**No genera tráfico.** La captura cruda del corte vigente sí viene commiteada en
`20_insumos/camara/`, así que los cinco extractores dan *cache hit* (medido en
P-65: **6 de 6 cache hit, 0 llamadas a la API, ~1 s**). La guarda fuerza el caché
durante esa regeneración aunque `camara.refrescar` esté en `TRUE`.

**Cuándo falla ruidosamente, y qué hacer entonces.** Si los intermedios están
desalineados **y** falta la captura cruda de ese corte en `20_insumos/camara/`, la
guarda **no descarga por su cuenta**: se detiene con `stop()` nombrando los
archivos que faltan y los `source()` exactos a correr con red. Correrlos y
reintentar `run_all()` es todo el procedimiento.

**Sigue sin resolverse tocando `CORTE_FECHA` ni relajando `validar_corte()`.** La
guarda actúa **aguas arriba** de esa compuerta, que queda intacta: invocar el `39`
suelto (`source("30_procesamiento/39_consolidar_json.R")`) con intermedios
desalineados sigue fallando, y eso es correcto.

---

## Automatización con GitHub Actions (OPERATIVA desde 2026-07-10)

> El workflow **existe y corre**: `.github/workflows/refresh-semanal.yml`. Ese
> archivo es la fuente de verdad; lo de aquí abajo es su descripción. Hasta P-65
> esta sección seguía rotulada *"Pendiente 2 — NO EJECUTAR AÚN"* y describía como
> pseudocódigo un workflow que llevaba un mes en producción.

El mismo pipeline R, disparado por `cron`, donde lo ÚNICO que la automatización
aporta es **calcular el corte** (la fecha de hoy) e inyectarlo como `CORTE_FECHA`;
todo lo demás (extracción, consolidación, publicación a `docs/`) es el `run_all()`
ya existente.

| Qué | Cómo, en el workflow real |
|---|---|
| **Disparadores** | `cron: "0 11 * * 1"` (lunes 11:00 UTC), `cron: "0 11 * * 3"` (miércoles, corre solo si no hay rama de refresh desde el lunes) y `workflow_dispatch` manual |
| **Corte** | `CORTE=$(date +%Y-%m-%d)`, inyectado con `sed` sobre la única línea `^CORTE_FECHA <- ` de `10_utils/10_configuracion.R` |
| **Pipeline** | `Rscript -e 'source("00_run_all.R"); run_all()'` |
| **Gate de conteos** | `10_utils/10_diff_conteos.R` contra el JSON del checkout (copiado a `runner.temp` antes de correr). Si `gate == "FAIL"`, `quit(status = 1)`: el job muere **sin rama ni PR** |
| **Compuerta de contenido** | `10_utils/10_barrido_contenido.R`, dentro del paso de commit, después de validar las rutas. Barre todo lo versionado que se publica, también si el crudo no cambió. Si detiene, el job muere **sin commit, rama ni PR** (P-105, D72) |
| **Publicación** | El bot **no escribe en `main`** (P-22): commitea en `refresh/<corte>` (`git add` acotado a `10_utils/10_configuracion.R`, las rutas de `rutas_versionables_crudo()`, `40_salidas/json` y `docs/data`) y abre un PR con `gh pr create`. El titular lo revisa y mergea a mano. Si quedan refresh anteriores abiertos, el título dice cuántos y el cuerpo los nombra: se mergea el más reciente y los demás se cierran sin merge |
| **Verificación del PR** | En el PR que abre el bot, `verificacion.yml` queda pendiente hasta que alguien la aprueba en la página del PR. Aprobarla repite los arneses y el barrido; no es obligatorio, porque el refresh ya barrió lo mismo |
| **Pages** | Republica `docs/` **al mergear el PR**, no al terminar el job |
| **Credenciales** | `GITHUB_TOKEN` automático (`contents: write`, `pull-requests: write`). Sin PAT |

Diferencia con el modo manual: en Actions el corte se **calcula** en vez de
editarse a mano, y el gate de conteos puede abortar la publicación. Consecuencia
para tu copia local: el merge de ese PR mueve `CORTE_FECHA` pero **no** los
intermedios, que están gitignored — el desfase que la guarda de P-65 resuelve sola
(ver la sección anterior).

### Qué detiene el refresh y qué no (P-113)

| Situación | Qué pasa |
|---|---|
| El SIL no responde | Sigue. La tramitación se hereda de la última captura válida y el PR dice de qué corte es |
| Alguien asume por reemplazo | Sigue. Toma el distrito de la API si el insumo territorial no lo tiene |
| La fuente deja de listar a quien cesó | Sigue. Su ficha se conserva |
| La fuente entrega nombres en mayúsculas | Sigue. Se usa el nombre que daba antes para el mismo identificador |
| Más de 10 identificadores desconocidos | Se detiene: es otra numeración, no un reemplazo |
| El insumo y la API dan distritos distintos | Se detiene |
| La API responde bien pero entrega vacía la lista de sesiones, votaciones o mociones de un año con datos | Se detiene en el paso, sin guardar la captura |
| Falta un perfil, una sesión o una votación ya publicada, desaparece un cese declarado, o bajan los votos o las mociones de los perfiles comunes | Se detiene en el gate |
| Un paquete de R no queda instalado | Se detiene antes de correr y nombra el paquete |
| Un archivo que se va a publicar trae un RUT, un correo, un teléfono o un campo identificador con valor | Se detiene antes del commit y nombra el archivo y el detector, sin copiar el dato |
| Un archivo que se va a publicar no se puede mirar entero (dañado, con otro formato, con un tipo de objeto nuevo o con texto que no es UTF-8) | Se detiene antes del commit y dice el motivo |

Las decisiones están en `50_documentacion/activa/decisiones/20261223_decision_refresh_tolerante.md`.

Para comprobar un corte ya mergeado con código que no usa el pipeline: `Rscript 50_documentacion/andamios/50_auditar_corte_publicado.R`, y con `--red` también contra una muestra de la API. Sale en 1 si algo difiere.

### Si la compuerta de contenido detiene

1. En el registro del job, el paso «Commit en rama y apertura del PR» nombra el archivo y el detector (`HALLAZGO`) o el motivo (`ILEGIBLE`). Nunca trae el dato: el registro es público.
2. El job murió sin commit: ese archivo no llegó al repositorio y se perdió con el runner. Reproducir el corte en la estación, con el procedimiento manual, y mirarlo ahí, sin versionarlo. **El texto hallado no se pega** en un issue, un PR ni un mensaje de commit.
3. Si es un dato personal, el corte no se publica. El titular decide qué se hace con la fuente; el portal sigue en el corte anterior.
4. Si no lo es, se corrige el detector en `10_utils/10_barrido_contenido.R` con su caso nuevo en `50_documentacion/andamios/50_verificar_barrido_contenido.R`, en un PR. No hay lista de excepciones: habría que escribir el dato, o su hash, en un repositorio abierto.
5. Si el archivo es ilegible, la causa suele estar antes: una descarga cortada, un formato nuevo o un tipo de objeto que nadie agregó a la lista cerrada.

Para correrla a mano, sin nada en staging: `Rscript -e 'source("10_utils/10_utils.R"); source("10_utils/10_barrido_contenido.R"); quit(status = compuerta_contenido())'`. Decisión: `50_documentacion/activa/decisiones/20261224_decision_barrido_contenido.md`.

### Cambio de año (P-115)

No hay nada que hacer en enero. El año sale de `CORTE_FECHA` y el portal acumula desde 2026. Durante enero cada corrida descarga también el año anterior, que la fuente todavía puede completar; la primera captura hecha desde el 30 de enero queda como definitiva y no se vuelve a pedir. **Esa captura no se borra**: la leen todos los cortes siguientes. Decisión: `50_documentacion/activa/decisiones/20261224_decision_cobertura_anual.md`.
