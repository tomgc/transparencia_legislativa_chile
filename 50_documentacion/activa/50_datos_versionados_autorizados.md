# Datos versionados autorizados: transparencia_legislativa_chile

> Lista de R1 del gancho `pre-push` y de I8 del cierre (POLITICA §3.4, B12, y §3.5). Los dos leen el **primer bloque cercado**: un glob por línea y, tras la almohadilla, su justificación. La lista autoriza la **extensión** de esas rutas, no su contenido: R2 (credenciales) y R3 (patrón de RUT) siguen corriendo en cada push.
>
> **Por qué este proyecto versiona datos.** Es rama A (datos públicos). GitHub Pages sirve `docs/data/`, el gate del refresh compara contra `40_salidas/json/` del commit anterior y la captura cruda versionada permite regenerar cualquier corte sin red (P-65, P-99).
>
> **Régimen de la fuente.** Los servicios de datos abiertos de la Cámara de Diputadas y Diputados y el Sistema de Información Legislativa publican datos de personas en el ejercicio de un cargo público.

## Entradas

```
20_insumos/camara/*.rds    # captura cruda de opendata.camara.cl; medido el 2026-12-23: 0 coincidencias del patrón RUT de R3 y 0 nodos RUT con valor (la fuente los entrega vacíos)
20_insumos/senado/*.rds    # captura cruda del SIL; medido el 2026-12-23: 0 coincidencias del patrón RUT de R3
20_insumos/territorio/*.csv    # crosswalk de distrito y catálogo de región (D5): identificador de la Cámara, distrito e identificador de persona de BCN; sin RUT
40_salidas/json/*.json    # salida canónica del pipeline, contra la que compara el gate; medido el 2026-12-23: 0 coincidencias del patrón RUT de R3
docs/data/*.json    # copia que sirve GitHub Pages; misma medición que la anterior
50_documentacion/andamios/muestras/*    # muestras de sondeos y mediciones de fuentes públicas (Cámara, SIL y BCN), evidencia de los veredictos; medido el 2026-12-23: 0 coincidencias del patrón RUT de R3
.claude/*.json    # configuración del proyecto para Claude Code (POLITICA §3.2, V3), no son datos
```

La medición recorrió 71 capturas (124710704 caracteres), 1660 JSON de salida y los 17 archivos con extensión de datos de `muestras/`.

Desde P-105, el refresh barre antes de cada commit todo lo versionado en `20_insumos/` (`camara`, `senado` y `territorio`), `40_salidas/json/`, `docs/data/` y `10_utils/10_configuracion.R`, y `verificacion.yml` lo repite cuando corre en un PR. `muestras/` y `.claude/` no entran en ese barrido: rige para ellos la medición de arriba.

## Lo que esta lista no autoriza

- `20_insumos/exploracion/`: contiene respuestas de sondeo con el padrón nominal del Senado, que el proyecto decidió no publicar.
- `40_salidas/intermedios/`: los intermedios no se versionan (D24).
- Una fuente nueva: entra con su línea propia y su medición.
