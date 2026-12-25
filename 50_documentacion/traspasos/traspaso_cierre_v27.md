# Traspaso de cierre v27: transparencia_legislativa_chile

## 1. Identificación

- **Proyecto:** `transparencia_legislativa_chile` (portal de transparencia legislativa del Congreso de Chile, serverless, GitHub Pages).
- **Versión:** v27. **Fecha de cierre:** 2026-12-25. **Sesión:** 27 (abierta el 2026-12-24 sobre el traspaso v26).
- **Foco:** P-105, el barrido de dato personal, y P-94, la sección «Proyectos por comisión». Se agregó P-116, dos textos que la fuente entrega mal y el portal publicaba.
- **Entorno:** sesión de chat (Opus 5.6) con las carpetas del repositorio y del kit conectadas desde la máquina con macOS; Claude Code en esa máquina (`claude-opus-5-6`) ejecutó dos encargos autónomos y tres mensajes cortos, con autorizaciones en lista cerrada. Cada parche se ensayó completo en el entorno de la sesión antes de entregarse.
- **Normativos usados:** POLITICA `> **Versión 6.9 — vigente.** Documento maestro único de arquitectura y` y SETTINGS `> **Versión 57.** Emitida con el protocolo de encargos v1.18 por el encargo`, idénticos en el kit y en `50_documentacion/activa/` (fuente: `md5sum`, 2026-12-25). Instrumento de cierre: `cierre_sesion_autonomo_cc_v20.md`.
- **Archivos principales modificados:** en la rama del PR #42: `10_utils/10_configuracion.R`, `10_utils/10_utils.R`, `30_procesamiento/39_consolidar_json.R`, `verificacion.yml`, `README.md`, `50_catalogo_fuentes_camara.md` y `50_verificar_textos_fuente.R` (nuevo). En las ramas de los PR #40 y #41: `10_utils/10_barrido_contenido.R` y `10_utils/10_grupos_boletin.R` (nuevos), sus dos arneses, `refresh-semanal.yml`, el paso 39, `docs/index.html` y la documentación. `main` previo al commit de cierre: `04ed983`.

## 2. Resumen ejecutivo

La sesión se propuso avanzar lo más posible con encargos exigentes en los dos pendientes grandes del traspaso v26, y ambos quedaron construidos, probados y en un PR abierto. El refresh tendrá una compuerta que mira el contenido de lo que publica y se detiene ante un dato personal o ante un archivo que no pudo mirar entero (P-105, PR #40). El portal tendrá su primera agrupación de proyectos: la comisión donde parten y cómo votó cada tendencia en la votación en general (P-94, PR #41), con la pantalla que aprobó el titular. En el camino apareció que el portal publicaba como «Unánime» 481 votaciones que fueron rechazos; se corrigió (P-116, PR #42). El #42 está listo para mergearse antes de la corrida programada del lunes 2026-12-28, para que ese refresh publique el dato corregido. Los PR #40 y #41 esperan a propósito: esa corrida tiene que probar primero el código que ya está en `main`. Los tres PR se unieron en una copia sin conflictos y con todas las pruebas en verde. Lo que falta es operativo: mergear el #42, ver esa corrida, mergear los otros dos en orden y poner al día los datos de la sección nueva.

## 3. Estado al cierre

**Qué funciona.**

| Componente | Última evidencia |
|---|---|
| Portal publicado | corte 2026-12-24, sin cambios en esta sesión: `main` no recibió código ni datos |
| P-116 en su rama | PR #42, cabeza `cafc55f`, corrida 51795583019 en verde; arneses 21, 19 y 60 casos, 0 fallas (fuente: reporte de Claude Code, 2026-12-25) |
| P-105 en su rama | PR #40, cabeza `2431ab0`, corrida 51709726236 en verde: 430 casos, 0 fallas; 1981 archivos limpios (fuente: `50_evaluacion.md` de P-105 y reporte de Claude Code) |
| P-94 en su rama | PR #41, cabeza `582eea1`; el árbol publicado es idéntico al que se probó aquí (fuente: `git rev-parse` del árbol en los dos lados). La corrida del commit anterior, `60558df`, en verde con 4 arneses y 2041 archivos limpios, y la de `582eea1` también, con el mismo volumen (fuente: reporte de Claude Code, 2026-12-25) |
| Los tres juntos | unidos en una copia: 5 arneses, pipeline completo y compuerta en verde (registro, 3) |

**Qué no funciona.**

| Síntoma observable | Dónde |
|---|---|
| La tramitación no se actualiza desde el 2026-11-09: el SIL responde con el desafío de Cloudflare | paso 37. Desde P-94 sí tiene efecto: el nombre de cada grupo sale de esa tramitación, y la página lo dice con su fecha |
| Las 481 votaciones siguen como «Unánime» y las 155 fichas con `&quot;` en el sitio | `docs/data/`, hasta el primer refresh que corra con el PR #42 ya mergeado |

**Sin comprobar todavía.** El refresh programado con el código vigente (duda 1) y la compuerta de contenido dentro del refresh real (duda 8).

**Delta respecto a v26.** P-105, P-94 y P-116 (nuevo) quedan construidos y se cierran con el merge de sus PR. Se abren P-117 a P-121.

## 4. Registro detallado de cambios

Las evidencias completas están en el expediente de cada encargo y en `50_documentacion/andamios/logs/20261224_registro_sesion_27.md` (citado como «registro»).

**4.1 Barrido de contenido (P-105, D72, PR #40, abierto).**
*Archivos:* `10_utils/10_barrido_contenido.R`, `50_verificar_barrido_contenido.R`, `refresh-semanal.yml`, `verificacion.yml`, `50_procedimiento_actualizacion.md`, D72. *Categoría:* automatizacion.
*Qué se hizo:* un módulo que barre todo lo versionado que el bot publica. Todo archivo nace `ilegible` y solo pasa si los bytes barridos son todos los de su contenido. Dos puertas: antes del commit del bot y en cada PR que toca código o datos.
*Por qué:* P-99 validaba rutas y nada miraba el contenido. *Cómo se verificó:* prueba de aceptación de 116 casos, arnés de 430, tres rondas de un panel adversarial con 48 defectos encontrados, y un comparador contra las versiones anteriores con 0 pérdidas no previstas.
*Tensión:* el encargo exigía que el panel no encontrara nada, y sobre patrones eso no termina nunca (error 4). La tercera ronda se cerró con un criterio finito: 0 pérdidas contra la versión anterior.

**4.2 Proyectos por comisión (P-94, D73, PR #41, abierto).**
*Archivos:* `10_utils/10_grupos_boletin.R`, `50_verificar_grupos_p94.R`, paso 39, `docs/index.html`, `indice_grupos.json` y `grupos/*.json` en los dos destinos, D73 y la documentación. *Categoría:* interfaz/dashboard.
*Qué se hizo:* los proyectos se agrupan por la terminación del boletín y el grupo se nombra por la comisión donde partió la mayoría. La medida es la votación en general, por tendencia.
*Por qué:* es el objetivo declarado del proyecto, y ninguna fuente oficial nombra esos grupos. *Cómo se verificó:* dos implementaciones independientes con cifras iguales, 4257 celdas recontadas desde las capturas crudas por un auditor, y 27 roturas del módulo que el arnés detecta.
*Dependencias afectadas:* la rama sale de la de P-105, así que #40 va primero.

**4.3 Correcciones de P-94 después de su auditoría (PR #41).**
*Archivos:* los de 4.2. *Categoría:* interfaz/dashboard.
*Qué se hizo:* la ficha dice dónde partió cada proyecto votado que no salió de la comisión del título, y los grupos con uno o dos proyectos votados van al final de la lista, bajo un aviso. Se corrigieron, además, los textos que serían falsos con datos que hoy no existen.
*Por qué:* en Salud y en Defensa, el título no describía ninguno de los votos que se veían, y una sola votación podía encabezar la lista. *Cómo se verificó:* arnés de 50 a 55 casos, 9 roturas nuevas detectadas, las cifras de las 29 fichas iguales, y la página probada en dos anchos y con cada valor vacío que el contrato admite.

**4.4 Rechazos y comillas (P-116, PR #42, abierto).**
*Archivos:* `10_configuracion.R` (`DOMINIO_RESULTADO_DETALLE`), `10_utils.R` (`resultado_de_votaciones()`, `texto_nodo()`), paso 39, `50_verificar_textos_fuente.R`, `50_catalogo_fuentes_camara.md`. *Categoría:* consolidacion/salida.
*Qué se hizo:* se publica el resultado de la votación misma y no la glosa del detalle; las comillas escapadas dos veces se abren al leer el nombre.
*Por qué:* la glosa dice «Unánime» en los rechazos. *Cómo se verificó:* registro, 2.

## 5. Backlog acumulativo

Entradas nuevas con numeración provisional desde 86 (el ejecutor renumera desde disco). Ver `50_documentacion/activa/backlog_acumulativo.md`.

## 6. Bugs de la sesión

| # | Síntoma | Causa raíz | Solución | Patrón general | Estado |
|---|---|---|---|---|---|
| 1 | 481 votaciones rechazadas publicadas como «Unánime» en `proyectos/*.json` | La glosa del detalle de proyectos es errónea donde el código es 2 | `resultado_de_votaciones()` en `10_utils.R` y el paso 39 (PR #42) | Una glosa de la fuente se contrasta con los totales antes de publicarla | Resuelto en el código; en el dato, con el próximo refresh |
| 2 | `&quot;` a la vista en 155 fichas | La fuente escapa dos veces las comillas de ocho nombres | `texto_nodo()` en `10_utils.R` (PR #42) | Un texto se revisa ya leído, no solo en el XML | Igual que el 1 |
| 3 | Con un grupo sin mayoría, un partido sin clasificar o un archivo ausente, la página nueva diría algo falso | Se probó con los datos de hoy y no con los vacíos que admite el contrato | `docs/index.html` (PR #41) | Una pantalla se prueba con cada valor nulo de su contrato | Resuelto |

Criterio de verificación: cada corrección falla con el código anterior y pasa con el nuevo.

## 7. Aprendizajes y restricciones descubiertas

**A128: un panel adversarial sobre patrones no se cierra por ausencia de hallazgos.** *Regla:* el criterio de salida es finito: una lista cerrada de clases de pérdida y 0 pérdidas contra la versión anterior. *Contexto:* tres rondas encontraron 48 defectos y ninguna quedó vacía. *Ejemplo:* P-105.

**A129: un código de la fuente vale para el servicio que lo entrega.** *Regla:* antes de traducir un código, mirar si otro servicio de la misma API usa el mismo número para otra cosa, y avisar si un día contradice al dato principal. *Ejemplo:* rechazado es 2 en un servicio de la Cámara y 0 en otro.

**A130: una pantalla se prueba con cada valor vacío que su contrato permite.** *Regla:* por cada campo que puede ser `null`, un juego de datos con ese `null`. *Ejemplo:* tres textos falsos que ningún dato de hoy mostraba (error 7).

**A131: un rótulo que nombra una institución no suma a su homónima.** *Regla:* la Comisión de Salud de la Cámara y la del Senado se cuentan aparte, y toda frase del tipo «N de M» se contrasta con un caso antes de mostrarla. *Ejemplo:* 19 de 19 que eran 11 (error 3).

**A132: un comparador se calibra por categoría.** *Regla:* si el control positivo da cero en una categoría donde debía encontrar algo, ese cero tampoco vale en la medición real. *Principio:* A106. *Ejemplo:* error 5.

**A133: la compuerta de contenido mira lo que se va a commitear.** *Regla:* los archivos se agregan con `git add` antes de correrla; si el disco y el staging difieren, se detiene, y es correcto.

**A134: para una corrección de uno a tres pasos basta un parche con su script de comprobación.** *Regla:* el script imprime cada valor esperado y trae un control que tiene que fallar. *Ejemplo:* tres mensajes de esta sesión, ninguno con una desviación.

## 8. Decisiones de diseño

| Id | Decisión | Decide | Dónde está |
|---|---|---|---|
| D72 | El refresh mira el contenido de lo que publica, y limpio es una conclusión, no el valor por omisión | sesión | `decisiones/20261224_decision_barrido_contenido.md` (PR #40) |
| D73 | Los proyectos se agrupan por la terminación del boletín y se nombran por la comisión donde parten; la medida es la votación en general | titular (rótulo, medida y pantalla) | `decisiones/20261224_decision_proyectos_por_comision.md` (PR #41) |
| D74 | El resultado de una votación sale del voto nominal; el código del detalle solo cubre las que no lo tienen, y deja de usarse si los votos lo desmienten | sesión | `50_catalogo_fuentes_camara.md` y registro, 2 |

El titular aprobó también, con maqueta, que la ficha diga dónde partió cada proyecto votado y que los grupos con uno o dos votados vayan al final (2026-12-25). Quedan dentro de D73.

## 9. Constantes y parámetros

| Constante | Antes | Ahora | Archivo | Motivo |
|---|---|---|---|---|
| `DOMINIO_RESULTADO_DETALLE` | no existía | `1` Aprobado, `2` Rechazado | `10_configuracion.R` (PR #42) | D74 |
| `.MIN_VOTACIONES_GUARDA` | no existía | `200L` | `10_grupos_boletin.R` (PR #41) | con 200 votaciones o más y ninguna «General», el paso 39 se detiene |
| Umbral de «pocos votados» | no existía | menos de 3 | `docs/index.html` (PR #41) | grupos al final de la lista |

Las listas del barrido (extensiones, tipos, detectores y campos) están declaradas al comienzo de `10_barrido_contenido.R` (PR #40). El resto, sin cambios en `10_configuracion.R`.

## 10. Arquitectura de archivos

El escáner se regenera en este cierre (`sello_escaner: regenerar`). En `main`, la única novedad de la sesión es su registro. `50_verificar_textos_fuente.R` entra con el PR #42, y los dos expedientes de `encargos/202612/`, los dos módulos y sus arneses, con los PR #40 y #41. Sin carpetas nuevas en `main`.

## 11. Pendientes y ruta sugerida

### 11.1 Inventario

**P-117: publicar lo construido (PR #42, #40 y #41).**
*Contexto:* los tres PR están completos y abiertos. El #42 va antes de la corrida del 2026-12-28. Los otros dos esperan porque esa corrida tiene que probar primero el código que ya está en `main`, y porque los grupos cuentan en derecha a dos personas que la portada muestra sin tendencia hasta ese refresh. *Tipo:* funcionalidad. *Impacto:* alto: hasta el merge, nada de P-105, P-94 ni P-116 está en producción. *Dependencias:* la corrida del 2026-12-28 en verde y su PR mergeado. *Complejidad:* baja. *Principios:* reproducibilidad.
*Precauciones:* el orden es #42, refresh, #40, #41. Si el #42 no se alcanzó a mergear antes de la corrida, va después de ese refresh y su dato se corrige en el siguiente. La rama del #41 contiene la del #40. Ningún merge sin autorización del titular.
*Enfoque sugerido:* (0) comprobar si el #42 está mergeado; (1) revisar el PR del refresh con el fragmento de §13; (2) mergear #40; (3) poner al día los grupos en la rama del #41 con el segundo fragmento de §13, para que salgan con el corte vigente; (4) mergear #41; (5) agregar P-116 a los últimos cambios de `CLAUDE.md`, que se dejó fuera para no chocar con los otros dos PR.
*Criterio de éxito:* Pages sirve la sección «Proyectos por comisión» con el mismo corte que la portada, y el refresh siguiente termina en verde con `COMPUERTA DE CONTENIDO: PASA` en su registro.

**P-118: una página por proyecto.**
*Contexto:* el JSON de cada proyecto (carpeta `proyectos/`) se publica completo (autores, tramitación, votaciones y materias) y ninguna pantalla lo muestra. Desde P-94, la ficha de una comisión lista proyectos que no se pueden abrir. *Tipo:* funcionalidad. *Impacto:* alto: une las dos secciones del portal. *Dependencias:* P-117. *Complejidad:* media. *Principios:* D42, no agregar glosas que la fuente no trae.
*Precauciones:* la pantalla exige su propia maqueta aprobada. La tramitación es del 2026-11-09 y hay que decirlo. En una votación por artículo o indicación, votar a favor puede ir contra el proyecto. Quedan datos raros de la fuente (registro, 4). A130.
*Enfoque sugerido:* sesión que abra con una maqueta sobre dos proyectos reales, uno con muchas votaciones y otro sin ninguna.
*Criterio de éxito:* cada boletín de la ficha de una comisión y de la ficha de una persona abre su página, y sus cifras coinciden con un recuento desde la captura cruda.

**P-119: la auditoría del corte publicado no cubre lo nuevo.**
*Contexto:* `50_auditar_corte_publicado.R` recuenta votos, mociones y asistencia, y no mira los grupos ni el resultado de las votaciones: por eso P-116 pasó inadvertido. Tampoco invoca la guarda de locale (advertencia del cierre v26). *Tipo:* deuda técnica. *Impacto:* medio. *Dependencias:* P-117. *Complejidad:* baja. *Principios:* A125. *Precauciones:* no puede usar funciones del pipeline. *Enfoque sugerido:* agregar los dos recuentos y la guarda. *Criterio de éxito:* sobre el corte vigente termina en 0, y falla si se altera una cifra de un grupo o un resultado.

**P-120: archivar `50_verificar_guarda_bot.R`.**
*Contexto:* dos de sus fases salen en 1 porque esperan un estado de agosto. No está en CI y lo que protegía lo cubren los arneses vigentes. *Tipo:* deuda técnica. *Impacto:* bajo. *Dependencias:* ninguna. *Complejidad:* baja. *Principios:* un arnés en rojo permanente enseña a ignorar el rojo. *Precauciones:* mirar antes si alguna de sus fases en verde no tiene reemplazo. *Enfoque sugerido:* `git mv` a `_archivo/`. *Criterio de éxito:* ningún `50_verificar_*.R` de `andamios/` termina en 1 sobre `main`.

**P-121: contar o no las votaciones «Únicas» de los tratados.**
*Contexto:* los tratados se votan una sola vez y completos, y la fuente marca esa votación como «Única». La sección nueva cuenta solo la votación en general y lo dice, así que la Comisión de Relaciones Exteriores aparece sin votaciones: 13 de sus 20 proyectos se votaron. *Tipo:* funcionalidad. *Impacto:* medio, sobre un grupo. *Dependencias:* decisión del titular; P-117. *Complejidad:* baja. *Principios:* D73. *Precauciones:* la glosa «Única» cubre también enmiendas del Senado, que no miden apoyo al proyecto: solo servirían las de primer y segundo trámite. *Enfoque sugerido:* maqueta de esa ficha con y sin ellas. *Criterio de éxito:* decisión registrada en D73.

**Tramitación sin actualizar (consecuencia aceptada de D63).**
*Contexto:* sin cambios desde v26, salvo que ahora nombra los grupos. *Tipo:* bloqueo externo. *Impacto:* medio: un proyecto ingresado después del 2026-11-09 no tiene comisión conocida, y la página lo dice. *Precauciones:* ⚠️ no eludir el desafío ni proponer escribir al Senado. *Criterio de éxito:* duda 6.

**Divergencia de P-103, para el kit.** Sin cambios: SETTINGS §2.1 y el instrumento de cierre tratan distinto el recuento `diferido`. Aquí no tiene efecto.

**Diferidos sin cambio:** P-2 (`RebajaAsistencia` y `RebajaQuorum`), P-54 (PAT-01 como precondición estructural), pipeline del Senado, P-104 (vive fuera de este repositorio).

### 11.2 Evaluación de deuda técnica

*Zonas frágiles.* (1) El barrido detecta formas y no significados: no ve nombres de personas ni fechas de nacimiento, y lo declara en su encabezado. (2) La terminación 10 sostiene su rótulo con 11 de 19 proyectos; si pierde la mayoría, el grupo pasa a llamarse por su terminación, y la página ya lo maneja. (3) El control de conteos no mira resultados de votaciones: un cambio como el de P-116 no aparece en el PR del bot.
*Oportunidades.* En la página nueva, el foco del teclado no pasa al título al abrir una ficha. Se corrige junto con P-118.

### 11.3 Auditoría de cierre (POLITICA 5.6, preguntas «Cierre»)

| # | Pregunta | Respuesta |
|---|---|---|
| 2 | ¿El pipeline corre de cero sin intervención? | **Sí**, sin red y con los tres PR unidos (registro, 3). En GitHub, con el código vigente: duda 1 |
| 5 | ¿Cada transformación crítica tiene check? | **Sí**, contando los PR abiertos: el contenido de las capturas (#40), los grupos (#41) y los resultados (#42) |
| 6 | ¿Outputs reproducibles e idempotentes? | **Sí**: los 60 archivos de grupos salen iguales byte a byte en macOS y en Linux |
| 7 | ¿Decisiones metodológicas como constantes? | **Sí** (§9) |
| 8 | ¿Nombres sin tildes, ñ ni espacios? | **Sí en el árbol vivo**; un nombre con espacio en `andamios/`, congelado |
| 9 | ¿Guarda de locale instalada, idéntica y vista fallar? | **Sí** en instalación e identidad (fuente: `md5sum` contra la plantilla, 2026-12-25). Falta en `50_auditar_corte_publicado.R` (P-119) |

### 11.4 Compuerta de dudas (SETTINGS §2.1)

Las que se podían medir hoy se midieron: la unión de los tres PR y el procedimiento para poner al día los grupos (registro, 3). Las que siguen dependen de una corrida o de un merge futuros, y ninguna antecede a una operación irreversible. Las seis primeras vienen de v26.

| # | `supuesto` | `predicado` | `medicion` |
|---|---|---|---|
| 1 | El código de `main` corre en GitHub igual que en el ensayo | la corrida programada del 2026-12-28 termina en `success`, abre un PR cuya única ruta fuera de datos es `10_utils/10_configuracion.R`, y en su índice 1054 y 1119 tienen tendencia `derecha` | `gh run list -R tomgc/transparencia_legislativa_chile -w refresh-semanal.yml -L 3` y el primer fragmento de §13 |
| 2 | El segundo intento se omite si la semana ya tiene rama | en la corrida del 2026-12-30, el job `decidir` imprime `correr=no` | `gh run view -R tomgc/transparencia_legislativa_chile --log` sobre esa corrida, filtrando `correr=` |
| 3 | El aviso de acumulados funciona con el `gh` real | con un PR de refresh anterior abierto, el título del nuevo contiene «anteriores sin mergear:» | `gh api` sobre el PR nuevo, campo `title` |
| 4 | El primer corte de 2027 suma sin perder 2026 | en el PR del 2027-01-04 las fichas traen `anios` 2026 y 2027, y el control de conteos queda en OK | el cuerpo del PR y `jq .votaciones.anios` sobre un perfil de la rama |
| 5 | La captura definitiva de 2026 se hace una vez | después del corte 2027-02-08 no existe una captura `20270208` de 2026 en `20_insumos/camara/` | `git ls-files '20_insumos/camara/20270208_*_2026_*'` vacío |
| 6 | La tramitación vuelve sola cuando el SIL responda | en el primer corte con el SIL en HTTP 200, el PR deja de avisar tramitación heredada | el cuerpo de ese PR |
| 7 | El primer refresh posterior al merge del #42 publica bien los rechazos y las comillas | en la rama de ese refresh, 0 archivos de `docs/data/` con `"Unánime"` como resultado o con `&quot;` | las dos últimas líneas del primer fragmento de §13 |
| 8 | La compuerta de contenido pasa dentro del refresh real | el registro del primer refresh posterior al merge del #40 trae `COMPUERTA DE CONTENIDO: PASA` | `gh run view -R tomgc/transparencia_legislativa_chile --log` sobre esa corrida, filtrando `COMPUERTA` |
| 9 | `verificacion.yml` corre también en los PR que abre el bot | existe una corrida de `verificacion.yml` sobre la rama `refresh/2026-12-28` | `gh run list -R tomgc/transparencia_legislativa_chile -w verificacion.yml -b refresh/2026-12-28` |
| 10 | La sección nueva se ve en Pages como en el ensayo | después del merge del #41, `data/indice_grupos.json` en Pages es idéntico al de `main` y su `corte` es el de la portada | `curl` del archivo publicado contra `git show origin/main:docs/data/indice_grupos.json` |

No existe `50_documentacion/andamios/logs/auditorias_log.md` (fuente: `ls`, 2026-12-25), así que la subsección «Auditoría de cifras» se omite.

### 11.5 Ruta sugerida para la próxima sesión

| Prioridad | Qué | Panel | Criterio de éxito |
|---|---|---|---|
| Al abrir | Comprobar el PR #42, la corrida del 2026-12-28 y su PR (dudas 1, 7 y 9) | No | el de las dudas |
| 1 | **P-117:** mergear en orden y publicar la sección nueva | No | el de §11.1 |
| 2 | **P-118:** una página por proyecto, desde una maqueta | Sí, al evaluar el encargo | el de §11.1 |
| 3 | **P-119:** ampliar la auditoría del corte publicado | No | el de §11.1 |

**Por qué este orden:** si la corrida del 28 falló, es un bug activo y pasa a ser el foco (criterio 1 de SETTINGS §1.2.4). Si no, lo construido y sin publicar va antes que lo nuevo. **Conviene diferir:** P-121 a una decisión del titular con maqueta, y P-120 a la próxima vez que se toque el bot.
**Ruta alternativa:** el pipeline del Senado, si el titular prefiere ampliar el alcance. Antes hay que medir qué parte depende del SIL, que sigue bloqueado.

## 12. Instrucciones específicas para la próxima sesión

Heredadas y vigentes:

- ⚠️ **NO** afirmar la versión de un documento normativo sin transcribir su línea de encabezado leída en el turno.
- ⚠️ **NO** dar por vigente ninguna cifra de este traspaso: corte, hashes, conteos, estado de PR y cobertura se remiden.
- ⚠️ **NO** agrupar pendientes por afinidad temática: el criterio es cómo se verifica cada uno (A115).
- ⚠️ **NO** cerrar un falso positivo de una guarda sin medir antes si el código que audita puede producirlo.
- ⚠️ **NO** medir equivalencia de código con `deparse()`: no ve comentarios (A111).
- ⚠️ **NO** afirmar que un conjunto de defectos comparte causa sin medirlo (A113).
- ⚠️ **NO** usar `gh pr list` para el estado de un PR: endpoint propio (`gh api`, ruta `pulls` y su número).
- ⚠️ **NO** hacer `checkout` cruzando un commit que versiona o desversiona un path sin verificar si hay copia local ignorada ahí (A109).
- ⚠️ **NO** correr `git fetch`, `pull` ni nada que escriba en `.git` desde una carpeta montada; la sesión lee con `GIT_OPTIONAL_LOCKS=0` (A118).
- ⚠️ **NO** pedir al titular que actualice la knowledge base del Project: no es fuente (A120).
- ⚠️ **NO** citar hashes del traspaso v24 ni de entradas antiguas del backlog sin pasarlos por la tabla de equivalencias del traspaso v25 §4.4: la historia fue reescrita (A117).
- ⚠️ **NO** proponer escribir al Senado ni a otra institución por el bloqueo del SIL: el titular lo descartó. Tampoco eludir el desafío de Cloudflare.
- ⚠️ **NO** redactar ni asignar una tarea que depende de una decisión que va en el mismo mensaje.
- ⚠️ **NO** correr el inventario de versionado en un clon y dar su resultado por el de la estación (A124).
- ⚠️ **NO** declarar cerrado un pendiente solo porque el arnés está en verde (A125).
- ✅ **ANTES** de creerle un cero a un arnés de detección, calibrarlo con señuelos y declarar el volumen barrido en el mismo bloque (A106, A108).
- ✅ **ANTES** de aceptar un veredicto de panel, verificar que el panelista superó su control negativo.
- ✅ **ANTES** de mergear cualquier PR, medir qué más arrastra su rama.
- ✅ **ANTES** de mergear un PR de refresh, medir su `merge-base` con `main`, las rutas fuera de datos y `20_insumos/territorio/` (§13).
- ✅ **ANTES** del primer acto de un turno cuya fecha cambió, remedir candado, último hash citado y normativos del kit (A116).
- ✅ **ANTES** de agregar un paso al pipeline, registrarlo en los cuatro sitios que nombra `CLAUDE.md` (`PASOS`, `PASOS_EXTRACCION`, `INTERMEDIOS_PIPELINE`, `CAPTURAS_POR_PASO`).
- ✅ **ANTES** de versionar una fuente nueva, agregarla con su medición a `50_datos_versionados_autorizados.md`.
- ✅ **AL** recibir un reporte de Claude Code, abrir diciendo que se leyó y qué se verificó.
- 🔒 `sellar()`, `leer_sellado()` y `validar_corte()` no se tocan.
- 🔒 `10_utils/10_utils.R` no adquiere dependencias de paquetes.
- 🔒 `DIRECTORIOS_CRUDO` es declaración única: ampliarla amplía lo que el bot versiona.
- 🔒 `20_insumos/territorio/` no lo commitea el bot (D5).
- 🔒 Los intermedios no se versionan (D24).
- 🔒 `main` no recibe escrituras automáticas ni push directo del bot.
- 🔒 Ninguna captura cruda ya escrita se modifica ni se borra.
- 🔒 `sin_registro` no se imputa, ni en el dato ni en la presentación.
- 🔒 R es el único lenguaje del pipeline y de sus pruebas.
- 🔒 `git` siempre con `-C` y ruta absoluta, `gh` siempre con `-R` salvo `gh api`, `git add` siempre con ruta acotada.
- 🔒 Las capturas `20_insumos/camara/*_diputados.rds` son el historial de quienes se fueron (D66).
- 🔒 La primera captura de un año cerrado hecha desde el 30 de enero es definitiva y no se borra (D67).
- 🔒 Ninguna persona, sesión, votación ni cese declarado ya publicado desaparece del portal (D66, D70).
- 🔒 `fix/encargo-a-derivacion-y-barrido` queda en `e965649` hasta que el PR #40 esté mergeado. Después deja de ser insumo y el titular decide si se borra.

Nuevas de v27:

- ⚠️ **NO** mergear el PR #40 ni el #41 antes de ver en verde la corrida del 2026-12-28, ni el #41 antes que el #40.
- ⚠️ **NO** agregar una excepción para callar un falso positivo del barrido: se corrige el detector, con su caso en el arnés (D72).
- ⚠️ **NO** presentar un grupo de proyectos como tema: su nombre es la comisión donde partió la mayoría (D73).
- ⚠️ **NO** escribir en la carpeta del repositorio mientras Claude Code corre un encargo.
- ✅ **ANTES** de publicar una glosa de la fuente, contrastarla con los totales o con otro servicio (A129).
- ✅ **ANTES** de dar por buena una pantalla, probarla con cada valor vacío de su contrato (A130).
- ✅ **ANTES** de cambiar una pantalla aprobada, mostrar la maqueta: una decisión por vez.

## 13. Fragmentos de código de referencia

Revisión de un PR del refresh antes de mergearlo. Se corre en la estación, después de que Claude Code hizo `fetch`; la fecha es la del corte.

```bash
RAIZ="$HOME/Projects/transparencia_legislativa_chile"
g(){ GIT_OPTIONAL_LOCKS=0 git -C "$RAIZ" "$@"; }
r=origin/refresh/2026-12-28; mb=$(g merge-base "$r" origin/main)
g rev-list --left-right --count "$r"...origin/main
g diff --name-only "$mb" "$r" | grep -vE '^(20_insumos/(camara|senado)|40_salidas/json|docs/data)/'
g diff --name-only "$mb" "$r" | grep -c '^20_insumos/territorio/'
g diff --name-only --diff-filter=D "$mb" "$r" | wc -l
g show "$r:docs/data/indice_diputados.json" | jq -c '.[] | select(.id == "1054" or .id == "1119") | [.id, .partido, .tendencia]'
g grep -lE '"Unánime"' "$r" -- docs/data/proyectos | wc -l
g grep -l '&quot;' "$r" -- docs/data | wc -l
```

Esperado: 1 adelante y 0 atrás; solo `10_utils/10_configuracion.R`; 0; 0; tendencia `derecha` en los dos; 0; 0. Las dos últimas dan 65 y 164 mientras el PR #42 no esté en `main`.

Poner al día los grupos en la rama del PR #41, con el refresh y el PR #40 ya mergeados. Lo corre Claude Code en la raíz del repositorio, con el árbol limpio; el pipeline va en un clon del temporal y sin red.

```bash
git fetch origin
git switch feat/p94-proyectos-por-comision
git merge --no-edit origin/main
D=$(mktemp -d); git clone -q --no-hardlinks . "$D/clon"
(cd "$D/clon" && http_proxy=http://127.0.0.1:9 https_proxy=http://127.0.0.1:9 Rscript -e 'source("00_run_all.R"); run_all()')
for r in 40_salidas/json docs/data; do cp "$D/clon/$r/indice_grupos.json" "$r/"; cp "$D/clon/$r"/grupos/*.json "$r/grupos/"; done
git add -- 40_salidas/json/indice_grupos.json 40_salidas/json/grupos docs/data/indice_grupos.json docs/data/grupos
git diff --cached --name-only
Rscript -e 'source("10_utils/10_utils.R"); source("10_utils/10_barrido_contenido.R"); quit(status = compuerta_contenido())'
```

Esperado: 7 pasos ejecutados; solo rutas de grupos en el listado; `COMPUERTA DE CONTENIDO: PASA`. Después van el commit, el push y la corrida de `verificacion.yml`. Probado el 2026-12-25 con el PR #42 y el #40 unidos.

Auditoría independiente de lo publicado, con el corte ya en el árbol (el segundo comando consulta la API):

```bash
Rscript 50_documentacion/andamios/50_auditar_corte_publicado.R
Rscript 50_documentacion/andamios/50_auditar_corte_publicado.R --red
```

Los patrones estables del proyecto viven en `CLAUDE.md` y en `documentacion_tecnica_v1.md`.

## 14. Síntesis para la apertura

- **Dónde quedó:** la compuerta de contenido del refresh (P-105) y la sección «Proyectos por comisión» (P-94) están construidas y probadas, en los PR #40 y #41, abiertos a propósito hasta ver la corrida del lunes 2026-12-28. La corrección de los 481 rechazos publicados como «Unánime» (P-116) está en el PR #42, listo para mergearse antes de esa corrida.
- **Foco propuesto:** P-117, publicar lo construido. Criterio de éxito: Pages sirve la sección «Proyectos por comisión» con el mismo corte que la portada, y el refresh siguiente termina en verde con `COMPUERTA DE CONTENIDO: PASA`. Con eso listo, P-118: una página por proyecto, que abre con una maqueta.
- **Acciones al abrir:** (1) `/apertura` en Claude Code; (2) leer este traspaso del disco; (3) comprobar si el PR #42 se mergeó antes del 2026-12-28 y medir las dudas 1, 7 y 9 de §11.4 con el primer fragmento de §13; (4) mergear en orden: refresh, #40 y #41, este último con sus grupos al día.
- **Contingencias:**
  - si la corrida del 2026-12-28 falló, entonces ese bug es el foco y los PR #40 y #41 esperan.
  - si el PR #42 sigue abierto, entonces se mergea después del refresh y antes del #40, y la duda 7 se mide en el refresh siguiente.
  - si hay más de un PR de refresh abierto, entonces se mergea solo el más reciente y los demás se cierran sin merge.
  - si la compuerta de contenido detiene un refresh, entonces se sigue «Si la compuerta de contenido detiene», en `50_procedimiento_actualizacion.md`.
  - si ya pasó el 2027-01-04, entonces se mide también la duda 4.
- **Insumos de la próxima sesión:**
  1. *Normativos* (no se adjuntan; se leen de `gobernanza/` del kit o de `activa/`): `POLITICA_PROYECTO.md` (`> **Versión 6.9 — vigente.** Documento maestro único de arquitectura y`) y `SETTINGS_Y_PROMPTS_OPERACIONALES.md` (`> **Versión 57.** Emitida con el protocolo de encargos v1.18 por el encargo`).
  2. *Opcionales:* `CLAUDE.md` si la sesión corre en Claude Code; el protocolo de encargos del kit para P-118.
  3. *Específicos:* `traspaso_cierre_v27.md` (del disco con la carpeta conectada; si no, adjunto). Las evaluaciones de P-105 y P-94 están en las ramas de sus PR.
- **Nota final obligatoria:** si algún archivo listado cambió entre sesiones, adjuntar la versión más actualizada al abrir y avisarlo debajo del mensaje de apertura.

## 15. Errores del asistente

**Error 1**

| Campo | Contenido |
|---|---|
| `momento` | Maqueta del rótulo de P-94 |
| `disparador` | asistente lo señaló espontáneamente |
| `que_paso` | Mostró porcentajes por tendencia sumando todas las votaciones, también artículos, indicaciones y admisibilidad |
| `regla_violada` | userPreferences, marcador de fuente (cifras); D42 |
| `causa_raiz` | Usó la tabla más a mano sin mirar qué mide cada tipo de votación |
| `salvaguarda_presente` | userPreferences |
| `patron` | PAT-13, la cifra medía otra cosa que lo que el rótulo prometía |
| `gatillo_observable` | `cifras-datos`: un porcentaje de apoyo a proyectos que incluye votaciones que no son del proyecto |
| `intentos_previos` | 0 |
| `costo` | una maqueta rehecha; la medida se corrigió antes de aprobarse |

**Error 2**

| Campo | Contenido |
|---|---|
| `momento` | Explicación de la maqueta de P-94 |
| `disparador` | asistente lo señaló espontáneamente |
| `que_paso` | Dijo que Vivienda no pasaba del 45 % en ninguna comisión; eran variantes de un mismo nombre |
| `regla_violada` | userPreferences, «Anything not read in this session is a hypothesis» |
| `causa_raiz` | Contó cadenas de texto y no comisiones |
| `salvaguarda_presente` | userPreferences |
| `patron` | PAT-01, conteo sobre texto sin normalizar |
| `gatillo_observable` | `cifras-datos`: un conteo por nombre donde la fuente escribe el nombre de varias formas |
| `intentos_previos` | 0 |
| `costo` | ninguno: corregido en el turno siguiente |

**Error 3**

| Campo | Contenido |
|---|---|
| `momento` | Pantalla de P-94 que aprobó el titular |
| `disparador` | asistente lo señaló espontáneamente (revisor de la primera ronda) |
| `que_paso` | La ficha decía que 19 de 19 proyectos partieron en la Comisión de Relaciones Exteriores de la Cámara; son 11, y 8 partieron en la del Senado |
| `regla_violada` | userPreferences, marcador de fuente (cifras) |
| `causa_raiz` | Sumó por la primera palabra del nombre sin separar las cámaras, y no contrastó la frase con un caso |
| `salvaguarda_presente` | userPreferences |
| `patron` | PAT-02, sin contrastar la frase con el dato antes de mostrarla |
| `gatillo_observable` | `cifras-datos`: un rótulo que nombra una institución y un conteo que junta dos |
| `intentos_previos` | 0 |
| `costo` | una frase falsa en la maqueta aprobada; corregida antes de publicar |

**Error 4**

| Campo | Contenido |
|---|---|
| `momento` | Criterio de salida de P-105 |
| `disparador` | asistente lo señaló espontáneamente, al evaluar el registro |
| `que_paso` | El encargo exigía que tres revisores adversariales no encontraran nada en detectores por patrones: tres rondas, 48 hallazgos y ningún cierre |
| `regla_violada` | protocolo de encargos §2.2: criterio alcanzable y verificable |
| `causa_raiz` | Tomó la ausencia de hallazgos como medida de calidad, y un conjunto abierto de formas siempre tiene otra |
| `salvaguarda_presente` | protocolo de encargos |
| `patron` | PAT-13, criterio que mide el ingenio del revisor y no el riesgo |
| `gatillo_observable` | `iteracion-sin-criterio`: un criterio de salida sin número ni lista cerrada |
| `intentos_previos` | 0 |
| `costo` | un veredicto OBSERVADO y una corrección aparte |

**Error 5**

| Campo | Contenido |
|---|---|
| `momento` | Aviso intermedio sobre la corrección de P-105 |
| `disparador` | asistente lo señaló espontáneamente (revisor independiente) |
| `que_paso` | Anunció «0 pérdidas» y ocho defectos corregidos. El comparador pasaba bytes a una versión que espera texto, así que nunca detectaba cabeceras en ella; y los corregidos eran siete |
| `regla_violada` | traspaso v26 §12: calibrar un arnés con señuelos antes de creerle un cero (A106, A108) |
| `causa_raiz` | Corrió el control positivo, vio 0 pérdidas en cabeceras donde debía haber, y no se detuvo en ese número |
| `salvaguarda_presente` | traspaso v26, CLAUDE.md |
| `patron` | PAT-02, cero sin calibrar |
| `gatillo_observable` | `cifras-datos`: un cero en una categoría donde el control positivo también da cero |
| `intentos_previos` | 0 |
| `costo` | una afirmación falsa al titular, rectificada en el mensaje siguiente; cuatro pérdidas reales que habrían llegado al PR |

**Error 6**

| Campo | Contenido |
|---|---|
| `momento` | Encargos de la sesión |
| `disparador` | asistente lo señaló espontáneamente (chequeo de la capa 1) |
| `que_paso` | Redactó un anexo de auditoría con resultados de rondas que no habían corrido, como borrador |
| `regla_violada` | protocolo de encargos §2.13; userPreferences, «Never call a record provisional» |
| `causa_raiz` | Quiso probar el formato del anexo antes de tener las cifras |
| `salvaguarda_presente` | protocolo de encargos, userPreferences |
| `patron` | PAT-01, cifras sin medición detrás |
| `gatillo_observable` | `cifras-datos`: una tabla de resultados escrita antes de la corrida |
| `intentos_previos` | 0 |
| `costo` | ninguno: no se entregó |

**Error 7**

| Campo | Contenido |
|---|---|
| `momento` | Pantalla de P-94, instalada tal cual por el encargo |
| `disparador` | asistente lo señaló espontáneamente (auditor de pantalla del encargo, R-41 a R-43) |
| `que_paso` | Tres textos de la página serían falsos con estados que el contrato admite: grupo sin rótulo, partido sin clasificar y archivo de un grupo ausente |
| `regla_violada` | especificación de P-94, contrato de los JSON |
| `causa_raiz` | Probó la página con los datos de hoy y no con los valores nulos que su propio contrato permite |
| `salvaguarda_presente` | protocolo de encargos |
| `patron` | PAT-07, los valores nulos del contrato no pasaron a la prueba de la pantalla |
| `gatillo_observable` | `restriccion-no-propagada`: el contrato admite un valor nulo y ninguna prueba de la pantalla lo usa |
| `intentos_previos` | 0 |
| `costo` | una corrección aparte sobre el PR #41, antes del merge |

### Fricciones (SETTINGS §2.2.17)

friccion: el titular preguntó cuánto le faltaba a una corrida larga («cuanto le falta?») → al lanzar un encargo se dice en qué fase conviene mirar y qué se avanza mientras tanto.

## 16. Fuera del repositorio

| qué | dónde quedó | por qué no hace falta, o cómo se vuelve a obtener |
|---|---|---|
| Historial del chat de la sesión 27, sus maquetas y los parches entregados ahí | conversación de Claude | no hace falta: lo aplicado está en los PR #40, #41 y #42, y la evidencia, en los expedientes y en el registro |
| Parches de P-116 y de la lista de P-94 | `Claude outputs/` del repositorio, que git ignora | no hacen falta: están aplicados en `cafc55f` y `582eea1`. La carpeta se puede borrar |
| Implementación de referencia de P-94, sus 21 roturas y las pruebas al azar | temporal de la sesión, que se borra | no hacen falta: las cifras que produjo están versionadas como esperado del encargo, y el arnés del repositorio detecta las mismas roturas |
| Informes de los revisores independientes de las correcciones | temporal de la sesión, que se borra | no hacen falta: sus hallazgos y qué se hizo con ellos están en `50_evaluacion.md` de P-105 y en el registro, 2 |
| Clones y archivos con prefijo `p94_`, `p105_`, `p105c_` y `p116_` | temporal de la máquina con macOS | no hacen falta: se repiten con las sondas de cada expediente. Se pueden borrar |
| Copias de los normativos y del protocolo de encargos, y notas de la sesión 24 | knowledge base y memoria del Project | no hacen falta: no son fuente desde SETTINGS v52; lo vigente está en el kit y en este traspaso |

La sesión no escribió en la knowledge base ni en la memoria de la cuenta o del Project.
