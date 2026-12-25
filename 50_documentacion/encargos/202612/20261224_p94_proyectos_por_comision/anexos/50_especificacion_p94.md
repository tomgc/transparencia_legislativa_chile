# Especificación: proyectos por comisión (P-94)

> La escribió la sesión redactora (sesión 27, 2026-12-24), después de que el titular aprobara el rótulo y la pantalla. La cumple el código que se escribe en la ejecución y la comprueba `50_prueba_aceptacion_p94.R`. Ninguna de las dos se edita durante el encargo.
>
> **Precedencia.** Si la prueba y este texto se contradicen, manda la prueba y se registra la duda. Donde los dos callan, se elige la lectura que no publica una cifra que no se midió, y se registra como decisión autónoma.

## 1. Qué se publica

Los proyectos del corpus se agrupan por la **terminación del boletín** (`18230-13` va en el grupo `13`). De cada grupo se publica:

1. **un rótulo medido:** la comisión donde partió la mayoría de sus proyectos. No es un tema oficial, y nada lo presenta como tal (D42, D52, D53);
2. **cómo votó cada tendencia** en las votaciones en general de sus proyectos, desde la instalación del periodo vigente;
3. la lista de sus proyectos, con el detalle de cada votación en general.

**Por qué solo la votación en general.** En una votación por artículo, por indicación o sobre una enmienda del Senado, votar a favor puede ir contra el proyecto. Sumarlas todas deja a Hacienda con todas las tendencias entre 50 % y 59 %; con solo la votación en general van de 32 % a 100 %. La fuente la marca con `tipo_votacion_glosa == "General"`. Las votaciones «Única» no entran: de las 194 del periodo, 167 son enmiendas en tercer trámite, y 13, tratados internacionales que se votan una sola vez, completos. La página lo dice, porque de otro modo se leería que la Cámara no los votó.

**Por qué desde la instalación del periodo.** Antes votaba otra composición de la Cámara, y sumar las dos cancela diferencias (A99).

## 2. Interfaz

Archivo nuevo `10_utils/10_grupos_boletin.R`. Cargarlo solo define nombres. Puede usar `dplyr`, que el paso 39 ya carga; ningún otro paquete. No lee ni escribe archivos y no usa la red.

| Nombre | Qué es |
|---|---|
| `TENDENCIAS_ORDEN` | `c("izquierda", "centroizquierda", "centro", "centroderecha", "derecha")` |
| `codigo_de_boletin(boletin)` | la terminación: lo que sigue al guion, como texto (`"07"`, no `7`) |
| `primera_comision(tramites)` | de la tabla de trámites de un proyecto, un `data.frame` de una fila con `camara`, `fecha`, `articulo`, `nombre` y `clave`, o `NULL` si ningún trámite envía a comisión |
| `rotulo_comision(filas)` | de las filas anteriores de un grupo, `list(nombre, camara, n, de)`, o `NULL` si ninguna comisión tiene la mayoría |
| `grupos_por_comision(proyectos_detalle, tramitacion, votos, diputados, desde)` | la lista de grupos con la forma de la sección 5 |

Los auxiliares propios empiezan con punto.

## 3. El rótulo

**3.1. La comisión de un proyecto** es la del primer trámite, en el orden en que viene la tabla, cuya `descripcion` contiene «Pasa a Comisión» o «Pasa a la Comisión» (sin distinguir mayúsculas, con o sin tilde, también en plural). Del texto que sigue a «Pasa a»:

1. los espacios repetidos valen uno, y lo que viene después de un punto seguido de espacio no cuenta («... y Reglamento. Se remite el proyecto a la Corte Suprema»);
2. se quita «Comisión» o «Comisiones», también repetida o precedida de «la», y «Unida» o «Unidas»;
3. `articulo` es lo que une con el nombre, en minúsculas: `de`, `de la` o `del`. Si no hay nada, `de`;
4. si el envío es a más de una comisión, cuenta la primera: el nombre termina antes de «y a la», «y a las», «y a Comisión», «y a comisiones» o «a la de», con la coma o el punto y coma que las preceda;
5. se quitan los signos y espacios del final;
6. `clave` es la primera palabra del nombre, en minúsculas, sin coma ni punto y coma.

| `descripcion` | `articulo` | `nombre` | `clave` |
|---|---|---|---|
| `Cuenta de proyecto . Pasa a Comisión de Trabajo y Seguridad Social, y a la Comisión de Hacienda en lo que corresponda` | `de` | Trabajo y Seguridad Social | trabajo |
| `Pasa a Comisión de la Familia` | `de la` | Familia | familia |
| `Pasa a Comisión del Adulto Mayor y Discapacidad` | `del` | Adulto Mayor y Discapacidad | adulto |
| `Pasa a Comisión Unida de Constitución, Legislación, Justicia y Reglamento, y de Seguridad Ciudadana` | `de` | Constitución, Legislación, Justicia y Reglamento, y de Seguridad Ciudadana | constitución |
| `Pasa a Comisión Medio Ambiente y Recursos Naturales` | `de` | Medio Ambiente y Recursos Naturales | medio |
| `Pasa a Comisión de  Vivienda, Desarrollo Urbano y Bienes Nacionales; y a la de Emergencia, Desastres y Bomberos` | `de` | Vivienda, Desarrollo Urbano y Bienes Nacionales | vivienda |
| `Pasa a Comisión de Defensa Nacional, a la de Seguridad Pública  y a la de Hacienda, en su caso` | `de` | Defensa Nacional | defensa |

*Dos trampas medidas.* Comparar nombres completos parte una misma comisión en variantes de escritura y de época, y deja a Vivienda sin mayoría cuando es la misma en 21 de 22: por eso se cuenta por `clave`. Y sumar las dos cámaras haría decir a la página que 19 de 19 proyectos partieron en la Comisión de Relaciones Exteriores de la Cámara, cuando son 11.

**3.2. El rótulo de un grupo.** Una comisión es el par **cámara y clave**: la de Relaciones Exteriores del Senado no es la de la Cámara, y no se suman. Solo hay rótulo si la comisión más frecuente tiene **más de la mitad** de los proyectos con comisión conocida; la mitad exacta no alcanza. Entonces:

- `n` es cuántos proyectos partieron en ella, y `de`, cuántos tienen comisión conocida, en cualquiera de las dos cámaras;
- `camara` es `"Cámara"` si es de la Cámara (`C.Diputados`), y `"Senado"` si no. El nombre se elige entre las filas de esa comisión;
- entre las formas de escribirla se cuentan como una las que tienen las mismas palabras (sin mirar signos ni mayúsculas); gana la más frecuente y, si empatan, la usada más recientemente. De esa forma se publica la escritura con más comas y puntos y comas y, si empatan, la más frecuente (la fuente escribe `Nacionalidad,Ciudadanía` una vez);
- `nombre` es «Comisión», el artículo y el nombre: `Comisión de la Familia`.

Un proyecto sin tramitación disponible no cuenta en `de`. Un grupo sin ninguno queda sin rótulo.

## 4. Los votos

- **Votaciones que entran:** las de `proyectos_detalle$votaciones` con `tipo_votacion_glosa` igual a `General`, fecha (los diez primeros caracteres) igual o posterior a `desde`, y con votos nominales en `votos`. Una votación cuenta una vez. Si un proyecto tiene dos votaciones en general (la segunda, por las normas que exigen un quórum especial), cuentan las dos.
- **Guarda de la fuente:** si `proyectos_detalle` trae 200 votaciones distintas o más desde `desde` y ninguna dice `General`, `grupos_por_comision()` se detiene con un error que nombra la glosa: la fuente cambió, y publicar ceros sería falso. Con menos de 200 no se detiene.
- **Tendencia:** la de `diputados`, por `diputado_id`: la del partido actual, también para lo que votó antes de cambiarse. Quien no la tiene, o no está en `diputados`, no se asigna a ninguna y se cuenta aparte.
- **Votos emitidos:** `a_favor`, `en_contra` y `abstencion`. `no_vota` y `dispensado` son ausencias y no cuentan.
- Se publican **conteos, no tasas:** `a_favor` y `emitidos`. La página divide.
- Los votos de un grupo son la suma de los de sus votaciones en general, sin ponderar por proyecto.

## 5. El contrato

`40_salidas/json/indice_grupos.json`, con copia en `docs/data/`:

```text
corte            "2026-12-24"          CORTE_FECHA
periodo          "2026-2030"           nombre del periodo vigente
desde            "2026-03-11"          su instalación
tramitacion_al   "2026-11-09" | null   la captura más reciente de la que se heredó o tomó la tramitación
grupos           lista, ordenada por codigo
  codigo              "13"
  comision            {nombre, camara, n, de} | null
  n_proyectos         proyectos del corpus con esa terminación
  n_votados           cuántos tienen al menos una votación que entra
  n_votaciones        cuántas votaciones entran
  votos_sin_tendencia votos emitidos de quienes no tienen tendencia asignada
  tendencias          cinco filas {tendencia, a_favor, emitidos}, siempre, en TENDENCIAS_ORDEN
```

`40_salidas/json/grupos/<codigo>.json`, con copia en `docs/data/grupos/`: el mismo objeto del grupo, más `proyectos`, ordenados por boletín de mayor a menor:

```text
proyectos
  boletin      "18230-13"
  nombre       el del corpus
  iniciativa   tipo_iniciativa
  votaciones   lista (vacía si ninguna entra), por fecha y después por votacion_id
    votacion_id, fecha "2026-06-03", quorum (quorum_glosa), resultado (el de votos, no la glosa del
                 detalle, que dice «Unánime» donde hubo rechazo), tendencias (cinco filas)
```

Los nombres de clave son estos, sin tildes. Las claves van en este orden. Los conteos son enteros. No hay marca de hora: dos corridas sobre los mismos datos dan los mismos bytes.

`grupos_por_comision()` devuelve la lista de grupos **con** `proyectos`; el paso 39 escribe el índice sin ellos.

## 6. En el paso 39

Un bloque nuevo después de la entidad `proyecto`, en este orden: calcula y comprueba la suma de proyectos **antes de borrar nada**; limpia `40_salidas/json/grupos/` y escribe con `escribir_json()`; limpia la copia y copia a `docs/data/`. Se detiene con un mensaje que diga qué no cuadra si:

- la suma de `n_proyectos` no es el número de filas de `proyectos_detalle`;
- los archivos de `grupos/` no son tantos como los grupos, en cualquiera de los dos destinos.

`desde`, `periodo` y `corte` salen de `ALCANCE` y de `CORTE_FECHA`, que ya están en el paso. El `39` no gana ningún paso nuevo en el orquestador ni intermedios. **Ningún otro JSON cambia.**

## 7. El arnés versionado

`50_documentacion/andamios/50_verificar_grupos_p94.R`, en el estilo de `50_verificar_registro_pasos.R`: sin red, con datos inventados en memoria, sin escribir, `casos: <n> | fallas: <k>` al final y estado 1 si algo falla. Acepta `--modulo=<ruta>`. Cubre cada regla de las secciones 3 a 5, con al menos un caso que la rompe, y entra a `verificacion.yml` con `if: always()`.

## 8. La pantalla

La aprobó el titular sobre una maqueta que corre con estos datos. Después, la auditoría de redacción corrigió lo que era falso o se rompía (la lista está en `50_decisiones_p94.md` §4), sin cambiar el diseño. Se instala tal cual con `50_sitio_p94.txt`: no se rediseña ni se retoca.
