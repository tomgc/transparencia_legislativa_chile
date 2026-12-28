# Decisiones y mediciones de la sesión redactora (P-105, sesión 27)

Fuente del encargo `20261224_p105_barrido_contenido`. Todo se midió el 2026-12-24 sobre `04ed983`, en un clon, salvo donde dice otra cosa.

## 1. Lo que se midió antes de diseñar

| # | Hecho | Fuente |
|---|---|---|
| M1 | El barrido de la sesión 24 (`e965649`) detendría hoy el refresh: marca 1 de las 86 rutas de `20_insumos` y 258 de los 1894 JSON, todas por `digitos_9mas` | la función de esa rama, corrida sobre lo versionado |
| M2 | En la captura son dos montos del presupuesto en una indicación del boletín 18702-05; en los JSON, además, decimales de `tasa_presencia` | contexto de cada coincidencia |
| M3 | Ese mismo barrido declara limpio un nodo `RUT` lleno con el dígito en `RUTDV`, y una columna `rut` numérica | dos señuelos sobre la función de esa rama |
| M4 | La API trae los nodos `RUT` y `RUTDV` vacíos: 3724 en las 12 capturas de integrantes, 0 con valor | recuento sobre las capturas |
| M5 | Las 78 capturas `.rds` son gzip, y usan solo `list`, `character`, `integer` y `logical` | primeros bytes y recorrido de cada objeto |
| M6 | El gancho `pre-push` (R3) busca un RUT con guion en las líneas de texto agregadas, solo en un push desde la estación; el inventario del kit mira texto que no está versionado. Ninguno abre un `.rds` ni corre en el refresh | lectura de `githooks/pre-push` y `95_inventariar_versionado.R` |
| M7 | `memDecompress()` con un gzip truncado agota la memoria; `readRDS()` acepta un archivo con cola | R 4.3.3, diez archivos dañados a propósito |
| M8 | Una implementación de referencia, que no se entrega, cumple la especificación: 0 hallazgos y 0 ilegibles en 1981 archivos, con 564578709 bytes de contenido, en 65 s | prueba de aceptación, contenedor con dos núcleos |
| M9 | De 25 roturas deliberadas de esa referencia, la prueba detecta 24; la restante quita una red de seguridad que ningún caso necesita | corrida de la prueba contra cada copia rota |
| M10 | `gzfile()` lee sin error un `.rds` con una cola en claro, con un miembro vacío delante o con otro miembro vacío detrás que lleva texto en su cabecera. Tres comprobaciones juntas los detectan (control final, archivo sin su último byte, primer miembro solo); ninguna basta sola | R 4.3.3, dieciséis archivos dañados, dos revisores independientes |
| M11 | Dos revisores escribieron cada uno su propia implementación solo con la especificación, y las dos pasan la prueba. Entre los dos hallaron textos corrientes que detenían, formas de RUT y teléfono sin definir, y los archivos de M10 | rondas 1 y 2 de la auditoría de redacción |

M6 responde la pregunta que dejó el traspaso v26: el patrón de R3 y el inventario no cubren este trabajo.

## 2. Decisiones

| Id | Decisión | Decide | Por qué |
|---|---|---|---|
| S27-1 | El foco es P-105, con autonomía alta y un encargo que lo cierre completo | titular, mensaje de apertura | instrucción directa |
| S27-2 | `limpio` se concluye de una igualdad de bytes; todo nace `ilegible` | sesión | el defecto central de la rama es de diseño |
| S27-3 | Alcance fijo: todo lo versionado que el bot publica, y no solo lo que cambió | sesión, sobre el traspaso v26 | con crudo sin cambios la compuerta anterior salía en 0 sin mirar nada |
| S27-4 | Entran los derivados publicados y territorio | sesión | M1: lo que se publica es el derivado, y un dato ahí no pasa por el crudo |
| S27-5 | `digitos_9mas` se retira y lo reemplazan un RUT con etiqueta, un RUT pegado con K y el campo identificador | sesión | M1 y M2. No se afloja para callar un hallazgo: se miró cada coincidencia y ninguna es una persona |
| S27-6 | Detector nuevo de campos con nombre identificador y valor | sesión | M3 y M4: es la forma en que esta fuente publicaría un RUT |
| S27-7 | Tipos y formatos en lista cerrada | sesión | M5: lo que no se sabe mirar, no pasa |
| S27-8 | Un módulo aparte; `10_utils.R` no cambia | sesión | 🔒 sin dependencias, y una sola responsabilidad |
| S27-9 | Sin mecanismo de excepciones: un hallazgo detiene y lo resuelve el titular | sesión | hoy hay 0; una lista con el dato, o con su hash, lo publicaría |
| S27-10 | El PR se abre y no se mergea hasta ver la corrida programada del 2026-12-28 | sesión, a confirmar por el titular al mergear | esa corrida es la primera con los PR #36 a #39 (duda 1 del traspaso v26); mezclarla con esta compuerta impediría saber qué falló |
| S27-11 | `TZ` queda fuera, como pendiente | sesión | el paso que calcula `CORTE` usa la hora UTC del runner y la guarda de captura usa `Sys.Date()`: con zonas distintas, una corrida nocturna quedaría fuera de su propio corte y se detendría |
| S27-12 | El segundo defecto de la rama (la asimetría de `do.call`) ya no existe | sesión | D71 eliminó `localizar_switch()` |
| S27-13 | Nada más entra en este encargo | sesión, sobre A115 | en la sesión 24, agrupar P-105 con otras tareas dejó tres listas sin publicar durante tres rondas |
| S27-14 | Un RUT sin puntos ni etiqueta exige que el dígito verificador calce (módulo 11) | sesión | M11: la forma sola la comparten un oficio, un expediente y un archivo con fecha |
| S27-15 | El hueco entre la etiqueta de un teléfono y su número es una lista cerrada; el de un RUT, no | sesión | M11: «trimestre móvil» y los montos ya están en el corpus; una cédula mal separada, en cambio, es una persona |
| S27-16 | El gzip tiene que terminar donde termina el archivo, probado y no supuesto | sesión | M10: es el defecto de la sesión 24 en otra forma |

## 3. Lo que la sesión redactora guarda

La implementación de referencia y un grupo de señuelos propios no se depositan: se usan después, para evaluar el código entregado con casos que Claude Code no vio.
