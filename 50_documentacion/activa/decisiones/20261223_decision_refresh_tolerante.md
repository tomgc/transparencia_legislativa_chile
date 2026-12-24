# D63 a D66: el refresh se detiene por el dato, no por la fuente, y nadie sale del portal

> **Fecha:** 2026-12-23. **Sesión de origen:** 26 (P-113). **Estado:** vigente. D65 y D66 las decidió el titular el 2026-12-23.
> **Evidencia:** `50_documentacion/andamios/logs/20261223_registro_sesion_26.md`.

## Origen

Seis corridas seguidas fallaron entre el 2026-11-16 y el 2026-12-21 por cinco causas distintas. Tres eran de la fuente o del entorno (HTTP 503, un paquete sin instalar, el SIL bloqueado) y detuvieron la publicación de datos que sí estaban disponibles.

## D63: la tramitación se hereda cuando el SIL no responde

**Decisión.** Si el SIL no entrega un boletín, su tramitación se toma de la captura anterior más reciente que sí lo resolvió, y el JSON declara de qué corte es (`metadatos.tramitacion_al`). Un boletín que ninguna captura resolvió queda sin trámites y con `tramitacion_al` en `null`. Tras 5 consultas seguidas sin respuesta útil, el paso 37 deja de insistir. También se hereda si el SIL responde que no conoce un boletín que ya había resuelto.

**Alternativas descartadas.** (a) Eludir el desafío de Cloudflare: es una barrera puesta por el dueño del servicio. (b) Sacar `proyectos_con_tramitacion` del gate: publicaría 0 trámites donde había 663 proyectos con dato. (c) Sacar el paso 37 del refresh: pierde la recuperación automática si el servicio vuelve.

**Consecuencia.** El gate no se relaja: la métrica se sostiene porque el dato se conserva. El cuerpo del PR dice de qué corte es la tramitación.

## D64: la API de la Cámara completa el territorio que el insumo no cubre

**Decisión.** El insumo auditado de D5 sigue mandando. Quien no está en él toma el distrito del nodo `Distrito` de la API. Si las dos fuentes difieren, el paso se detiene. Si hay más de 10 personas que no están en el insumo ni en la captura anterior, también: eso no es un reemplazo, es otra numeración (2026-11-16).

**Por qué no se reemplaza D5.** El insumo es lo que permitió detectar el cambio de numeración. Con la API como única fuente, ese día se habrían publicado 155 fichas con identificadores que no corresponden.

## D65: la asistencia se mide sobre el tiempo en que cada persona ejerció

**Decisión.** Quien asume después de instalado el periodo, o cesa antes de su término, se mide solo sobre las sesiones de su ventana (`asume_el`, `cesa_el`) y aparece con esa fecha. El resto conserva el denominador común. El hemiciclo cuenta solo los escaños en ejercicio.

**Medición que lo obliga.** La fuente publica «no asiste» en la sesión del 2026-12-15 para dos personas que asumieron el 2026-12-21. Sin ventana, la ficha les imputaría una inasistencia ajena.

**Fuente de las fechas.** `asume_el` es la primera militancia declarada dentro del periodo. `cesa_el` es `DiputadoPeriodo/FechaInicio`, donde la API entrega el término (2030-03-10 en 155 de 155 en las 11 capturas previas). Una fecha que la asistencia desmiente no se publica.

## D66: quien dejó el cargo no sale del portal

**Decisión del titular:** «tiene que haber un historial de quienes se fueron, no se deben perder esos datos».

**Cómo se cumple.**

1. Toda persona que figuró en alguna captura versionada del periodo se conserva, con los datos de la última captura en que apareció (paso 32). El historial son las capturas crudas, que no se editan ni se borran: no hay un archivo aparte que mantener.
2. Sus votos, proyectos y asistencia salen de las mismas fuentes que los del resto, que no dependen del roster vigente.
3. El sitio muestra «Cambios en la Cámara durante el periodo», por distrito, con acceso a la ficha de cada persona.
4. El gate detiene la publicación si falta un solo perfil ya publicado.

**Si la fuente retira a alguien sin declarar cuándo cesó,** se publica la fecha de su último registro de asistencia, rotulada así (`cesa_estimada`). Si todavía lo registra en la última sesión, sigue en el cargo.

**Límite.** El historial empieza con el periodo 2026-2030. La captura más antigua es del 2026-07-06 y sus 155 personas ejercían desde el 2026-03-11, así que no falta nadie.

## Verificación

`Rscript 50_documentacion/andamios/50_verificar_refresh_p113.R`, sin red, con estado 1 si un caso falla.
