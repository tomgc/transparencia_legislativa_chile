# Registro de la sesión 27: transparencia_legislativa_chile

Abierta el 2026-12-24 sobre el traspaso v26. Es la evidencia que cita el traspaso v27. Los errores del asistente están en su sección 15.

## 1. Dónde está la evidencia de cada trabajo

| Trabajo | Evidencia |
|---|---|
| P-105, barrido de contenido (PR #40) | `50_documentacion/encargos/202612/20261224_p105_barrido_contenido/`: `50_log.md` y `50_evaluacion.md`, en la rama del PR |
| P-94, proyectos por comisión (PR #41) | `50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/`: `50_log.md` y `50_evaluacion.md`, en la rama del PR |
| P-116, textos de la fuente (PR #42) | sección 2 |
| La unión de los tres PR | sección 3 |

## 2. P-116: dos textos que la fuente entrega mal

**El hallazgo.** El detalle de proyectos (`retornarProyectoLey`) escribe la glosa «Unánime» donde el código del resultado es 2, y 2 es rechazo. El portal publicaba la glosa: 481 votaciones rechazadas de 1687 figuraban como unánimes en 65 archivos de `proyectos/`. Ninguna pantalla los muestra, pero son públicos.

| Prueba de que 2 es rechazo | Resultado |
|---|---|
| Contra el voto nominal (`votos`), en las 1459 votaciones comunes | 447 de código 2 son «Rechazado» y 1012 de código 1 son «Aprobado»; 0 cruces |
| Las 34 de código 2 sin voto nominal, anteriores a 2026 | 27 no superan los votos en contra más abstenciones; 7 no alcanzan su quórum especial |
| Las 1206 de código 1 | todas con más votos a favor que en contra más abstenciones |
| Las unánimes de verdad (116) | todas de código 1 |

**El código no es universal.** En `retornarVotacionDetalle`, de la misma API, la rechazada 89288 trae 0 y no 2. Por eso se publica el resultado de la votación misma y el código solo se usa donde no hay voto nominal. Si los votos nominales desmienten un código en la mitad de sus casos o más, el paso 39 lo avisa y deja de usarlo. Se simuló que la fuente alinea los dos servicios: 0 resultados falsos y 54 sin dato.

**Las comillas.** La fuente escapa dos veces las comillas de ocho nombres de proyecto (`&amp;quot;`), y 155 fichas mostraban `&quot;`. Se abren al leer el nombre.

**Qué cambia en lo publicado.** Con las capturas del 2026-12-24 y sin red, 229 JSON por destino y solo en esos dos textos: 481 resultados y 1004 nombres. El control de conteos no mira resultados, así que el PR del bot no menciona el cambio.

**El arnés.** `50_verificar_textos_fuente.R`, 19 casos sobre la captura versionada del 2026-11-09. Detecta las 14 roturas que se le plantaron. Un revisor independiente atacó la primera versión: 0 bloqueantes, 4 por corregir y 7 menores. Los 4 se corrigieron; el más importante era el código que no es universal.

## 3. Los tres PR juntos

`main` en `04ed983`, más #42, #40 y #41 en ese orden, en una copia: se unen sin conflictos. Los cinco arneses pasan (21, 60, 19, 430 y 55 casos, 0 fallas), el pipeline completo termina en 0 sin red con sus 7 pasos, y la compuerta de contenido pasa con 2041 archivos. Con los datos regenerados quedan 0 «Unánime» y 0 `&quot;`.

**Cómo poner al día los grupos antes de mergear #41.** Sus datos son del corte 2026-12-24. El procedimiento está en el traspaso v27, sección 13, y se probó en una copia con #42 y #40 ya unidos: con el mismo corte cambia solo la terminación 10, que pierde sus `&quot;`.

## 4. Otros defectos de la fuente, medidos y sin corregir

- La votación 90166 (tipo «Otros», 2026-09-28) sale «Aprobado» con 66 votos a favor y 72 en contra. Viene así de la fuente.
- El boletín 17504-22 nació en la Cámara y su votación 88564 figura en segundo trámite.
- 12 trámites de 8 proyectos traen la cámara vacía (`""`) y no nula.
- 3 nombres de proyecto traen un espacio doble.

Ninguno llega a una pantalla como cifra. No se corrigen porque el portal publica lo que la fuente declara.

## 5. Dudas resueltas en la sesión

- `TZ` en los workflows: no hace falta. El corte se calcula en UTC en todo el job.
- `50_verificar_guarda_bot.R`: sus fases en rojo esperan un estado de agosto. Conviene archivarlo y no repararlo (P-120).
- Un `Comisión de Salud` y un `Comisión de Salud Pública` de la misma cámara son la misma comisión para el rótulo; la del Senado, no.
- La compuerta de contenido mira lo que se va a commitear: hay que agregar los archivos antes de correrla. Sin eso se detiene, y con razón.
