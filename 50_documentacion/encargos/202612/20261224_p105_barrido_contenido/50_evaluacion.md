# Evaluación: p105_barrido_contenido

(fuente: 50_documentacion/encargos/202612/20261224_p105_barrido_contenido/50_log.md leído completo, 690 líneas)

**Resultado.** El veredicto `OBSERVADO` es correcto y no abrir el PR también. El módulo, las dos puertas y la documentación cumplen la meta. Lo que quedó abierto son nueve formas de texto que un detector no veía o veía de más; ninguna es un archivo declarado limpio sin mirarlo entero.

## Lo que verificó la sesión redactora

| Qué | Cómo | Resultado |
|---|---|---|
| La prueba de aceptación sobre la rama | corrida propia en Linux con R 4.3.3, como administrador (un caso se omite) | 115 casos, 0 fallas |
| El arnés sobre la rama | corrida propia | 382 casos, 0 fallas; con la máquina cargada, 1 falla por tiempo (ver abajo) |
| Los nueve defectos abiertos | reproducidos con textos propios contra `1b2abd9` | los nueve se reproducen |
| Que N1, N2 y N4 los abrió el ciclo 2 | los mismos textos contra `e9ea70d` | confirmado: los detectaba |
| Publicado | `git fetch` y comparación | rama en `b1ab3bb`, `main` en `04ed983`, sin PR |

**Lo que el registro no dice.** El caso «cuatro mil campos uno dentro de otro» tardó 15 segundos de un límite de 20 en una máquina con dos núcleos libres, y lo pasó con la máquina cargada: en GitHub podía dar un rojo intermitente.

**El modelo.** La corrida usó `claude-opus-5-6` y no `claude-fable-5-2`. El resultado sirve: lo juzgan la prueba, el arnés y el panel, y no el modelo.

## Respuesta a las cuatro dudas

1. **¿Un tercer ciclo?** Sí, pero sin otro panel abierto. Tres rondas encontraron 48 defectos y cada una encontró más: un panel que busca formas raras de un patrón no termina nunca. El criterio de salida del encargo («los tres roles dicen PASA») era inalcanzable, y ese defecto es de la redacción. El tercer ciclo lo hizo la sesión redactora con un criterio cerrado, descrito en el apartado siguiente.
2. **¿Un monto seguido de guion y cifra sale limpio?** Sí, si después de la cifra viene «mil», «miles», «millón» o «millones», o `%` con un espacio antes del guion. Con el guion pegado, solo si el dígito verificador no calza: si calza, puede ser un RUT y la celda que lo sigue. Con una cifra suelta (`1.500.000 - 5 cupos`) detiene, porque la forma es la de un RUT.
3. **¿Sirve el resultado con otro modelo?** Sí.
4. **¿El PR del bot deja `verificacion.yml` pendiente de aprobación?** Sigue sin medir: se ve en el primer PR del bot posterior al merge.

## La corrección (`anexos/50_correccion_p105.txt`)

| Defecto | Qué se hizo |
|---|---|
| N1 | la etiqueta vuelve a verse en `C.i.` y `c.I.`, y en `C. i.` con espacio si le sigue su número; el inciso «c. I.» sigue limpio |
| N2, F1 y F2 | un `;` o un tabulador separa celdas solo si se repite igual en las líneas, la coma no y la cabecera no usa comas; el `;` de una entidad no cuenta |
| N4, F3 y F4 | una comilla abre celda solo al comienzo de una celda: `2"` son pulgadas. Un nombre partido por un salto dentro de su celda se ve |
| N3 y P1 | los escapes `\n`, `\r` y `\t` valen por lo que son, salvo donde con su letra empieza una etiqueta |
| P2, P3 y P4 | decimales de tres cifras, meses con año, fechas con espacios y años entre 1990 y 2035 no son teléfonos |
| P5 | ver la duda 2 |
| P6 y F5 | no se corrigen y quedan declarados en el encabezado del módulo: P6 detiene de más; F5 necesita un byte que XML 1.0 no admite |
| Caso de tiempo | baja de 4000 a 1500 niveles |

**Criterio cerrado.** El arnés recibe 48 casos nuevos y pasa de 382 a 430, con 0 fallas; contra el módulo anterior fallan 27. Un comparador (`anexos/50_diferencial_p105.R`) pasa 23492 textos y 340 cabeceras de `.csv` por la versión nueva y las dos anteriores, y cuenta lo que alguna detectaba y la nueva no: 0 pérdidas no previstas. Contra el módulo que dejó el encargo, el mismo comparador encuentra 1338 pérdidas, 58 de ellas en cabeceras: habría mostrado EP-09 antes de publicarlo. Un revisor independiente atacó la corrección con ese mismo criterio (14 hallazgos: 8 corregidos en el módulo, 2 en el comparador, 3 en los casos del arnés y 1 declarado; cuatro eran pérdidas reales, una de ellas abierta por la propia corrección).

## Registro de errores, evaluado

| id | veredicto | origen | tipo | escapo_a | patron | accion | nota |
|---|---|---|---|---|---|---|---|
| DE-01 | confirma | encargo | premisa_refutada | no_detectable | otro | ninguna | la especificación ya la marcaba como hipótesis para la versión de R de GitHub |
| DE-02 | confirma | encargo | ambiguedad_interpretada | conformidad | otro | checklist | dos listas de una misma sección se cruzan; hay que decir cuál manda |
| DP-01 | confirma | protocolo | costo_desproporcionado | no_aplica | otro | revision_regla | una sonda que corra varias mediciones en orden cuesta una llamada y deja el mismo registro |

**Defecto del encargo que el registro no trae:** un criterio de salida sin fin (`ambiguedad_interpretada`; lo debió ver el revisor de simulación). Regla que propone: un panel adversarial sobre patrones se cierra por clases de pérdida y por comparación contra la versión anterior, no por ausencia de hallazgos.
