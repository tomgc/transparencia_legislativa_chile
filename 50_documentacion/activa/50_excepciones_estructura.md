# Excepciones a la estructura canónica

Lo que queda fuera de la estructura de POLITICA §1.1 o de su nomenclatura, con su motivo. La lee `95_censar_estructura.R` del kit: una fila que ya no calza con nada aparece en el censo como `excepcion_sin_uso`.

| ruta | regla | motivo |
|---|---|---|
| `docs/` | raiz | GitHub Pages solo publica desde la raíz o desde `docs/` |
| `docs/data/proyectos/` | nomenclatura | el nombre de cada archivo es el número de boletín, identificador oficial que lleva guion |
| `40_salidas/json/proyectos/` | nomenclatura | misma razón: es la salida de la que `docs/data/` es copia |
| `docs/assets/fonts/` | nomenclatura | nombres de origen de las tipografías, citados por la hoja de estilos |
| `.github/workflows/refresh-semanal.yml` | nomenclatura | GitHub identifica el workflow por este nombre y de él depende su historial de corridas |
| `50_documentacion/activa/documentacion_tecnica_v1.md` | prefijo_50 | nombre fijado por POLITICA §2 (`documentacion_tecnica_vN.md`) |
| `50_documentacion/activa/exploracion_api_camara.md` | prefijo_50 | lo escribe con ese nombre `50_documentacion/andamios/31_explorar_api_camara.R`, y `andamios/` no se reescribe |
