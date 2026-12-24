# D69: se acepta el residuo de atribución en los refs de PR (P-114)

> **Fecha:** 2026-12-24. **Sesión de origen:** 26. **Decide:** el titular. **Cierra:** P-114 en este repositorio.

## Origen

La historia del repositorio se reescribió para quitar la atribución a la herramienta. 18 de los 33 `refs/pull/*/head` que existían al cierre v25 todavía alcanzan commits con `Co-Authored-By` (medición del traspaso v25, §3).

## Decisión

Se aceptan tal como están. Las ramas y `main` no cambian.

## Alternativas descartadas

- **Borrar o reescribir los refs.** GitHub los marca como de solo lectura.
- **Pedir la purga a soporte.** GitHub declara que no retira datos que no sean sensibles, y una línea de coautoría no lo es.
- **Recrear el repositorio.** Se perdería el historial de PR, que documenta cada refresh.

Fuente de las dos primeras: documentación de GitHub, «Removing sensitive data from a repository», consultada el 2026-12-24.

## Consecuencias

- Los commits antiguos siguen siendo alcanzables para quien pida esos refs o conozca su hash. Un clon normal no los trae.
- La regla no cambia hacia adelante: ningún commit ni PR nuevo lleva atribución.
