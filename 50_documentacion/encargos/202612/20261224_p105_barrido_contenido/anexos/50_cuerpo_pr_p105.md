No mergear antes de ver la corrida programada del 2026-12-28 (duda 1 del traspaso v26).

## Qué hace

El refresh semanal mira el contenido de todo lo que publica, y no solo las rutas. Si encuentra un RUT, un correo, un teléfono o un campo que los identifique, o si no pudo mirar un archivo entero, se detiene antes del commit del bot. La misma compuerta corre en cada PR que toca datos.

- `10_utils/10_barrido_contenido.R`: el módulo.
- `50_documentacion/andamios/50_verificar_barrido_contenido.R`: su arnés, sin red.
- `refresh-semanal.yml` y `verificacion.yml`: las dos puertas.
- D72, el procedimiento («Si la compuerta de contenido detiene») y la documentación técnica.

## Qué no cubre

Nombres de personas, fechas de nacimiento, un número suelto sin etiqueta y un dato escondido a propósito. El encabezado del módulo trae la lista completa, y también lo que detiene de más.

## Cómo se comprobó

- Prueba de aceptación: 116 casos, 0 fallas.
- Arnés: 430 casos, 0 fallas.
- Tres rondas de un panel adversarial encontraron 48 defectos. Quedaron nueve abiertos: siete se corrigieron después y dos están declarados en el encabezado del módulo.
- Comparación contra las dos versiones anteriores sobre 23492 textos y 340 cabeceras de `.csv`: 0 pérdidas no previstas.
- Lo versionado hoy: 1981 archivos, todos limpios.

El detalle está en `50_documentacion/encargos/202612/20261224_p105_barrido_contenido/50_evaluacion.md`.
