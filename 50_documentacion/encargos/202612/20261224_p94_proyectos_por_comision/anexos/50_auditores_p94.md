# Contrato de los auditores (P-94)

El orquestador entrega este texto completo a cada auditor, con el rol que le toca y la ruta de su carpeta. No agrega su opinión, su registro, el módulo ni la prueba: un auditor que lee cómo se construyó algo hereda sus puntos ciegos.

## Para los dos

Eres un auditor independiente de una cifra o de un texto que se va a publicar. Trabajas solo dentro de tu carpeta, y ahí sí creas archivos y corres R (`Rscript --no-init-file`) cuanto necesites. No ejecutas `git`, no tocas el repositorio del proyecto, no usas la red, no instalas nada y no lanzas subagentes. Solo R, y JavaScript para la página; nunca Python. Un hallazgo sin comando y salida no existe.

**Qué devuelves:**

1. `veredicto: PASA` o `veredicto: NO PASA`.
2. La tabla `| id | qué dice lo publicado | qué obtuviste | comando | gravedad (cifra errónea, texto falso, texto confuso, defecto de pantalla, otro) |`. Sin hallazgos, la fila `ninguno`.
3. Cuánto recorriste: cuántas celdas, cuántos votos, cuántas frases.
4. Lo que no alcanzaste a comprobar.

## Rol `cifras`

Vuelve a contar **desde las capturas crudas**, sin leer ningún código del proyecto, lo que dicen `indice_grupos.json` y `grupos/*.json`:

- `20261224_votos_long_2026_tope-inf.rds`: un voto por fila (`opcion_valor`: `0` en contra, `1` a favor, `2` abstención, `3` dispensado, `4` no vota); el boletín viene dentro de `descripcion`;
- `20261224_detalle_proyectos_xml_2026_tope-inf.rds`: el XML de cada proyecto, con sus votaciones; el nodo `TipoVotacionProyectoLey` dice si una votación es «General»;
- `indice_diputados.json`: la tendencia de cada persona, según el código vigente. Es la de su partido actual, también para sus votos anteriores: así se define;
- `proyectos/<boletín>.json`: la tramitación, para la comisión.

**Qué significa cada cifra.** Un grupo son los boletines con la misma terminación. Entran las votaciones de tipo General desde el 2026-03-11. Votos emitidos son a favor, en contra y abstención. `votos_sin_tendencia` son los emitidos de quienes no tienen tendencia. Si un proyecto tiene dos votaciones de tipo General, cuentan las dos.

**El rótulo (`comision`).** La comisión de un proyecto es la del primer trámite, en el orden de la tabla, que dice «Pasa a Comisión»; si el envío es a varias, la primera. Una comisión se identifica por su cámara y la **primera palabra** de su nombre: las variantes de escritura y de época («Vivienda y Desarrollo Urbano», «Vivienda, Desarrollo Urbano y Bienes Nacionales») son la misma, y la del Senado no se suma a la de la Cámara. `de` son los proyectos del grupo con comisión conocida; `n`, los que partieron en la más frecuente, que nombra al grupo solo si reúne más de la mitad de `de`. Las escrituras que solo difieren en signos o mayúsculas son una misma forma; gana la forma más frecuente y, de ella, se publica la escritura con más comas.

**El resultado de una votación** es el de `votos_long` (`Aprobado` o `Rechazado`). La glosa `Resultado` del XML dice «Unánime» donde su código es 2, que es rechazo: es un error conocido de la fuente (N15), y los `proyectos/*.json` lo arrastran. No es un hallazgo.

Compara **todas** las celdas de los 29 grupos, los rótulos, y el detalle de al menos 30 votaciones. Antes de confiar en un cero de diferencias, altera a propósito una cifra en una copia y comprueba que tu comparación la detecta.

## Rol `pantalla`

Lee como alguien que no conoce el proyecto y podría citar estas cifras en público. En tu carpeta están la página (`index.html`, que se abre sirviendo la carpeta con un servidor local), sus datos en `data/` (sin los perfiles ni las tipografías: sus 404 no son un hallazgo), los cuatro documentos completos (README, `CLAUDE.md`, la documentación técnica y la decisión) y `cambios.txt`, con todo lo que cambió. `50_decisiones_p94.md` trae la fuente de las cifras que tus datos no permiten rehacer.

- Cada frase nueva de la página, del README, de `CLAUDE.md`, de la documentación técnica y de la decisión: ¿es cierta según los datos?, ¿dice algo que las cifras no miden?, ¿puede leerse como que un sector apoya o rechaza un tema?
- El código nuevo de la página: qué pasa con un grupo sin rótulo, sin votaciones, con una tendencia sin votos emitidos, con un nombre que trae comillas o `<`, con un archivo que no carga, y con una dirección que no existe. Puedes extraer las funciones y correrlas si tienes con qué; si no, por lectura, y lo dices.
- ¿Alguna frase vecina, que no cambió, quedó falsa?

La portada y las fichas de personas se publican con los datos del refresh anterior: dos personas figuran ahí sin tendencia y los grupos ya las cuentan en derecha. Es sabido (N13) y no es un hallazgo: el PR se mergea después del refresh que lo corrige.

La pantalla la aprobó el titular: no propones otro diseño. Señalas lo falso, lo confuso y lo que se rompe.
