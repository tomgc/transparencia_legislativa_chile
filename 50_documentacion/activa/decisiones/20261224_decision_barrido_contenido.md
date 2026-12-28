# D72: el refresh mira el contenido de lo que publica

> **Fecha:** 2026-12-24. **Sesión de origen:** 27 (P-105). **Estado:** vigente. Completa la compuerta de rutas de P-99.

## Origen

El bot publica cada semana, en un repositorio abierto, lo que las fuentes entregan. Desde P-99 una compuerta exige que solo se commiteen rutas declaradas, pero nada miraba qué había adentro. La API de la Cámara ya trae los nodos `RUT` y `RUTDV` de cada integrante, vacíos: si un día los llena, el portal los publicaría.

En la sesión 24 se construyó un barrido y sus paneles lo rechazaron, porque declaraba limpio lo que no había podido leer.

## Decisión

1. **Limpio es una conclusión.** Todo archivo nace `ilegible`. Pasa a `limpio` solo si se leyó completo, se recorrieron todos los bytes de su contenido y ningún detector disparó.
2. **El alcance es fijo:** todo lo versionado en las capturas, `20_insumos/territorio`, `40_salidas/json`, `docs/data` y `10_utils/10_configuracion.R`, cambie o no en esa corrida.
3. **Los formatos y los tipos de objeto van en lista cerrada.** Lo que no se sabe mirar no se publica.
4. **Un hallazgo o un ilegible detiene la publicación,** antes del commit. El registro nombra el archivo y el detector, nunca el dato.
5. **Detectores:** correo; RUT con puntos, con etiqueta, y sin puntos si el dígito verificador calza; teléfono; y campo identificador con valor (nodo o atributo XML, clave JSON, columna o nombre de un objeto de R).

## Qué salió del diseño anterior, y por qué

El detector de números de nueve cifras o más. Sobre el corte 2026-12-24 dispara en la captura del detalle de proyectos y en las dos copias del boletín 18702-05, donde son montos de una indicación al presupuesto, y en los decimales de las tasas de presencia. Mide el largo de un número y no a una persona, y habría detenido el refresh. Lo que cubría de verdad, un RUT o un teléfono pegados, queda en los detectores de etiqueta y de campo.

## Lo que no cubre

Nombres de personas, fechas de nacimiento (la fuente publica las de autoridades en ejercicio), un número suelto sin etiqueta ni campo, un RUT sin puntos ni etiqueta con el dígito verificador mal copiado, y un dato escondido a propósito. No es una defensa contra quien quiere burlarla.

## Sin lista de excepciones

Una excepción tendría que nombrar el dato, o su hash, y el espacio de los RUT es tan chico que un hash se revierte. Un falso positivo se corrige en el detector, con su caso en el arnés.

## Si detiene

Los pasos están en `50_documentacion/activa/50_procedimiento_actualizacion.md`, «Si la compuerta de contenido detiene».
