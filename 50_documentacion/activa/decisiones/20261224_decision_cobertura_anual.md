# D67: el portal acumula los años del periodo

> **Fecha:** 2026-12-24. **Sesión de origen:** 26 (P-115). **Estado:** vigente; el titular autorizó el merge el 2026-12-24 (PR #36).

## Origen

El año de las consultas a la Cámara estaba escrito a mano (`ANIO_PROCESO <- 2026L`). Sesiones, votaciones y mociones se piden por año, así que desde el 4 de enero de 2027 el refresh habría seguido corriendo, en verde y sin un solo dato nuevo.

## Decisión

1. El portal cubre desde `ANIO_INICIO_COBERTURA` (2026) hasta el año del corte. Al cambiar el año se suman datos y no se pierde ninguno.
2. `ANIO_PROCESO` es el año del corte y se deriva de `CORTE_FECHA`. No queda nada que editar a mano cada enero.
3. Un año cerrado se vuelve a descargar hasta el 29 de enero (`DIAS_GRACIA_ANIO_CERRADO`, 30 días desde el 31 de diciembre), porque los votos y la asistencia de las últimas sesiones llegan con atraso. La primera captura hecha desde el 30 de enero queda como definitiva y todos los cortes siguientes la leen.
4. Los JSON declaran los años cubiertos (`anios`, en `votaciones`, `proyectos` y `asistencia.alcance_temporal`). `anio` se conserva y es el año en curso.

## Alternativas descartadas

- **Reemplazar 2026 por 2027.** Las fichas partirían vacías en enero, el gate detendría la publicación por la caída de votos, y contradice la regla de D66 de no perder datos.
- **Descargar todos los años cada semana.** Duplica las consultas a la fuente y la duración del job para traer datos que ya no cambian.
- **Editar el año a mano.** Depende de que alguien se acuerde.

## Consecuencias

- La captura definitiva de un año cerrado sostiene todos los cortes posteriores. Borrarla obliga a descargar de nuevo el año completo.
- Hasta fines de enero cada corrida descarga dos años; después, solo el año en curso.
- El tamaño de cada ficha crece con el periodo. Al 2026-12-23 una ficha pesa cerca de 1 MB (42 KB comprimida). Si llega a molestar en un teléfono, el paso siguiente es separar los votos por año; hoy no hace falta.

## Verificación

- `Rscript 50_documentacion/andamios/50_verificar_refresh_p113.R`, sin red: casos «anno nuevo», «anno cerrado» y «guarda».
- Regresión con las capturas del 2026-12-23: 947 JSON iguales salvo `anios`, la nota de alcance y la hora de generación.
- Año nuevo simulado con el pipeline completo, cortes 2027-02-01 y 2027-03-08: se conservan los 287977 votos de 2026, se suman los de 2027 y no se vuelve a pedir ningún dato de 2026.
