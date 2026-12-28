# Evaluación: p94_proyectos_por_comision

(fuente: 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/50_log.md leído completo, 476 líneas)

**Resultado.** El veredicto `APROBADO CON ADVERTENCIAS` es correcto. Las cifras publicadas son las que calculó por su cuenta la sesión redactora, y el arnés detecta todas las roturas que se le plantaron. Lo pendiente son textos de la página y las comillas de ocho nombres, ninguna cifra.

## Lo que verificó la sesión redactora

| Qué | Cómo | Resultado |
|---|---|---|
| Los sesenta archivos publicados | comparados byte a byte con los de la simulación hecha con la implementación de referencia | iguales los 60 |
| Que salen del pipeline de la rama | corrida completa propia, sin red, en Linux con R 4.3.3 | 7 pasos; los archivos de grupos salen idénticos |
| El módulo contra la implementación de referencia | 60 corpus alterados al azar: proyectos, trámites y tendencias barajados, terminaciones unidas y otras fechas de inicio | 0 diferencias, 0 errores |
| Que el arnés sirve | 27 roturas del módulo entregado, una por regla | las 27 detectadas; la prueba de aceptación detecta 25 |
| Los anexos del encargo | comparados con el depósito | sin cambios |
| Publicado | `git fetch` y comparación | rama en `76f3650`, `main` en `04ed983`, PR #41 abierto |

Las corridas 51713811971 y 51715551244 (la del PR) y la sesión en la máquina con macOS constan solo por el registro y el reporte.

## Respuesta a las cuatro dudas

1. **¿Un aviso en las fichas cuyos votados no partieron en la comisión del título (02 y 11)?** Sí, y mejor en cada proyecto votado que no consta que partiera ahí: son 21 de 102 (13 partieron en otra comisión y 8 no tienen tramitación disponible). El titular lo aprobó el 2026-12-25 con una maqueta.
2. **¿Un aviso para los grupos con uno o dos proyectos votados?** Sí: van al final de la lista en los dos órdenes, bajo un aviso. El titular lo aprobó el 2026-12-25 con otra maqueta.
3. **¿Se corrigen los textos que serían falsos con datos que hoy no existen (R-41, R-42 y R-43)?** Sí, en la misma corrección. El de la terminación 10 puede pasar cualquier semana: hoy tiene 11 de 19.
4. **¿Se adelanta la corrección de `&quot;` (R-38)?** Sí, es P-116, con su propio PR. Los datos salen corregidos en el primer refresh posterior a su merge.

## La corrección (`anexos/50_correccion_p94.txt`)

| Hallazgo | Qué se hizo |
|---|---|
| R-39 | cada proyecto del JSON trae `comision`, con la comisión donde partió y si es la del rótulo; la ficha la nombra en los votados que no partieron en la del título y lo resume arriba |
| R-41 | si falta el archivo de un grupo que el índice trae, la página dice que no pudo cargarlo |
| R-42 | un grupo sin rótulo no repite su terminación, y la nota no afirma que haya mayoría |
| R-43 | la nota cuenta también a quien milita en un partido sin clasificar |
| R-44 | el texto de los grupos sin votación en general ya no dice «alguno» |
| R-45 | la nota dice que la tramitación la publica el Senado |

R-40 va en un commit aparte (`feat(sitio)`): los grupos con uno o dos proyectos votados, 8 de los 22 con votación al corte 2026-12-24, quedan al final de la lista. R-38 va en P-116 y R-46 no afecta lo publicado.

**Cómo se comprobó.** El arnés pasa de 50 a 55 casos, con 0 fallas, y detecta las 9 roturas que se plantaron en lo nuevo. La prueba de aceptación sigue en 52 de 52. En las 29 fichas, lo único que cambia es el campo nuevo, y los proyectos que parten en la comisión del rótulo suman lo que el rótulo declara. La página se probó con los datos de hoy y con los estados de R-41, R-42 y un proyecto sin comisión conocida, sin errores.

## Registro de errores, evaluado

| id | veredicto | origen | tipo | escapo_a | patron | accion | nota |
|---|---|---|---|---|---|---|---|
| DE-01 | confirma | encargo | premisa_refutada | conformidad | otro | ninguna | la decisión S27-25 se escribió antes de fijar el contrato y nadie la contrastó con él; lo publicado sigue el contrato |

**Defecto del encargo que el registro no trae:** los textos de R-41, R-42 y R-43 venían en el parche que el encargo mandaba instalar tal cual (`texto_instalado_impreciso`; lo debió ver la prueba en seco de la página). La sesión redactora probó la página con los datos de hoy y no con los estados que el contrato admite: grupo sin rótulo, partido sin clasificar y archivo ausente. Regla que propone: una pantalla se prueba también con un juego de datos por cada valor nulo o vacío que su contrato permite.
