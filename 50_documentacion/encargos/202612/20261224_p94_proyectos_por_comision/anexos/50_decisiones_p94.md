# Decisiones y mediciones de la sesión redactora (P-94, sesión 27)

Fuente del encargo `20261224_p94_proyectos_por_comision`. Todo se midió el 2026-12-24 sobre `04ed983`, en un clon que regeneró los intermedios desde las capturas versionadas, sin red.

## 1. Lo que se midió antes de diseñar

| # | Hecho | Fuente |
|---|---|---|
| N1 | 788 proyectos en 29 terminaciones; 663 con tramitación disponible (heredada del 2026-11-09), y los 663 dicen «Pasa a Comisión» | recuento sobre `proyectos_detalle` y `tramitacion` |
| N2 | Contando por cámara y primera palabra del nombre, los 29 grupos tienen comisión mayoritaria: 28 de la Cámara y una del Senado (37). La más ajustada es 11 de 19 (terminación 10: los otros 8 partieron en la comisión equivalente del Senado). Comparando nombres completos, 03 y 14 quedan sin mayoría: son variantes del mismo nombre | la misma tabla, contada de las tres formas |
| N3 | Dos pares de grupos comparten comisión: 09 y 15 (Obras Públicas), 07 y 16 (Constitución) | la misma tabla |
| N4 | De 1231 votaciones con boletín desde el 2026-03-11, 773 son particulares, 194 únicas, 147 de admisibilidad y 117 en general | `tipo_votacion_glosa` en `proyectos_detalle` |
| N5 | Con todas las votaciones, Hacienda da 50, 53, 59, 59 y 57 % a favor, de izquierda a derecha; con la votación en general, 32, 39, 83, 100 y 99,8 % | votos de cada tendencia en la terminación 05 |
| N6 | De las 194 «Únicas», 167 son de tercer trámite (enmiendas del Senado, por separado o en conjunto), 10 de comisión mixta, 3 de observaciones y 14 de primer o segundo trámite: 13 tratados internacionales del grupo 10, votados una sola vez y completos, y una votación de la Ley de Presupuestos (18702-05), que además tiene votaciones en general y particulares | `tramite_constitucional_glosa` en `proyectos_detalle` |
| N7 | Votaron 0 personas fuera del padrón en el periodo; 2737 votos emitidos en general son de quienes no tienen tendencia (independientes) | cruce de `votos` con `diputados` |
| N11 | Cinco personas cambiaron de militancia después del 2026-03-11; sus votos cuentan en la tendencia de su partido actual. Dos hoy son independientes, y ninguno de sus votos entra en un porcentaje. La página dice las dos cosas | `inicios_militancia` en `diputados` |
| N12 | 15 de los 102 proyectos tienen dos votaciones en general, siempre una de quórum simple y otra de quórum calificado. Cuentan las dos, y la página lo dice con su número. Otros 10 tienen una sola, de quórum especial | `quorum_glosa` |
| N13 | `docs/data/indice_diputados.json` es del refresh `6eda3fc`, anterior a la tendencia del PCCH (D68): trae a 2 personas sin tendencia que el código vigente da como derecha. El refresh del 2026-12-28 lo actualiza | comparación con una corrida de hoy |
| N14 | El rótulo de Economía se sostiene con 13 de las 25 escrituras y no es la forma más reciente: puede cambiar en un refresh sin que sea un error | conteo de formas en la terminación 03 |
| N15 | La glosa del resultado en el XML del detalle es errónea: dice «Unánime» donde el código es 2, que es rechazo (los 447 casos con voto nominal son «Rechazado» en `votos`; 8 son en general). Los grupos publican el resultado de `votos`. Los JSON de `proyectos/` ya publican 481 «Unánime» de antes: es un pendiente aparte | `resultado_valor` y `resultado_glosa` contra `votos` |
| N16 | De los 102 proyectos con votación en general, 81 partieron en la comisión que nombra a su grupo, 13 en otra (12 en una del Senado) y 8 no tienen tramitación disponible. En las terminaciones 02 y 11, ninguno de los votados partió en ella. La nota de la página lo advierte | `primera_comision` sobre los votados |
| N8 | Las 145 celdas de votos coinciden con un recuento hecho desde los perfiles publicados, que no pasan por el cálculo de grupos | script aparte |
| N9 | De 21 roturas deliberadas de la implementación de referencia, que no se entrega, la prueba detecta las 21 | corrida de la prueba contra cada copia rota |
| N10 | Con el bloque nuevo, los 947 JSON anteriores quedan iguales salvo su marca de hora, y se agregan 30 | dos corridas del paso 39 |

## 2. Decisiones

| Id | Decisión | Decide | Por qué |
|---|---|---|---|
| S27-17 | El rótulo es la comisión donde parte la mayoría, declarada como medición | titular, sobre tres maquetas | nombra un hecho y no inventa una glosa (D42, D52, D53) |
| S27-18 | La medida es la votación en general | titular, con la maqueta de la pantalla | N5: sumarlas todas esconde las diferencias y no mide el proyecto |
| S27-19 | La pantalla es la de la maqueta aprobada: lista de comisiones y ficha por comisión | titular | se instala como parche, sin rediseño |
| S27-20 | Se cuenta por la cámara y la primera palabra del nombre de la comisión, y se publica su forma más frecuente | sesión | N2 |
| S27-21 | Se publican conteos y no tasas | sesión | con conteos, quien lee ve el tamaño de cada grupo y puede rehacer la cuenta |
| S27-22 | El cálculo va en un módulo de `10_utils/` que llama el paso 39; no hay paso ni intermedio nuevos | sesión | es consolidación de tablas que el 39 ya carga |
| S27-23 | El módulo lo escribe Claude Code desde la especificación, y se compara con las cifras de la sesión redactora | sesión | dos implementaciones independientes que coinciden valen más que una revisada |
| S27-24 | La rama parte de la de P-105 si su PR no se mergeó todavía | sesión | las dos tocan `verificacion.yml` y `CLAUDE.md` |
| S27-25 | El PR incluye los datos de los grupos al corte vigente | sesión | la pantalla funciona desde el merge; el refresh siguiente los renueva, y cada archivo declara su corte |
| S27-26 | El PR se mergea después del PR del refresh del 2026-12-28 | sesión | N13: antes, la ficha de dos personas y los grupos dirían tendencias distintas |
| S27-27 | Las dos votaciones en general de un proyecto cuentan, y la página lo explica | sesión | N12; las dos son «en general» según la fuente, que es la medida aprobada |
| S27-28 | Los tratados («Única») quedan fuera, y la página lo dice | sesión | la medida aprobada es la votación en general; sumarlos es otra decisión del titular |

## 3. Lo que la sesión redactora guarda

La implementación de referencia y las 21 roturas no se depositan: se usan después, para evaluar el código entregado.

## 4. Lo que la auditoría de redacción corrigió en la pantalla aprobada

El diseño no cambió. Cambiaron estas frases y estos casos:

1. Los conteos del rótulo cuentan solo la comisión que se nombra (11 de los 19 en la terminación 10; antes sumaba la del Senado).
2. La nota explica las dos votaciones en general por quórum, con su número; que los tratados se votan de otra forma; que la tendencia es la del partido actual, y cuántos votos quedan fuera por no tenerla.
3. La ficha de un grupo sin votaciones en general advierte que puede haberse votado de otra forma.
4. Una dirección con una terminación que no existe lo dice y ofrece volver; un archivo que no carga se nombra; un quórum ausente no rompe la ficha; una tramitación sin fecha no deja un guion suelto.
5. 100 % y 0 % solo cuando son todos los votos (570 de 571 es 99 %), y el quórum especial a la vista también en una votación única: explica un rechazo con más votos a favor que en contra.
6. La cabecera dice «Comisión donde parte la mayoría», el conteo de la lista dice «en el periodo», y la nota advierte que un proyecto puede haber partido en otra comisión (N16) y que el corpus no son todos los proyectos ingresados.
7. Singular correcto cuando hay un solo proyecto con tramitación, el porcentaje en una sola línea en el teléfono, y `id` en los botones para no perder el foco del teclado al reordenar.
