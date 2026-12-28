# Especificación: barrido de contenido (P-105)

> La escribió la sesión redactora (sesión 27, 2026-12-24). La cumple el código que se escribe en la ejecución y la comprueba `50_prueba_aceptacion_p105.R`. Ninguna de las dos se edita durante el encargo.
>
> **Precedencia.** Si la prueba y este texto se contradicen, manda la prueba y se registra la duda. Donde los dos callan, rige la lectura que menos deja pasar, y se registra como decisión autónoma.

## 1. Qué protege y de qué

El bot del refresh publica en un repositorio abierto lo que la fuente entrega. La compuerta de P-99 mira **rutas**; nada mira **contenido**. Esta pieza lo mira y detiene la publicación si encuentra un dato personal o si no pudo mirar algo.

**Amenaza que cubre:** la fuente, o una persona que deposita un archivo a mano, publica en claro un RUT, un correo, un teléfono o un campo que los identifica (dirección, cédula, pasaporte), en cualquier archivo que el bot versiona y en cualquier lugar de ese archivo.

**El caso más probable** es este: la API de la Cámara ya trae los nodos `RUT` y `RUTDV` por cada integrante, vacíos. Si un día los llena, el valor viaja partido (`<RUT>` con el cuerpo y `<RUTDV>` con el dígito), sin guion. Los cinco patrones de la sesión 24 no lo ven.

**Lo que no cubre, y se declara en el encabezado del módulo:** nombres de personas, fechas de nacimiento (la fuente las publica de autoridades en ejercicio), un número suelto sin etiqueta ni campo que diga qué es, un RUT sin puntos ni etiqueta cuyo dígito verificador no calza, una etiqueta en una celda y su número en otra, las formas que no están en las tablas de la sección 5, y un dato que alguien esconde a propósito (base64, cifrado, partido en dos archivos). No es una defensa contra quien quiere burlarla.

## 2. Interfaz

Archivo nuevo `10_utils/10_barrido_contenido.R`. Cargarlo solo define nombres: no imprime, no cambia nada y no carga paquetes. Usa `rutas_versionables_crudo()`, así que quien lo carga carga antes `10_utils/10_utils.R`. `10_utils/10_utils.R` no cambia.

| Nombre | Qué es |
|---|---|
| `ESTADOS_CONTENIDO` | `c("limpio", "hallazgos", "ilegible")`, en ese orden |
| `MOTIVOS_ILEGIBLE` | el vocabulario cerrado de la sección 4 |
| `DETECTORES_CONTENIDO` | vector con nombre: los siete detectores de la sección 5 |
| `CAMPOS_IDENTIFICADORES` | los nombres de campo de la sección 5.7, normalizados |
| `alcance_contenido()` | las rutas fijas de la sección 7 |
| `barrer_contenido(rutas)` | una fila por ruta recibida, en su orden y con repetidos |
| `compuerta_contenido(raiz = ".", exigir_staged = FALSE)` | imprime el resultado y devuelve `0L` (pasa) o `1L` (detiene) |

Los auxiliares propios empiezan con punto.

`barrer_contenido()` devuelve un `data.frame` con estas columnas, en este orden: `archivo` (tal como se recibió), `estado`, `motivo` (`NA` salvo en `ilegible`), `detectores` (nombres separados por coma, sin espacios; `""` si no hay), `coincidencias` (entero, 1 o más si hay hallazgos), `bytes_disco` (`NA` si no se pudo medir), `bytes_contenido` (los bytes ya descomprimidos; en texto, los del archivo; 0 si no se llegó a leer) y `bytes_barridos`. Con cero rutas, cero filas y las mismas columnas. Nunca imprime, advierte, aborta ni toca lo que lee, y no deja archivos (un temporal en `tempfile()` se borra antes de volver); una entrada `NA` o `""` sale `ilegible`. Ninguna columna salvo `archivo` lleva texto del contenido.

## 3. El invariante: limpio es una conclusión, no el valor por omisión

Todo archivo nace `ilegible`. Pasa a `limpio` solo si se cumplen las cuatro:

1. los bytes leídos del disco son los que el disco declara;
2. en un `.rds`, la descompresión consumió el archivo entero y el objeto deserializado consumió el contenido entero;
3. los bytes que recorrieron los detectores (`bytes_barridos`, contados antes de la normalización de la sección 5) son todos los del contenido (`bytes_contenido`), y solo valen 0 si el archivo ocupa 0 bytes en disco;
4. ningún detector disparó.

`hallazgos` exige 1 a 3 igual. En `ilegible`, `bytes_barridos` es 0. Todo error o advertencia inesperada termina en `ilegible` con `error_inesperado`. Este es el defecto que rechazaron los tres paneles de la sesión 24: seis de siete archivos con el mismo dato adentro salían limpios con cero caracteres mirados.

## 4. Qué se puede mirar (régimen cerrado)

**Formatos:** `.rds`, `.json`, `.csv`, `.txt`, `.R` (sin distinguir mayúsculas) y el archivo `.gitkeep`. Cualquier otro es `formato_no_admitido`.

**Texto** (todo salvo `.rds`): UTF-8 válido y sin bytes nulos. Un archivo de 0 bytes es limpio con volumen 0.

**`.rds`:** gzip de un solo miembro con la cabecera mínima (cuarto byte en 0: sin nombre ni comentario, donde cabría un dato que nadie mira), serialización XDR (el contenido empieza con `X` y salto de línea) y un objeto compuesto solo por `NULL`, `logical`, `integer`, `double`, `character` y `list`, a cualquier profundidad y también en los atributos. Todo lo demás (`environment`, `closure`, `raw`, `symbol`, `language`, `S4`, `complex`, punteros) es `tipo_no_admitido`: hoy ninguna captura lo usa. Toda cadena, esté en un valor, un nombre, un atributo o un nivel de factor, es UTF-8 válido.

| Motivo | Cuándo |
|---|---|
| `no_existe`, `no_es_archivo`, `enlace`, `no_abre` | la ruta no existe; es una carpeta; es un enlace simbólico, roto o no; no se puede leer |
| `formato_no_admitido` | extensión fuera de la lista |
| `compresion_no_admitida` | un `.rds` que no es gzip: vacío, texto, sin comprimir, xz, bzip2, o con algo más en la cabecera |
| `descompresion_incompleta` | truncado, con el control alterado, con bytes después del gzip o con otro miembro, antes o después |
| `serializacion_no_admitida` | gzip cuyo contenido no es XDR: texto o serialización ascii |
| `no_deserializa` | XDR que no se puede leer |
| `volumen_no_cuadra` | alguna de las igualdades de la sección 3 falla, incluidos los bytes que sobran después del objeto |
| `tipo_no_admitido`, `utf8_invalido`, `byte_nulo` | según arriba |
| `error_inesperado` | cualquier otra cosa |

**Tres trampas medidas:**

- `memDecompress()` con un gzip truncado no falla: agranda el búfer hasta agotar la memoria de la máquina (R 4.3.3, proceso terminado por el sistema). **Está prohibida en el módulo.** Se lee con una conexión `gzfile()` por trozos, y el final se prueba como dice la tercera trampa.
- `readRDS()` acepta sin avisar un `.rds` con texto pegado al final. Que el objeto cargue no prueba que se miró el archivo.
- **Que `gzfile()` lea sin error no prueba que leyó hasta el final:** ignora lo que sigue al último miembro, y une varios miembros en uno. Lo prueban tres comprobaciones juntas: (1) los ocho bytes finales del archivo (control y largo) son los que da el mismo contenido recomprimido con `gzfile(<temporal>, "wb")`, con cualquier nivel; (2) el archivo **sin su último byte** deja de descomprimir: `gzfile()` da error porque falta el control; (3) el primer miembro, leído solo con `gzcon(rawConnection())`, mide lo mismo que el contenido. Medido en R 4.3.3 con dieciséis archivos dañados: ninguna basta sola, y las tres juntas no dejaron pasar ninguno. En la versión de la estación y en la del runner es una hipótesis: la mide G2.

## 5. Detectores

Cada uno encuentra su dato **en cualquier lugar**: valor, nombre, nombre de fila, atributo, clase, nivel de factor aunque no se use, `dimnames`, lista anidada, dentro de un XML largo, en texto suelto y en la **ruta** del archivo. **La posición no importa:** al inicio, al medio o al final de una cadena, y con cualquier largo de la cadena.

*Trampa:* en un contenido XDR, los cuatro bytes anteriores a una cadena son su largo. Una cadena de 48 a 57 bytes queda precedida por un dígito, y una de 65 a 90 o de 97 a 122, por una letra. Un patrón con límite izquierdo (`\b`, `(?<![0-9])`) aplicado al flujo de bytes deja de ver esos casos. La prueba recorre todos los largos hasta 135.

*Bytes, no caracteres:* la búsqueda da el mismo resultado con `LC_ALL=C` que con UTF-8, también con tildes.

**Normalización.** Antes de buscar, estas formas valen lo mismo que la primera, también si su `&` viene escapado otra vez (`&amp;#64;`, que la fuente ya usa):

| Signo | Formas equivalentes |
|---|---|
| arroba | `&#64;`, `&#x40;`, `&commat;`, `%40`, `\u0040` |
| guion | U+2010 a U+2015, U+2212, `&ndash;`, `&mdash;`, `&minus;`, `&#8211;`, `&#8212;`, `\u2013`, `\u2014` |
| espacio | tabulador, U+00A0, U+202F, `&nbsp;`, `&#160;`, `\u00a0` |

| # | Detector | Formas que dispara |
|---|---|---|
| 5.1 | `correo` | parte local, arroba (sin espacios, o con uno a cada lado) y dominio con punto y dos letras o más |
| 5.2 | `rut_con_puntos` | una o dos cifras, dos grupos de tres con punto, guion y dígito o K; con o sin un espacio a cada lado del guion. No se exige que el dígito calce |
| 5.3 | `rut_sin_puntos` | siete u ocho cifras, ni una más a la izquierda, guion (con o sin un espacio a cada lado) y **el dígito verificador que corresponde** (módulo 11) |
| 5.4 | `rut_sin_guion` | siete u ocho cifras, con o sin puntos, y una K pegada, si K es el dígito que corresponde |
| 5.5 | `rut_etiquetado` | una etiqueta (RUT, RUN, R.U.T., R.U.N., cédula, C.I., Rol Único Nacional o Tributario; con o sin tilde, sin distinguir mayúsculas), un hueco de hasta 40 bytes y un número de siete a nueve cifras o con dos puntos de miles. El hueco no lleva cifras, `<`, `>`, `$` ni bytes de control; el salto de línea y el retorno valen como espacio |
| 5.6 | `telefono` | **con código de país:** `+56` o `0056` y ocho o nueve cifras, juntas o en grupos con espacio, punto, guion o paréntesis; `56` sin signo y nueve cifras que empiezan con 2 o 9, juntas o en grupos con espacio o guion (once en total). **Con etiqueta** (teléfono, telef., tel., fono, celular, cel., móvil, WhatsApp; con o sin punto): ocho o nueve cifras, juntas o en los mismos grupos |
| 5.7 | `campo_identificador` | un campo con nombre identificador y **valor no vacío** |

Después del dígito verificador no sigue otra cifra ni letra, ni un punto con tres cifras: `1.500.000 - 2.000.000` es un rango de montos. En 5.6, un número precedido por `$`, con o sin espacio, no es un teléfono en ninguna de las dos formas. En 5.5 y 5.6 la etiqueta es una palabra entera: ni «fruto» ni «telefonía» lo son.

**5.6, el hueco de la etiqueta** es corto y cerrado, de hasta 40 bytes: espacios, saltos de línea, puntuación (`:` `.` `,` `;` `(` `)` `'` `"` `=` `/` `#` y guion) y las palabras `N°`, `nro`, `número`, `móvil`, `celular`, `fijo`, `de contacto` y `particular`. Con otra palabra en medio, o con `$`, no hay teléfono: la fuente ya dice «trimestre móvil» y trae montos. Tampoco lo es un rango de años (`2024-2026`), una fecha con separadores ni un número con puntos de miles, salvo que tenga nueve cifras y empiece con 2 o 9.

**5.2 y 5.3, lo que no disparan:** un monto precedido por `$` y un código BIP (`BIP`, con o sin `N°`), que puede tener la forma de un RUT. El corpus ya nombra «código BIP», todavía sin número; el formato no se verificó en una fuente oficial.

*Por qué el dígito verificador en 5.3 y 5.4.* Sin puntos ni etiqueta, la forma sola la comparten el número de un oficio, un archivo con la fecha en el nombre y un expediente. El dígito descarta diez de cada once sin dejar pasar ningún RUT bien escrito.

**5.7, los nombres:** rut, rutdv, rutnumero, rutcompleto, run, rundv, runcompleto, cedula, cedulaidentidad, pasaporte, correo, correoelectronico, email, mail, telefono, telefonomovil, fono, celular, movil, whatsapp, direccion, direccionparticular, domicilio. Se comparan sin distinguir mayúsculas ni tildes, y admiten un separador (`_`, `.`, `-` o espacio) entre letras: `RUT_DV`, `e_mail`, `Teléfono` y `Correo electrónico` son el mismo campo que `rutdv`, `email`, `telefono` y `correoelectronico`.

**5.7, las formas:**

- elemento XML, con o sin prefijo de espacio de nombres y atributos; el valor puede venir en CDATA o dentro de un elemento hijo. `<RUT/>`, `<RUT></RUT>` y `<RUT xsi:nil="true"/>` están vacíos, y también el que solo trae espacios, tabuladores o saltos de línea;
- atributo XML con ese nombre (`rut="..."`), o elemento con ese nombre y el dato en un atributo `Valor` o `value` (`<Direccion Valor="..."/>`: así entrega la API el sexo);
- clave JSON cuyo valor no sea `null`, una cadena vacía o de solo espacios, `[]` ni `{}` (`false` y `0` son un valor);
- nombre de un elemento de lista, columna o vector, o nombre de un atributo de R, con algún valor que no sea `NA` ni una cadena vacía o de solo espacios. **También si el valor es numérico;**
- columna de un `.csv`: basta que una celda de las diez primeras líneas que no empiezan con `#` sea un nombre identificador, aunque la columna esté vacía (una planilla suele traer un título encima de la cabecera). Separador `,`, `;` o tabulador, con o sin comillas y con o sin marca de orden de bytes.

**Lo que no es un dato personal y tiene que salir limpio:** montos con o sin puntos de miles, decimales, boletines (`18232-25`), fechas, números de ley, identificadores de nueve cifras o más sin etiqueta, `resolución 1234567-2026`, «Ruta 5 Sur, $1.035.811», «fruto», «disfrute», «arroba» sin dominio, `@maria.perez` y un campo identificador vacío.

**Lo que detiene aunque no sea de una persona, y se acepta:** el RUT de una empresa, un número de once cifras que empieza con 562 o 569 y no lleva `$`, el teléfono de una oficina, y una cédula seguida a pocas palabras de un número grande sin `$`. Hoy no hay ninguno en el corpus. Detener cuesta una revisión; publicar no se deshace.

*Por qué no está `digitos_9mas`.* La sesión 24 lo tenía: cualquier número de nueve cifras o más. En el corte vigente dispara sobre el texto de una indicación al presupuesto (boletín 18702-05), en la captura y en sus dos copias publicadas: son montos en pesos. Mide el largo de un número, no a una persona, y habría detenido el refresh. Lo que cubría de verdad (un RUT o un teléfono pegados) lo cubren 5.4 a 5.7.

## 6. Dos caminos, un resultado

En un `.rds`, los detectores recorren (a) los bytes del contenido completo y (b) las cadenas del objeto deserializado, sin repetir. Una etiqueta de una cadena y un número de la siguiente no forman un dato en ninguno de los dos: en (a) los separan bytes de control. El camino (a) sostiene la igualdad de la sección 3; el (b), los límites exactos de cada cadena, los campos con nombre y los valores numéricos. El objeto del camino (b) se deserializa de los mismos bytes del camino (a), no de una segunda lectura del disco.

## 7. La compuerta

**Alcance fijo:** `rutas_versionables_crudo()`, `20_insumos/territorio`, `40_salidas/json`, `docs/data` y `10_utils/10_configuracion.R`. No depende de lo que cambió: barre **todo lo versionado** (`git ls-files`, que incluye lo que está en staging) en esas rutas, también si el crudo no cambió.

**Detiene (`1L`) si:**

1. hay al menos un archivo con hallazgos o ilegible;
2. una ruta del alcance no aporta ningún archivo versionado;
3. un archivo del alcance difiere entre el disco y lo que se va a commitear, o falta en el disco (se barrería una cosa y se publicaría otra);
4. con `exigir_staged = TRUE`, algo en staging queda fuera de lo barrido (una baja no cuenta);
5. `git` no responde, o la carpeta no es un repositorio;
6. las filas del resultado no son tantas como los archivos listados, o el volumen total es 0.

Un archivo sin seguimiento no se commitea y no detiene. Un nombre con tilde, espacio o comillas no escapa al barrido. `raiz` permite correrla sobre otra carpeta: todo `git` va con `-C`.

**Qué imprime:** archivos por ruta del alcance; una línea con el total, que contiene `<n> archivo` y `<n> bytes barridos` (cifras sin separador de miles) y es la única de toda la salida que dice `bytes barridos`; archivos por estado, los tres con su nombre aunque valgan 0; una línea por hallazgo, que contiene la palabra `HALLAZGO` (archivo, detectores y cantidad), y una por ilegible, con la palabra `ILEGIBLE` (archivo y motivo); la causa de cada detención; y, como **última línea**, `COMPUERTA DE CONTENIDO: PASA` o `COMPUERTA DE CONTENIDO: DETIENE`. **Nunca** el texto hallado: el registro del job es público. Si el dato está en el nombre del archivo, tampoco se imprime ese nombre tal cual.

**Rendimiento:** todo lo versionado hoy (565 MB de contenido) en menos de 180 s en la estación, y una lista de 300 mil elementos en menos de 60 s: el recorrido del objeto no puede ser cuadrático.

## 8. Los workflows

**`refresh-semanal.yml`,** dentro del paso «Commit en rama y apertura del PR»: la compuerta va después del `git add` y de la validación de rutas, y antes de `if git diff --cached --quiet`. Se llama con `exigir_staged = TRUE`, y si devuelve 1 el paso termina con error: sin commit, sin rama y sin PR. Corre siempre, también cuando no hay nada que commitear.

**`verificacion.yml`:** dos pasos más, los dos con `if: always()`: «Arnes del barrido de contenido (P-105)», que corre el arnés, y «Contenido de lo versionado (P-105)», que corre `compuerta_contenido()`. En `paths:` entran `20_insumos/**`, `40_salidas/json/**` y `docs/data/**`: así un depósito a mano pasa por la misma puerta.

**Los dos:** `LANG: C.UTF-8` en el `env:` de todo job que corre R (POLITICA §5.2bis). `TZ` no se toca: ver `50_decisiones_p105.md`.

La lógica vive en R; el YAML solo la llama.

## 9. El arnés versionado

`50_documentacion/andamios/50_verificar_barrido_contenido.R`, en el estilo de `50_verificar_refresh_p113.R`: sin red, sin paquetes, autónomo (no lee el expediente del encargo), escribe solo en `tempdir()`, termina con `casos: <n> | fallas: <k>` y sale en 1 si algo falla. Acepta `--modulo=<ruta>` para correr contra una copia rota. Carga `10_utils/10_locale.R` y llama a su guarda, como los otros arneses. La salida de `compuerta_contenido()` se captura y no se imprime: una línea `COMPUERTA DE CONTENIDO: DETIENE` de un caso de prueba se confundiría en el registro del job con la de verdad. Cubre:

- cada detector con cada forma de la sección 5, y los textos que tienen que salir limpios;
- cada motivo de la sección 4 con el dato adentro del archivo;
- el invariante de la sección 3, medido sobre las columnas;
- cada causa de detención de la sección 7, en un repositorio de prueba;
- **todo señuelo que un panelista haya usado para romper el módulo,** y al menos uno de cada rol aunque el módulo lo haya detectado (FASE R).

No contiene ningún dato con forma de RUT, correo ni teléfono: los señuelos se arman con piezas en ejecución. El gancho `pre-push` rechaza un RUT literal, y tiene razón.

## 10. El código

R base y `utils::`, `tools::`, `stats::`, `methods::`. Una función por responsabilidad; las constantes, con nombre y arriba. Los comentarios dicen por qué, en español neutro, y el encabezado declara qué cubre y qué no (sección 1). Los patrones se escriben en ASCII, con escapes para los bytes de las tildes. Todo escape Unicode en una cadena de R va con llaves (`\u{00e9}`): la herramienta de escritura convierte `\u00e9` sin llaves en el carácter. Sin rutas absolutas.
