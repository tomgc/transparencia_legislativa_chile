# Excepciones de versionado

Archivos sin clase conocida (B15) o binarios (B14) que el proyecto versiona a propósito (POLITICA §3). La lee `95_inventariar_versionado.R` del kit.

| ruta | destino | motivo |
|---|---|---|
| `50_documentacion/andamios/muestras/wssala.wsdl` | versionar | descripción pública (WSDL, XML) del servicio de sesiones de la Cámara, evidencia de la auditoría de fuentes; no contiene datos de personas |
| `20_insumos/exploracion/**/*.html` | no_versionar | páginas descargadas de los servicios de la Cámara y del Senado: son respuesta cruda de un sondeo, no documentación propia. El código que las pidió está en `50_documentacion/andamios/exploracion/` |
| `20_insumos/exploracion/**/*.txt` | no_versionar | misma razón: cuatro respuestas crudas guardadas como texto |
