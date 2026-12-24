# D70: nada publicado desaparece del portal

> **Fecha:** 2026-12-24. **Sesión de origen:** 26 (revisión de P-113 y P-115). **Estado:** vigente. Extiende D66 a sesiones, votaciones y ceses.

## Origen

El control de conteos comparaba sumas de votos y de mociones. No miraba la asistencia: una respuesta incompleta de la API habría borrado sesiones del portal con el control en verde. Y una suma que sube puede esconder que falten votaciones.

## Decisión

El control detiene la publicación si, respecto de la versión anterior:

1. falta una sesión de sala ya publicada;
2. falta una votación ya publicada;
3. una persona con cese declarado por la fuente vuelve a figurar en el cargo.

Un cese **estimado** (D66) sí puede corregirse, porque no lo declaró la fuente. Si las personas en ejercicio no son 155, el PR lo avisa y no se detiene: una vacante es un estado real.

## Medición que lo permite

En las capturas versionadas del 2026-07-06 al 2026-12-24 la fuente no retiró ninguna sesión ni ninguna votación entre cortes consecutivos. Exigirlo no habría detenido ninguna corrida sana.

## Si un día la fuente retira algo de verdad

La corrida se detiene y nombra lo que falta. El titular decide si publica igual; el dato anterior queda en la captura versionada.
