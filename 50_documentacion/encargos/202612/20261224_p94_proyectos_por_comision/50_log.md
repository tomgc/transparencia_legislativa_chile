---
expediente: 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision
repo: transparencia_legislativa_chile
protocolo: "v1.18"
encargo_md5: "7a3a06a4d99c6574c4f2d196e5dfff2a"
origen: ninguno
inicio: 2026-12-24T23:48:47-03:00
fin: 2026-12-25T00:14:40-03:00
hash_inicial: "920688a"
hash_final: "e1ce6d5"
auditoria_redaccion: {nivel: 3, puntaje: 8, rondas: 3, bloquea: 5, corregir: 32, menor: 40, menor_abiertos: 1, completa: "si"}
resultado_meta: cumplida
tareas: {completadas: 6, congeladas: 0, no_ejecutadas: 0}
fase_r: {veredicto: "APROBADO CON ADVERTENCIAS", bloquea: 0, repara: 0, advierte: 9, reparados: 0}
invariantes: {pasa: 10, total: 10}
errores_por_origen: {ejecucion: 8, encargo: 1, protocolo: 0, entorno: 1}
dudas_abiertas: 4
intervenciones_humanas: 1
compactaciones_contexto: {n: 1, fases: ["FASE R"]}
subagentes: {opus: 3, intermedios: 0}
ejecucion: {celda: C-COD, modelo: claude-opus-5-6, esfuerzo: high, orquestacion: secuencial}
tiempos: {estimacion_min: sin_base, duracion_min: 26, espera_humana_min: no_medible, duracion_activa_min: 25, desvio_estimacion: no_medible}
push: "autorizado"
---

# Log: p94_proyectos_por_comision

- **Meta:** el portal publica la sección «Proyectos por comisión», calculada desde la especificación, probada, conectada al paso 39, con sus datos, su pantalla y sus documentos; PR abierto y sin merge. Cierra P-94.
- **Fecha:** 2026-12-24
- **Repo y rama:** `transparencia_legislativa_chile`, `feat/p94-proyectos-por-comision`, creada desde `feat/p105-barrido-contenido`
- **EXPEDIENTE:** `50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision`; **ORIGEN:** ninguno
- **ENTORNO:** Claude Code en la máquina con macOS del titular, sesión nueva en la raíz del repositorio, modo auto; red solo hacia GitHub
- **EJECUCIÓN:** celda C-COD; modelo `claude-opus-5-6`; esfuerzo `high`; orquestación secuencial; **ESTIMACIÓN:** sin base (n < 5). Orquestación real: secuencial
- **AUDITORÍA DE REDACCIÓN:** nivel 3 (puntaje 8), 3 rondas, sesión completa; el detalle está en el anexo del encargo
- **Grafo:** T2 requiere T1; T3 requiere T1 y T2; T4 requiere T3; T5 requiere T4; T6 requiere T1, T2, T3, T4 y T5
- **Plan de concurrencia:** auditores: 2 simultáneos, por ronda; el pipeline corre en FASE 0 y otra vez con el paso 39 nuevo, nunca a la vez
- **Topes:** 3 intentos por falla; 2 ciclos de reparación en FASE R; 1 reintento por comando con causa transitoria; 8 subagentes en total, 2 a la vez

## J. Juicio

- Meta y resultado: publicar la sección «Proyectos por comisión», con cifras citables, y abrir su PR sin mergear → cumplida
- Estado por tarea: T1 completada (02d202a) · T2 completada (90b97d4) · T3 completada (118c78c) · T4 completada (7655586) · T5 completada (e1ce6d5) · T6 completada (sin commit)
- Commits: 5 en 920688a..e1ce6d5 (`git log --oneline --first-parent`; sin contar `docs(encargo)`, que es hash_inicial, ni `docs(log)`), de los cuales 0 fix(auditoria).
- Auditoría (FASE R): APROBADO CON ADVERTENCIAS; hallazgos B/R/A = 0/0/9; reparados 0; abiertos 9 (R-38 a R-46). El auditor de cifras dijo PASA; el de pantalla, NO PASA por R-38 (`&quot;` en ocho nombres), que el encargo excluye reparar aquí.
- Auditoría de redacción: nivel 3 (puntaje 8); rondas 3; BLOQUEA/CORREGIR/MENOR = 5/32/40; MENOR abiertos 1
- Invariantes: 10/10 PASA; FALLA: ninguno.
- Cifras críticas: intactas (0 capturas y 0 JSON anteriores cambiaron; las nuevas coinciden con las de la sesión redactora en 52 de 52 casos y con 4257 celdas recontadas desde las capturas crudas).
- Decisiones autónomas de mayor riesgo: dejar en ADVIERTE los nueve hallazgos (descartada: retocar la página aprobada); contar aparte una tendencia fuera de las cinco (descartada: perder esos votos); un envío a comisión sin nombre no cuenta en `de` (descartada: contarlo). Todas reversibles.
- Desviaciones respecto del encargo: las mediciones independientes corrieron a la vez, por pedido del entorno, con los mismos comandos; el inventario de FASE R se escribió durante la espera de T6.
- Calidad del encargo: 1 defectos (premisa_refutada); escapo_a: conformidad.
- Dudas abiertas: 4; las 3 más bloqueantes: ¿aviso en las fichas 02 y 11, cuyos votados no partieron en la comisión del título?; ¿aviso para los grupos con uno o dos proyectos votados?; ¿un encargo para los tres textos que serían falsos con datos que hoy no existen?
- Errores propios: 8 registrados (4.1); ninguno costó más de un turno. El que más importa: la relectura que toca después de la compactación se hizo tarde, ya escrita la FASE R (EP-06).
- Qué debe verificar el revisor por sí mismo: el módulo contra la implementación de referencia y las 21 roturas; la lectura de los títulos de las fichas 02, 11, 29 y 37 en la página.
- No publicado / queda al usuario: el merge del PR, después del refresh del 2026-12-28; las cuatro dudas; los restos del temporal.
- Ejecución: celda C-COD; modelo claude-opus-5-6; esfuerzo high; orquestación secuencial; subagentes 3 (Opus 3 de 8 declarados; intermedios 0); estimado sin base; duración 00:26 (ficha; activa 25); compactaciones de contexto 1.

## Registro por fase

### FASE −1: permisos ejercidos

dato: inicio 2026-12-24T23:47:45-03:00

- dato: lecturas previas al testigo: encargo completo (511 líneas), especificación, decisiones, sonda, prueba de aceptación, paso 39, configuración, arnés del registro de pasos y `verificacion.yml`, completos; `CLAUDE.md` en el contexto desde el arranque; `git status`, `git log` y `git branch` (escrito después: FASE −1)
- dato: antes de leer el encargo se listó la memoria de la herramienta (vacía); desde que se leyó §0.3 no se volvió a tocar (escrito después: FASE −1)
- dato: testigo, esperado `raiz_ok`, dio `raiz_ok` (escrito después: FASE −1)
- dato: lectura, edición y escritura con las herramientas sobre el testigo y `p94_lecturas.txt`, sin diálogo ni rechazo (escrito después: FASE −1)
- dato: Claude Code 2.1.358, igual o mayor que 2.1.354 (escrito después: FASE −1)
- dato: `git fetch origin` rc 0; `estado` y `partida` dieron lo esperado, y se miden otra vez en FASE 0 (escrito después: FASE −1)
- dato: subagente mínimo de tipo general: `sub ok` (escrito después: FASE −1)
- dato: `git push --dry-run`: `[new branch] HEAD -> feat/p94-proyectos-por-comision`, rc 0 (escrito después: FASE −1)
- dato: `gh workflow view` respondió, 10 corridas; `gh api pulls` dio `1`; `ci 04ed983 1` dio `sin corrida`; los dos `git apply --check`, rc 0; `98_indexar_encargos.R --modelos`, rc 0 con C-COD en `claude-opus-5-6`; `mkdir` y `cp` en el temporal, sin rechazo (escrito después: FASE −1)

Estado: completada
Commits: ninguno
Cambios sustantivos: ninguno; el testigo y las lecturas quedaron en el temporal
Verificación: las líneas `dato:` de arriba, todas con su valor esperado
Alcance: ninguna escritura en el repositorio
Regresión: no tocó código
Subagentes: 1, de prueba, tipo general, modelo y esfuerzo de la sesión
Bugs: ninguno
Decisiones autónomas: ninguna
Errores propios: EP-01 (la primera tanda de lecturas agrupó varios comandos en una llamada)
Defectos del encargo: ninguno
Fricciones de entorno: ninguna
Intervenciones humanas: ninguna visible para la sesión; los diálogos de permiso, si los hubo, no se informan al modelo
Dudas: ninguna
dato: fin 2026-12-24T23:48:38-03:00

### FASE 0: log, punto de retorno e hipótesis

dato: inicio 2026-12-24T23:48:47-03:00

H1, el repositorio al empezar.

medir: `bash 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh estado`
esperado: repo transparencia_legislativa_chile / rama de partida si / p105 cerrado 1 / sin publicar 0 / sin bajar 0 / rama local 1 / rama remota 1 / stash 0 / staging 0 / arbol 0 / insumo e965649 / d73 0
obtenido: repo transparencia_legislativa_chile / rama de partida si / p105 cerrado 1 / sin publicar 0 / sin bajar 0 / rama local 1 / rama remota 1 / stash 0 / staging 0 / arbol 0 / insumo e965649 / d73 0
medir: `git hash-object 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_partida_p94.txt 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh`
esperado: f3602ffa8f9bd593dd6aac60765fd67e3a0fe6a4 / cfa67f9c5d2dbfc58bc6ec31abafa4a9025e98f6
obtenido: f3602ffa8f9bd593dd6aac60765fd67e3a0fe6a4 / cfa67f9c5d2dbfc58bc6ec31abafa4a9025e98f6
medir: `bash 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh partida`
esperado: iguales 22 | distintos 0 | nuevos que ya existen 0
obtenido: iguales 22 | distintos 0 | nuevos que ya existen 0
medir: `bash 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh evaluacion`
esperado: evaluacion: nada que versionar
obtenido: evaluacion: nada que versionar
medir: `bash 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh mensaje`
esperado: atribucion 0 | docs(encargo): p94_proyectos_por_comision
obtenido: atribucion 0 | docs(encargo): p94_proyectos_por_comision
medir: `tail -n 1 "${TMPDIR:?}/p94_entorno.txt"`
esperado: comparadas: 9 | difieren: 0
obtenido: comparadas: 9 | difieren: 0
medir: `bash 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh arneses`
esperado: 50_verificar_registro_pasos rc 0 1 limpios, 0 con fallas / 50_verificar_refresh_p113 rc 0 1 limpios, 0 con fallas / 50_verificar_barrido_contenido rc 0 1 limpios, 0 con fallas / 50_verificar_grupos_p94 no existe
obtenido: 50_verificar_registro_pasos rc 0 1 limpios, 0 con fallas / 50_verificar_refresh_p113 rc 0 1 limpios, 0 con fallas / 50_verificar_barrido_contenido rc 0 1 limpios, 0 con fallas / 50_verificar_grupos_p94 no existe
medir: `X=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos; P="${TMPDIR:?}/p94_par_"; bash $X/50_sonda_p94.sh aceptacion control --modulo=$X/50_modulo_defectuoso_p94.R > ${P}1.txt 2>&1 & bash $X/50_sonda_p94.sh clon antes > ${P}2.txt 2>&1 & bash $X/50_sonda_p94.sh compuerta > ${P}3.txt 2>&1 & wait; cat ${P}1.txt ${P}2.txt ${P}3.txt`
esperado: casos: 44 | fallas: 31 | rc 1 | prueba igual / corrida antes rc 0 | 7 pasos ejecutados, 0 saltados | capturas descargadas 0 / COMPUERTA DE CONTENIDO: PASA | rc 0 | archivos 1981 | bytes 564578709
obtenido: casos: 44 | fallas: 31 | rc 1 | prueba igual / corrida antes rc 0 | 7 pasos ejecutados, 0 saltados | capturas descargadas 0 / COMPUERTA DE CONTENIDO: PASA | rc 0 | archivos 1981 | bytes 564578709

- dato: `fijar`: inicial 920688a; encargo_md5 7a3a06a4d99c6574c4f2d196e5dfff2a; origin_main 04ed983
- dato: sonda de entorno: R 4.5.2; Claude Code 2.1.358; HERRAMIENTAS_DEV_PATH valida; CLAUDE_CODE_EFFORT_LEVEL y CLAUDE_CODE_SUBAGENT_MODEL ausentes
- dato: a mitad de esta fase el entorno pidió que los comandos lentos terminen antes, corriendo a la vez lo que es independiente. El control de la prueba, H5 y H6 van por eso en una sola medición, con los tres comandos del encargo sin cambios. Desde T1, los arneses corren con `p94_arneses.sh`, en el temporal: los mismos comandos y el mismo recuento que `arneses` de la sonda, a la vez y con la misma salida (comprobado contra H4: idéntica)

Estado: completada
Commits: 920688a docs(encargo): p94_proyectos_por_comision
Cambios sustantivos: la rama, el encargo y sus diez anexos versionados; la evaluación de P-105 ya estaba versionada
Verificación: H1 a H6 con su valor esperado; la prueba dispara (31 de 44) contra el módulo defectuoso
Alcance: solo el log y `50_0_entorno_esperado.txt` sin versionar; encargo_md5 7a3a06a4d99c6574c4f2d196e5dfff2a
Regresión: arneses vigentes en verde; no tocó código
Subagentes: 0 (sin subagentes)
Bugs: ninguno
Decisiones autónomas: correr en paralelo las mediciones independientes; alternativa: en serie, como las escribe el encargo; reversible
Errores propios: EP-02 (dos `medir.R` en una misma tanda de llamadas, el del mensaje y el del entorno; corrieron en serie y el log quedó ordenado)
Defectos del encargo: ninguno
Fricciones de entorno: FE-01 (el límite de duración que pidió el entorno obligó a reagrupar mediciones)
Intervenciones humanas: ninguna visible para la sesión
Dudas: ninguna
dato: fin 2026-12-24T23:52:38-03:00

### FASE T1: el cálculo

dato: inicio 2026-12-24T23:52:38-03:00

- dato: el cierre de FASE 0 se escribió con un heredoc, que el encargo no admite, y con una hora estimada que se corrigió aquí con la que midió esa misma llamada (EP-03)

medir: `X=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos; bash "${TMPDIR:?}/p94_arneses.sh" > "${TMPDIR:?}/p94_par_1.txt" 2>&1 & bash $X/50_sonda_p94.sh aceptacion t1; wait; cat "${TMPDIR:?}/p94_par_1.txt"; bash $X/50_sonda_p94.sh alcance T1`
esperado: casos: 44 | fallas: 0 | rc 0 | prueba igual / 50_verificar_registro_pasos rc 0 1 limpios, 0 con fallas / 50_verificar_refresh_p113 rc 0 1 limpios, 0 con fallas / 50_verificar_barrido_contenido rc 0 1 limpios, 0 con fallas / 50_verificar_grupos_p94 no existe / fuera 0 / rutas 1 / encargo igual
obtenido: casos: 44 | fallas: 0 | rc 0 | prueba igual / 50_verificar_registro_pasos rc 0 1 limpios, 0 con fallas / 50_verificar_refresh_p113 rc 0 1 limpios, 0 con fallas / 50_verificar_barrido_contenido rc 0 1 limpios, 0 con fallas / 50_verificar_grupos_p94 no existe / fuera 0 / rutas 1 / encargo igual
medir: `S=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh; bash $S mensaje; bash $S invariantes`
esperado: atribucion 0 | feat(grupos): agrupa los proyectos por la comision donde parten y cuenta su votacion en general (P-94) / crudo 0 / publicado antes 0 / pipeline 0 / insumos 0 / fuera de alcance 0 / main igual 0 / rama de la sesion 24 e965649 / atribucion 0 / rut 0 / rutas absolutas 0 / raya larga 0 / config igual / encargo igual
obtenido: atribucion 0 | feat(grupos): agrupa los proyectos por la comision donde parten y cuenta su votacion en general (P-94) / crudo 0 / publicado antes 0 / pipeline 0 / insumos 0 / fuera de alcance 0 / main igual 0 / rama de la sesion 24 e965649 / atribucion 0 / rut 0 / rutas absolutas 0 / raya larga 0 / config igual / encargo igual

Estado: completada
Commits: 02d202a feat(grupos): agrupa los proyectos por la comision donde parten y cuenta su votacion en general (P-94)
Cambios sustantivos: `10_utils/10_grupos_boletin.R`, con los cinco nombres de la especificación y sus auxiliares con punto; solo define nombres y usa `dplyr::bind_rows`
Verificación: 44 de 44 casos de la prueba en la primera corrida medida; el control negativo (31 de 44) quedó en FASE 0
Alcance: fuera 0, rutas 1; encargo_md5 7a3a06a4d99c6574c4f2d196e5dfff2a
Regresión: los tres arneses vigentes, igual que en H4
Subagentes: 0 (sin subagentes)
Bugs: ninguno
Decisiones autónomas: donde la especificación calla, siempre la lectura que no publica algo sin medir, y todas reversibles: (1) un envío a comisión sin nombre no cuenta en `de` (alternativa: contarlo como comisión sin clave); (2) una tendencia fuera de las cinco se cuenta en `votos_sin_tendencia` (alternativa: perder esos votos o publicar una sexta fila); (3) un boletín sin guion queda sin grupo, y la suma del paso 39 se detiene (alternativa: usar el boletín entero como código); (4) el artículo del rótulo es el más frecuente de la escritura elegida, y todo empate restante se resuelve por fecha y luego por orden de caracteres, sin depender de la máquina; (5) los id de votación se ordenan como números, aunque son texto. En el corpus vigente no ocurren (2) ni (3)
Errores propios: EP-03 (heredoc y hora estimada al cerrar FASE 0, corregida)
Defectos del encargo: ninguno
Fricciones de entorno: ninguna
Intervenciones humanas: ninguna
Dudas: ninguna
dato: fin 2026-12-24T23:55:09-03:00

### FASE T2: el arnés

dato: inicio 2026-12-24T23:55:09-03:00
medir: `P="${TMPDIR:?}/p94_rota_"; bash "${TMPDIR:?}/p94_arneses.sh" > "${TMPDIR:?}/p94_par_1.txt" 2>&1 & for k in 1 2 3 4 5 6 7; do { Rscript 50_documentacion/andamios/50_verificar_grupos_p94.R --modulo="$P$k.R" > "$P$k.txt" 2>&1; echo "rc $?" > "$P$k.rc"; } & done; wait; for k in 1 2 3 4 5 6 7; do cat "$P$k.rc"; tail -n 1 "$P$k.txt"; done; Rscript 50_documentacion/andamios/50_verificar_grupos_p94.R | tail -n 1; cat "${TMPDIR:?}/p94_par_1.txt"; bash 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh alcance T2`
esperado: rc 1 / casos: 50 | fallas: 6 / rc 1 / casos: 50 | fallas: 5 / rc 1 / casos: 50 | fallas: 4 / rc 1 / casos: 50 | fallas: 2 / rc 1 / casos: 50 | fallas: 4 / rc 1 / casos: 50 | fallas: 4 / rc 1 / casos: 50 | fallas: 2 / casos: 50 | fallas: 0 / 50_verificar_registro_pasos rc 0 1 limpios, 0 con fallas / 50_verificar_refresh_p113 rc 0 1 limpios, 0 con fallas / 50_verificar_barrido_contenido rc 0 1 limpios, 0 con fallas / 50_verificar_grupos_p94 rc 0 1 limpios, 0 con fallas / fuera 0 / rutas 1 / encargo igual
obtenido: rc 1 / (22 líneas; md5 60b492e28f069540bc56eb4e108025ed; completo en 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_medir_001.txt)
medir: `S=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh; bash $S mensaje; bash $S invariantes`
esperado: atribucion 0 | test(grupos): arnes de los proyectos por comision (P-94) / crudo 0 / publicado antes 0 / pipeline 0 / insumos 0 / fuera de alcance 0 / main igual 0 / rama de la sesion 24 e965649 / atribucion 0 / rut 0 / rutas absolutas 0 / raya larga 0 / config igual / encargo igual
obtenido: atribucion 0 | test(grupos): arnes de los proyectos por comision (P-94) / crudo 0 / publicado antes 0 / pipeline 0 / insumos 0 / fuera de alcance 0 / main igual 0 / rama de la sesion 24 e965649 / atribucion 0 / rut 0 / rutas absolutas 0 / raya larga 0 / config igual / encargo igual

- dato: la primera medición de esta fase salió con 22 líneas y `medir.R` la mandó a `anexos/50_medir_001.txt`; sus líneas unidas se compararon con el `esperado:` escrito antes: iguales

| rotura | casos que fallan | rc | diferencia con el módulo |
|---|---|---|---|
| 1. entran todas las votaciones | 6 | 1 | `en_general <- rep(TRUE, nrow(v))` en vez de la glosa |
| 2. no se mira la fecha | 5 | 1 | `v <- v` en vez del filtro por `desde` |
| 3. las ausencias cuentan como emitidas | 4 | 1 | `no_vota` y `dispensado` agregados a los emitidos |
| 4. alcanza la mitad exacta | 2 | 1 | `2L * n < de` en vez de `<=` |
| 5. se comparan nombres completos | 4 | 1 | el par usa `filas$nombre` en vez de `filas$clave` |
| 6. la del Senado se suma | 4 | 1 | el par es solo `filas$clave` |
| 7. los votos sin tendencia se pierden | 2 | 1 | `votos_sin_tendencia = 0L` |

Estado: completada
Commits: 90b97d4 test(grupos): arnes de los proyectos por comision (P-94)
Cambios sustantivos: `50_documentacion/andamios/50_verificar_grupos_p94.R`, 50 casos con datos inventados, propios y no copiados de la prueba
Verificación: 50 casos, 0 fallas contra el módulo; las siete roturas dan `rc 1` con su línea final; control adicional, contra el módulo defectuoso del expediente fallan 40 de 50
Alcance: fuera 0, rutas 1; encargo_md5 7a3a06a4d99c6574c4f2d196e5dfff2a
Regresión: los tres arneses vigentes y el nuevo, en verde
Subagentes: 0 (sin subagentes)
Bugs: ninguno
Decisiones autónomas: las siete roturas se midieron en un solo `medir.R` que las corre a la vez, en vez de siete mediciones en serie; reversible
Errores propios: ninguno
Defectos del encargo: ninguno
Fricciones de entorno: ninguna
Intervenciones humanas: ninguna
Dudas: ninguna
dato: fin 2026-12-24T23:57:11-03:00

### FASE T3: el paso 39 y el control en cada PR

dato: inicio 2026-12-24T23:57:11-03:00
medir: `bash "${TMPDIR:?}/p94_arneses.sh"; bash 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh alcance T3`
esperado: 50_verificar_registro_pasos rc 0 1 limpios, 0 con fallas / 50_verificar_refresh_p113 rc 0 1 limpios, 0 con fallas / 50_verificar_barrido_contenido rc 0 1 limpios, 0 con fallas / 50_verificar_grupos_p94 rc 0 1 limpios, 0 con fallas / fuera 0 / rutas 2 / encargo igual
obtenido: 50_verificar_registro_pasos rc 0 1 limpios, 0 con fallas / 50_verificar_refresh_p113 rc 0 1 limpios, 0 con fallas / 50_verificar_barrido_contenido rc 0 1 limpios, 0 con fallas / 50_verificar_grupos_p94 rc 0 1 limpios, 0 con fallas / fuera 0 / rutas 2 / encargo igual
medir: `S=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh; T="${TMPDIR:?}/p94_"; { bash $S mensaje; bash $S invariantes; } > ${T}par_1.txt 2>&1 & bash $S clon nuevo > ${T}par_2.txt 2>&1; wait; cat ${T}par_1.txt ${T}par_2.txt; bash $S aceptacion t3 --clon=${T}clon_nuevo --antes=${T}clon_antes/40_salidas/json`
esperado: atribucion 0 | feat(consolidar): publica los proyectos por comision (P-94) / crudo 0 / publicado antes 0 / pipeline 0 / insumos 0 / fuera de alcance 0 / main igual 0 / rama de la sesion 24 e965649 / atribucion 0 / rut 0 / rutas absolutas 0 / raya larga 0 / config igual / encargo igual / corrida nuevo rc 0 | 7 pasos ejecutados, 0 saltados | capturas descargadas 0 / casos: 52 | fallas: 0 | rc 0 | prueba igual
obtenido: atribucion 0 | feat(consolidar): publica los proyectos por comision (P-94) / crudo 0 / publicado antes 0 / pipeline 0 / insumos 0 / fuera de alcance 0 / main igual 0 / rama de la sesion 24 e965649 / atribucion 0 / rut 0 / rutas absolutas 0 / raya larga 0 / config igual / encargo igual / corrida nuevo rc 0 | 7 pasos ejecutados, 0 saltados | capturas descargadas 0 / casos: 52 | fallas: 0 | rc 0 | prueba igual

Estado: completada
Commits: 118c78c feat(consolidar): publica los proyectos por comision (P-94)
Cambios sustantivos: el paso 39 carga el módulo, calcula los grupos, comprueba que suman el corpus antes de borrar, escribe `indice_grupos.json` y `grupos/<codigo>.json` y los copia a `docs/data/`; `verificacion.yml` corre el arnés nuevo con `if: always()`
Verificación: corrida completa en un clon, sin red: 7 pasos, 0 capturas descargadas; 52 de 52 casos, con G5 (las cifras de la sesión redactora y el recuento desde los perfiles) y G6 (ningún otro JSON cambió)
Alcance: fuera 0, rutas 2; encargo_md5 7a3a06a4d99c6574c4f2d196e5dfff2a
Regresión: los tres arneses vigentes y el nuevo, en verde
Subagentes: 0 (sin subagentes)
Bugs: ninguno
Decisiones autónomas: `tramitacion_al` es la captura más reciente entre los proyectos que tienen una (alternativa: la más antigua); es lo que dice la especificación, y reversible
Errores propios: ninguno
Defectos del encargo: ninguno
Fricciones de entorno: ninguna
Intervenciones humanas: ninguna
Dudas: ninguna
dato: fin 2026-12-24T23:59:13-03:00

### FASE T4: los datos del corte vigente

dato: inicio 2026-12-24T23:59:13-03:00

- dato: los sesenta archivos se copiaron con `cp` desde el clon `nuevo`; `peso` da 722832 bytes, así que la compuerta debe pasar de 1981 a 2041 archivos y de 564578709 a 565301541 bytes
medir: `S=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh; bash $S datos nuevo; bash $S alcance T4`
esperado: iguales 60 de 60 | en el repositorio 60 / fuera 0 / rutas 60 / encargo igual
obtenido: iguales 60 de 60 | en el repositorio 60 / fuera 0 / rutas 60 / encargo igual
medir: `S=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh; T="${TMPDIR:?}/p94_"; { bash $S mensaje; bash $S invariantes; } > ${T}par_1.txt 2>&1 & bash $S compuerta > ${T}par_2.txt 2>&1; wait; cat ${T}par_1.txt ${T}par_2.txt`
esperado: atribucion 0 | data(grupos): proyectos por comision al corte 2026-12-24 (P-94) / crudo 0 / publicado antes 0 / pipeline 0 / insumos 0 / fuera de alcance 0 / main igual 0 / rama de la sesion 24 e965649 / atribucion 0 / rut 0 / rutas absolutas 0 / raya larga 0 / config igual / encargo igual / COMPUERTA DE CONTENIDO: PASA | rc 0 | archivos 2041 | bytes 565301541
obtenido: atribucion 0 | data(grupos): proyectos por comision al corte 2026-12-24 (P-94) / crudo 0 / publicado antes 0 / pipeline 0 / insumos 0 / fuera de alcance 0 / main igual 0 / rama de la sesion 24 e965649 / atribucion 0 / rut 0 / rutas absolutas 0 / raya larga 0 / config igual / encargo igual / COMPUERTA DE CONTENIDO: PASA | rc 0 | archivos 2041 | bytes 565301541

Estado: completada
Commits: 7655586 data(grupos): proyectos por comision al corte 2026-12-24 (P-94)
Cambios sustantivos: `indice_grupos.json` y 29 `grupos/<codigo>.json`, en `40_salidas/json/` y en `docs/data/`, copiados del clon `nuevo`
Verificación: iguales 60 de 60; la compuerta de P-105 pasa con 60 archivos y 722832 bytes más que en H6, los calculados antes de medir
Alcance: fuera 0, rutas 60; encargo_md5 7a3a06a4d99c6574c4f2d196e5dfff2a
Regresión: no tocó código
Subagentes: 0 (sin subagentes)
Bugs: ninguno
Decisiones autónomas: ninguna
Errores propios: ninguno
Defectos del encargo: ninguno
Fricciones de entorno: ninguna
Intervenciones humanas: ninguna
Dudas: ninguna
dato: fin 2026-12-25T00:01:01-03:00

### FASE T5: la pantalla y los documentos

dato: inicio 2026-12-25T00:01:01-03:00

- dato: los dos parches pasaron `--check` y se instalaron sin error
- dato: lectura del diff de los cinco archivos contra lo que dejaron T1 a T4: nombres, rutas y comandos existen; sin frases falsas
- dato: cifras de los textos, recontadas en R sobre `docs/data/grupos/` y los intermedios del clon: 788 proyectos en 29 grupos; 117 votaciones de 102 proyectos, 15 con dos; 22 grupos con votaciones y 7 sin ellas (01, 09, 10, 16, 17, 21, 34); 663 con tramitación; 2737 votos sin tendencia; la mayoría más ajustada, 11 de 19 en la 10; un solo proyecto con tramitación en 21 y 37; comparten comisión 07 con 16 y 09 con 15; Hacienda 32,1, 38,5, 83, 100 y 99,8 %; de los 102, 81 en la comisión del rótulo, 13 en otra (12 del Senado) y 8 sin tramitación; en 02 y 11, ninguno en la del rótulo; terminación 10, 20 proyectos y 13 con una «Única» en el periodo. Todas coinciden con lo escrito
- dato: claves de JSON que lee el código nuevo de la página, extraídas del diff y buscadas en los 30 archivos: índice 4 de 4; grupo 7 de 7 en los 29 (en el índice, las 6 sin `proyectos`); comisión 4 de 4 en 29; tendencia 3 de 3 en 730 filas; proyecto 3 de 3 en 788; votación 4 de 4 en 117

medir: `S=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh; bash $S textos; bash $S alcance T5`
esperado: textos iguales 5 de 5 / fuera 0 / rutas 5 / encargo igual
obtenido: textos iguales 5 de 5 / fuera 0 / rutas 5 / encargo igual
medir: `S=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh; bash $S mensaje; bash $S invariantes`
esperado: atribucion 0 | feat(sitio): seccion de proyectos por comision, con su decision D73 (P-94) / crudo 0 / publicado antes 0 / pipeline 0 / insumos 0 / fuera de alcance 0 / main igual 0 / rama de la sesion 24 e965649 / atribucion 0 / rut 0 / rutas absolutas 0 / raya larga 0 / config igual / encargo igual
obtenido: atribucion 0 | feat(sitio): seccion de proyectos por comision, con su decision D73 (P-94) / crudo 0 / publicado antes 0 / pipeline 0 / insumos 0 / fuera de alcance 0 / main igual 0 / rama de la sesion 24 e965649 / atribucion 0 / rut 0 / rutas absolutas 0 / raya larga 0 / config igual / encargo igual

Estado: completada
Commits: e1ce6d5 feat(sitio): seccion de proyectos por comision, con su decision D73 (P-94)
Cambios sustantivos: la pantalla aprobada en `docs/index.html`, y `README.md`, `CLAUDE.md`, la documentación técnica y la decisión D73, instalados tal cual desde los parches
Verificación: textos iguales 5 de 5; cifras y claves recontadas (líneas `dato:` de arriba)
Alcance: fuera 0, rutas 5; encargo_md5 7a3a06a4d99c6574c4f2d196e5dfff2a
Regresión: los arneses no cubren la página ni los documentos; el arnés, la prueba y los datos no cambiaron desde T4, y la regresión completa corre en FASE R
Subagentes: 0 (sin subagentes)
Bugs: ninguno
Decisiones autónomas: ninguna
Errores propios: ninguno
Defectos del encargo: ninguno
Fricciones de entorno: ninguna
Intervenciones humanas: ninguna
Dudas: ninguna
dato: fin 2026-12-25T00:01:57-03:00

### FASE T6: verlo correr en GitHub

dato: inicio 2026-12-25T00:01:57-03:00

- dato: la hora de cierre de T5 se había escrito estimada y se corrigió con la medida (EP-04)

medir: `S=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh; bash $S remoto; bash $S invariantes`
esperado: origin/main avanzo 0 | rutas del alcance 0 / crudo 0 / publicado antes 0 / pipeline 0 / insumos 0 / fuera de alcance 0 / main igual 0 / rama de la sesion 24 e965649 / atribucion 0 / rut 0 / rutas absolutas 0 / raya larga 0 / config igual / encargo igual
obtenido: origin/main avanzo 0 | rutas del alcance 0 / crudo 0 / publicado antes 0 / pipeline 0 / insumos 0 / fuera de alcance 0 / main igual 0 / rama de la sesion 24 e965649 / atribucion 0 / rut 0 / rutas absolutas 0 / raya larga 0 / config igual / encargo igual
medir: `bash 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh ci e1ce6d5`
esperado: corrida completed success / arneses 4 limpios, 0 con fallas / COMPUERTA DE CONTENIDO: PASA | archivos 2041 | bytes 565301541
obtenido: corrida completed success / arneses 4 limpios, 0 con fallas / COMPUERTA DE CONTENIDO: PASA | archivos 2041 | bytes 565301541

Estado: completada
Commits: ninguno
Cambios sustantivos: la rama quedó publicada en `origin` en e1ce6d5; ningún archivo cambió
Verificación: corrida 51713811971 de `verificacion.yml` sobre e1ce6d5, en verde, con los cuatro arneses y la compuerta con el mismo volumen que en la máquina
Alcance: fuera 0; encargo_md5 7a3a06a4d99c6574c4f2d196e5dfff2a
Regresión: la propia corrida, en Linux
Subagentes: 0 (sin subagentes)
Bugs: ninguno
Decisiones autónomas: durante la espera se escribió el inventario de FASE R, se armaron las carpetas de los auditores y se re-derivaron las filas propias (alternativa: esperar sin avanzar); reversible
Errores propios: EP-04 (hora de cierre de T5 estimada, corregida)
Defectos del encargo: ninguno
Fricciones de entorno: ninguna
Intervenciones humanas: ninguna
Dudas: ninguna
dato: fin 2026-12-25T00:06:24-03:00

### FASE R: auditoría y reparación

dato: inicio 2026-12-25T00:06:24-03:00

- dato: inventario escrito antes de auditar: `anexos/50_r_inventario.txt`, R-01 a R-37
- dato: carpetas de la ronda 1, con el clon `nuevo`: `cifras`, archivos 822; `pantalla`, archivos 39; ninguna incompleta
medir: `S=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh; bash $S invariantes; bash $S alcance todas; bash $S remoto`
esperado: crudo 0 / publicado antes 0 / pipeline 0 / insumos 0 / fuera de alcance 0 / main igual 0 / rama de la sesion 24 e965649 / atribucion 0 / rut 0 / rutas absolutas 0 / raya larga 0 / config igual / encargo igual / fuera 0 / rutas 0 / encargo igual / origin/main avanzo 0 | rutas del alcance 0
obtenido: crudo 0 / publicado antes 0 / pipeline 0 / insumos 0 / fuera de alcance 0 / main igual 0 / rama de la sesion 24 e965649 / atribucion 0 / rut 0 / rutas absolutas 0 / raya larga 0 / config igual / encargo igual / fuera 0 / rutas 0 / encargo igual / origin/main avanzo 0 | rutas del alcance 0
medir: `S=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh; T="${TMPDIR:?}/p94_"; bash ${T}arneses.sh > ${T}par_1.txt 2>&1 & bash $S aceptacion r --clon=${T}clon_nuevo --antes=${T}clon_antes/40_salidas/json > ${T}par_2.txt 2>&1 & wait; cat ${T}par_1.txt ${T}par_2.txt; bash $S datos nuevo; bash $S textos; bash $S plantados`
esperado: 50_verificar_registro_pasos rc 0 1 limpios, 0 con fallas / 50_verificar_refresh_p113 rc 0 1 limpios, 0 con fallas / 50_verificar_barrido_contenido rc 0 1 limpios, 0 con fallas / 50_verificar_grupos_p94 rc 0 1 limpios, 0 con fallas / casos: 52 | fallas: 0 | rc 0 | prueba igual / iguales 60 de 60 | en el repositorio 60 / textos iguales 5 de 5 / rut 1 / atribucion 1 / raya 1 / alcance 2 / encargo igual distinto
obtenido: 50_verificar_registro_pasos rc 0 1 limpios, 0 con fallas / 50_verificar_refresh_p113 rc 0 1 limpios, 0 con fallas / 50_verificar_barrido_contenido rc 0 1 limpios, 0 con fallas / 50_verificar_grupos_p94 rc 0 1 limpios, 0 con fallas / casos: 52 | fallas: 0 | rc 0 | prueba igual / iguales 60 de 60 | en el repositorio 60 / textos iguales 5 de 5 / rut 1 / atribucion 1 / raya 1 / alcance 2 / encargo igual distinto

- dato: respuesta del auditor de cifras: `anexos/50_r_auditor_1_cifras.txt`, md5 bc44c3ea7e064d06d0a2087db94fba26
- dato: respuesta del auditor de pantalla: `anexos/50_r_auditor_1_pantalla.txt`, md5 f0468da41492662e80ca7f35005082f8
- dato: las re-derivaciones propias corrieron con `p94_rederiva.R` y `p94_lectura.R` (R, sobre los JSON de `proyectos/` y los intermedios del clon) y las de los hallazgos con `p94_hallazgos.js` (las funciones de `docs/index.html` corridas en node), los tres en el temporal
- dato: el auditor de pantalla dijo NO PASA por H1. Los nueve hallazgos se reprodujeron. Ninguno es una cifra errónea ni un error que rompa la página, y todos quedan en ADVIERTE con su razón en la tabla

| id | afirmación | comando de re-derivación | esperado | obtenido | severidad | acción | commit | re-verificación |
|---|---|---|---|---|---|---|---|---|
| R-01 | cada cifra publicada sale de las capturas crudas | auditor de cifras, desde los dos `.rds` crudos | 0 diferencias | 4257 celdas, 117 votaciones y 16203 votos emitidos, 0 diferencias; detectó sus cinco alteraciones | ninguna | ninguna | no aplica | no aplica |
| R-02 | textos ciertos y página que no se rompe | auditor de pantalla, 29 fichas en un navegador | sin hallazgos | nueve hallazgos, R-38 a R-46; 0 cifras erróneas, 0 errores de JavaScript | ninguna | ver R-38 a R-46 | no aplica | no aplica |
| R-03 | la prueba da 44 de 44 sin clon | `aceptacion r`, que los incluye | 0 fallas | 52 casos, 0 fallas | ninguna | ninguna | no aplica | no aplica |
| R-04 | el arnés detecta las siete roturas | corrida contra el módulo defectuoso, otra versión rota | fallas | 40 de 50 | ninguna | ninguna | no aplica | no aplica |
| R-05 | corrida completa sin red, 52 de 52 | `aceptacion r` sobre el mismo clon | 52, 0 fallas | 52, 0 fallas | ninguna | ninguna | no aplica | no aplica |
| R-06 | los sesenta archivos son los del clon | el módulo del repositorio sobre los intermedios, comparado por md5 | 29 de 29 | 29 de 29 iguales byte a byte | ninguna | ninguna | no aplica | no aplica |
| R-07 | la compuerta pasa con 2041 archivos | la misma compuerta en GitHub, Linux | 2041 y 565301541 | iguales | ninguna | ninguna | no aplica | no aplica |
| R-08 | los cinco textos son los depositados | `textos` | 5 de 5 | 5 de 5 | ninguna | ninguna | no aplica | no aplica |
| R-09 | `verificacion.yml` en verde | `ci e1ce6d5` | success, 4 limpios | success, 4 limpios | ninguna | ninguna | no aplica | no aplica |
| R-10 | 788 proyectos, 29 grupos, 663 con tramitación | recuento sobre `docs/data/proyectos/` | 788, 29, 663 | 788, 29, 663 | ninguna | ninguna | no aplica | no aplica |
| R-11 | 117 votaciones, 102 proyectos, 15 dobles, 22 grupos | recuento sobre `proyectos_detalle` | iguales | iguales | ninguna | ninguna | no aplica | no aplica |
| R-12 | la más ajustada es 11 de 19; 21 y 37 con uno solo | rótulos rehechos sin el módulo, 29 grupos | iguales | `n` y `de` iguales en 29 de 29 | ninguna | ninguna | no aplica | no aplica |
| R-13 | comparten 07 con 16 y 09 con 15 | la misma tabla | iguales | iguales | ninguna | ninguna | no aplica | no aplica |
| R-14 | 81, 13 y 8; en 02 y 11, ninguno | la misma tabla, sobre los votados | iguales | iguales | ninguna | ninguna | no aplica | no aplica |
| R-15 | Hacienda, 32 a 100 % y 50 a 59 % | recuento sobre `votos` | iguales | 32,1 a 100 y 50 a 59 | ninguna | ninguna | no aplica | no aplica |
| R-16 | terminación 10: 20 proyectos, 13 con «Única» | recuento sobre `proyectos_detalle` | 20 y 13 | 20 y 13 | ninguna | ninguna | no aplica | no aplica |
| R-17 | cinco cambiaron de militancia, dos hoy independientes | `inicios_militancia` posteriores al 2026-03-11 | 5 y 2 | 7 inicios: 5 cambios y 2 personas que asumieron el 2026-12-21; 2 independientes | ninguna | ninguna | no aplica | no aplica |
| R-18 | los diez candados en PASA | `invariantes` | el de la sección 3 | igual | ninguna | ninguna | no aplica | no aplica |
| R-19 | un envío sin nombre no cuenta y hoy no cambia nada | envíos en los JSON contra los del módulo | iguales | 663 y 663 | ninguna | ninguna | no aplica | no aplica |
| R-20 | ningún voto se pierde | emitidos en general contra publicados | iguales | 16203 y 16203 | ninguna | ninguna | no aplica | no aplica |
| R-21 | sin guion, el paso 39 se detiene antes de borrar | corpus alterado y orden de las líneas del paso | suma distinta; control antes de borrar | 787 de 788; control en la 645, borrado en la 651 | ninguna | ninguna | no aplica | no aplica |
| R-22 | los empates no dependen del orden | tablas reales barajadas | idéntico | idéntico | ninguna | ninguna | no aplica | no aplica |
| R-23 | medir a la vez no cambia resultados | arneses en paralelo contra H4, en serie | iguales | iguales | ninguna | ninguna | no aplica | no aplica |
| R-24 | README.md no contradice lo construido | lectura del diff | sin contradicción | sin contradicción; ver R-45 | ninguna | ninguna | no aplica | no aplica |
| R-25 | CLAUDE.md no contradice lo construido | lectura del diff | sin contradicción | sin contradicción | ninguna | ninguna | no aplica | no aplica |
| R-26 | la documentación técnica no contradice lo construido | lectura del diff | sin contradicción | sin contradicción | ninguna | ninguna | no aplica | no aplica |
| R-27 | D73 no contradice lo construido | lectura del diff y R-10 a R-17 | sin contradicción | sin contradicción; ver R-40 | ninguna | ninguna | no aplica | no aplica |
| R-28 | la página lee claves que existen | claves del diff contra 30 archivos | todas | todas | ninguna | ninguna | no aplica | no aplica |
| R-29 | auxiliares con punto, solo dplyr | `ls()` del entorno del módulo | cinco sin punto | cinco sin punto, ocho con punto, sin `::` | ninguna | ninguna | no aplica | no aplica |
| R-30 | corte en «y a las» y signos del final | dos textos inventados | Salud; Turismo | Salud; Turismo | ninguna | ninguna | no aplica | no aplica |
| R-31 | a igual número de comas, la más frecuente | filas inventadas | «a, b» | «a, b» | ninguna | ninguna | no aplica | no aplica |
| R-32 | tendencia del partido actual | `tendencia_de_partido()` sobre el partido vigente | idéntica | idéntica | ninguna | ninguna | no aplica | no aplica |
| R-33 | `tramitacion_al` null sin tramitación | la expresión del paso con todo NA | null | null | ninguna | ninguna | no aplica | no aplica |
| R-34 | los mismos datos dan los mismos bytes | R-06 | 29 de 29 | 29 de 29 | ninguna | ninguna | no aplica | no aplica |
| R-35 | orden del bloque del paso 39 | líneas del archivo | proyecto, cálculo, suma, borrado, escritura, control, copia, control | 630, 640, 645, 651, 662, 667, 672, 681 | ninguna | ninguna | no aplica | no aplica |
| R-36 | ni pasos ni intermedios nuevos | `git diff --name-only` sobre el orquestador y `10_utils` | 0 | 0 | ninguna | ninguna | no aplica | no aplica |
| R-37 | arnés sin red ni escritura, en `verificacion.yml` | `grep` | 0 usos; `if: always()` | 0 usos; `if: always()` | ninguna | ninguna | no aplica | no aplica |
| R-38 | H1 y C1: ocho nombres de la terminación 10 muestran `&quot;` | funciones de la página en node; recuento en `docs/data` | sin entidades a la vista | 16 apariciones en la ficha 10; las traen también `proyectos/` y los 155 perfiles ya publicados | ADVIERTE | no se repara: el defecto nace en el corpus, es anterior y el encargo lo excluye (sección 11, paso 36) | ninguno | no aplica |
| R-39 | H2: «Proyectos que parten en» titula fichas cuyos votados partieron en otra (02 y 11) | texto de la ficha 11; R-14 | título cierto para lo que muestra | cierto para el grupo (34 de 36), no para sus 2 votados | ADVIERTE | no se repara: es el título aprobado (S27-17), la bajada da el conteo y la nota lo advierte; queda como duda | ninguno | no aplica |
| R-40 | H3: un grupo con un solo proyecto votado se ve igual que uno con diecinueve | orden por distancia y texto de la fila 37 | aviso a la vista | la fila dice «1 de 1 proyecto»; no hay aviso; la 37 queda segunda y la 29 cuarta por distancia | ADVIERTE | no se repara: opinión sobre el diseño aprobado; lo que D73 afirma de la pantalla es cierto; queda como duda | ninguno | no aplica |
| R-41 | H4: un 404 de un grupo que existe dice que ningún boletín termina así | mensaje con 404 y lectura del código | mensaje de carga | el mensaje falso | ADVIERTE | no se repara: hoy no ocurre, el paso 39 se detiene si falta un archivo en la copia; queda como duda | ninguno | no aplica |
| R-42 | H5: sin rótulo, la nota sigue diciendo que el nombre es la comisión mayoritaria | ficha 02 con `comision` nula | nota coherente | la nota lo contradice | ADVIERTE | no se repara: los 29 tienen rótulo; queda como duda | ninguno | no aplica |
| R-43 | H6: con un partido sin clasificar, la nota atribuiría sus votos a no militar | texto de la nota | nota cierta | hoy cierta (solo IND); dejaría de serlo | ADVIERTE | no se repara: hoy es cierta; queda como duda | ninguno | no aplica |
| R-44 | H7: «Alguno puede haberse votado de otra forma» se queda corto en la 10 | texto de la ficha 10; R-16 | 13 de 20 | cierto, impreciso | ADVIERTE | no se repara: no es falso | ninguno | no aplica |
| R-45 | H8: la página no nombra al SIL como fuente de la tramitación | `grep` en README y página | fuente a la vista | README la nombra; la página no | ADVIERTE | no se repara: incompleto y no falso | ninguno | no aplica |
| R-46 | H9: «cada archivo declara su corte» (S27-25) | claves de las 29 fichas | corte en cada una | 0 de 29; solo lo trae el índice, como pide la especificación | ADVIERTE | no se repara: la frase está en un anexo depositado; DE-01 | ninguno | no aplica |

| ronda | rol | volumen recorrido | control propio | hallazgos | veredicto |
|---|---|---|---|---|---|
| 1 | cifras | 4257 celdas, 29 rótulos, 117 votaciones, 18135 filas de voto | cinco alteraciones, las cinco detectadas | 1 (C1, el mismo H1) | PASA |
| 1 | pantalla | 29 fichas, 290 celdas de datos y 220 de pantalla, todas las líneas nuevas de cinco archivos | una cifra alterada, detectada | 9 (H1 a H9), todos en ADVIERTE | NO PASA |

- dato: sobre N13: el auditor recibió el índice del clon, como manda la sonda, y por eso no ve a las dos personas sin tendencia; en `docs/data/indice_diputados.json` de la rama siguen siendo dos (PCCH), así que la condición de mergear después del refresh sigue vigente
- dato: el contexto se compactó una vez, en esta fase, con el auditor de pantalla todavía corriendo. La relectura del encargo y del log se hizo tarde, durante FASE L y antes de `docs(log)`; no cambió ninguna clasificación (EP-06)
- dato: **los auditores pasan** por la regla del paso 10: el de cifras dijo PASA, y cada hallazgo del de pantalla quedó en ADVIERTE con su razón
- dato: **veredicto global: APROBADO CON ADVERTENCIAS** (0 BLOQUEA, 0 REPARA, 9 ADVIERTE)

Estado: completada
Commits: ninguno
Cambios sustantivos: ninguno; no hubo ciclo de reparación
Verificación: invariantes, alcance, remoto, regresión completa y controles plantados, con sus esperados; 37 afirmaciones re-derivadas y nueve hallazgos reproducidos
Alcance: fuera 0, rutas 0; encargo_md5 7a3a06a4d99c6574c4f2d196e5dfff2a
Regresión: cuatro arneses, 52 casos de la prueba, 60 datos y 5 textos, en verde
Subagentes: 2, auditores de cifras y de pantalla, tipo general, modelo y esfuerzo de la sesión
Bugs: ninguno
Decisiones autónomas: clasificar en ADVIERTE los nueve hallazgos (alternativa: reparar los textos de R-41 a R-43 en la página, que el encargo solo admite si un defecto la rompe); reversible
Errores propios: EP-05 (en T1 a T4, el commit salió en la misma tanda que su medición, antes de leer el resultado) y EP-06
Defectos del encargo: DE-01
Fricciones de entorno: ninguna
Intervenciones humanas: ninguna
Dudas: cuatro, consolidadas en el cierre
dato: fin 2026-12-25T00:12:58-03:00

## Cierre
medir: `bash 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh alcance todas`
esperado: fuera 0 / rutas 0 / encargo igual
obtenido: fuera 0 / rutas 0 / encargo igual

1. **Resumen de la sesión.** El portal tiene la sección «Proyectos por comisión»: cálculo escrito desde la especificación, arnés de 50 casos, paso 39 y `verificacion.yml` conectados, datos del corte 2026-12-24, pantalla y documentos instalados, corrida de GitHub en verde. Las cifras coinciden con las de la sesión redactora y con el recuento de un auditor desde las capturas crudas. El auditor de pantalla dejó nueve hallazgos, ninguno de cifras, todos en ADVIERTE.
2. **Inventario de commits** (`git log 920688a..HEAD --oneline`).
   - 02d202a feat(grupos): agrupa los proyectos por la comision donde parten y cuenta su votacion en general (P-94)
   - 90b97d4 test(grupos): arnes de los proyectos por comision (P-94)
   - 118c78c feat(consolidar): publica los proyectos por comision (P-94)
   - 7655586 data(grupos): proyectos por comision al corte 2026-12-24 (P-94)
   - e1ce6d5 feat(sitio): seccion de proyectos por comision, con su decision D73 (P-94)
3. **Tabla de auditoría.** Está en FASE R: R-01 a R-46; 0 BLOQUEA, 0 REPARA, 9 ADVIERTE.
4. **Verificación de invariantes**
   - 🔒1: PASA, crudo 0
   - 🔒2: PASA, publicado antes 0, y G6 de la prueba
   - 🔒3: PASA, pipeline 0
   - 🔒4: PASA, insumos 0 y encargo igual
   - 🔒5: PASA, main igual 0
   - 🔒6: PASA, rama de la sesión 24 en e965649
   - 🔒7: PASA, atribucion 0
   - 🔒8: PASA, rut 0
   - 🔒9: PASA, rutas absolutas 0 y raya larga 0
   - 🔒10: PASA, fuera de alcance 0 y config igual
5. **Decisiones del usuario registradas.** En el mensaje de lanzamiento: publicar la rama, correr `verificacion.yml` y abrir el PR contra `main`; ningún merge. Durante la corrida, ninguna.
6. **Estado de cifras/datos críticos.** Intactos: 0 capturas y 0 JSON anteriores cambiaron. Nuevos: 60 archivos, 722832 bytes, iguales a los del clon.
7. **Dudas y pendientes consolidados**
- duda: ¿se agrega un aviso en las fichas cuyos proyectos votados no partieron en la comisión del título (hoy 02 y 11), o basta la nota al pie? (R-39)
- duda: ¿se agrega en la lista un aviso para los grupos con uno o dos proyectos votados, que por «Mayor distancia» quedan arriba (hoy 37 y 29), o basta el conteo de cada fila? (R-40)
- duda: ¿se corrigen en un encargo propio los tres textos que serían falsos con datos que hoy no existen: grupo sin rótulo, partido sin clasificar y archivo de grupo ausente? (R-41, R-42 y R-43). El primero es el más cercano: la terminación 10 tiene 11 de 19
- duda: ¿se adelanta la corrección de `&quot;` en el paso 36, que ya se ve en los 155 perfiles y ahora también en la ficha 10? (R-38)
8. **Registro de errores**

| id | origen | tipo | fase | cita | que_ocurrio | que_debio_decir | costo | escapo_a | patron | gatillo | regla_propuesta |
|---|---|---|---|---|---|---|---|---|---|---|---|
| EP-01 | ejecucion | lectura_agrupada | FASE −1 | «una llamada por lectura» | las primeras lecturas juntaron `ls`, `wc`, `cat` y `git` en una llamada | una lectura por llamada | ninguno | no_aplica | otro | leer el encargo antes de conocer su regla de lecturas | ninguna |
| EP-02 | ejecucion | medicion_en_tanda | FASE 0 | «Un MEDIR por tanda de llamadas» | el del mensaje y el del entorno salieron en la misma tanda | uno por tanda | ninguno | no_aplica | otro | agrupar pasos seguidos | ninguna |
| EP-03 | ejecucion | comando_fuera_de_forma | FASE 0 | «ningún heredoc» | el cierre de FASE 0 se escribió con un heredoc y con una hora estimada | herramienta de edición y hora medida | llamadas_extra 1 | no_aplica | otro | cerrar una sección y abrir la otra en un solo paso | medir la hora antes de redactar el cierre |
| EP-04 | ejecucion | cifra_sin_medir | T5 | «Hora: ... date -Iseconds» | la hora de cierre de T5 se escribió estimada, por segunda vez | la hora medida | llamadas_extra 1 | no_aplica | otro | el mismo de EP-03 | la misma de EP-03 |
| EP-05 | ejecucion | orden_de_pasos | T1 a T4 | «hasta que el criterio pasa» | el commit salió en la misma tanda que su medición, antes de leer el resultado; todas coincidieron | leer el resultado y después commitear | ninguno | no_aplica | otro | ahorrar turnos | ninguna |
| EP-06 | ejecucion | orden_de_pasos | FASE R | «antes del comando siguiente se releen» | después de la compactación se siguió con los hallazgos y el cierre sin releer el encargo; la relectura se hizo en FASE L | releer primero | llamadas_extra 1 | no_aplica | otro | llegó el informe del auditor justo después de la compactación | ninguna |
| EP-07 | ejecucion | ficha_invalida | FASE L | «Se anota en la sección de la fase y en el punto 13» | la ficha, el J y el punto 13 dijeron 0 compactaciones y el validador no lo detecta; corregido a 1 antes del commit | 1, en FASE R | llamadas_extra 1 | no_aplica | otro | el mismo de EP-06 | ninguna |
| EP-08 | ejecucion | medicion_en_tanda | FASE R y FASE L | «nunca junto con una edición del log» | dos MEDIR salieron en la misma tanda que una edición del log; corrieron en serie y el log quedó en orden | en tandas separadas | ninguno | no_aplica | otro | ahorrar turnos | ninguna |
| DE-01 | encargo | premisa_refutada | FASE R | «cada archivo declara su corte» (S27-25) | las 29 fichas de grupo no traen corte; solo lo trae el índice, como pide la especificación | «el índice declara el corte» | ninguno | conformidad | otro | una decisión escrita antes de fijar el contrato | ninguna |
| FE-01 | entorno | limite_de_duracion | FASE 0 | «haz que los comandos lentos terminen antes» | el entorno pidió correr a la vez lo independiente; las mediciones se reagruparon y los arneses corren con un lanzador en el temporal | no aplica | llamadas_extra 1 | no_aplica | otro | arneses y clon en serie | una opción de la sonda que corra los arneses a la vez |

9. **Notas para el revisor.** La implementación de referencia y las 21 roturas de la sesión redactora no se corrieron aquí. Conviene mirar los dos textos de R-39 y R-40 en la página antes del merge. El conteo de 31 fallas del control se midió igual en macOS.
10. **Estado de cierre.** Queda commiteado todo lo del ALCANCE. El log y sus anexos van en `docs(log)`. Queda al titular el merge del PR, después del refresh del 2026-12-28, y retirar los `p94_*` del temporal.
11. **Calidad del encargo.** Un defecto, DE-01, sin efecto en lo publicado. La prueba, el esperado y los parches funcionaron sin ajustes. Sondeo del protocolo: ninguna regla costó más de una llamada sin evitar un riesgo real; las dos correcciones de hora evitaron un dato inventado.
12. **Fricciones de entorno.** FE-01.
13. **Intervenciones y tiempos**
- intervencion: diálogos de permiso de FASE −1 y FASE 0, si los hubo; la herramienta no los informa al modelo
   - Inicio 2026-12-24T23:48:47-03:00; el fin y la duración están en la ficha; la suma de las fases es 25 minutos. Compactaciones de contexto: 1, en FASE R, con la relectura hecha tarde (EP-06).
medir: `Rscript --no-init-file "$HERRAMIENTAS_DEV_PATH/encargos_autonomos/98_indexar_encargos.R" --repo=. --validar=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/50_log.md 2>/dev/null; echo "rc $?"`
esperado: valida 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision / rc 0
obtenido: valida 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision / rc 0
medir: `Rscript --no-init-file "$HERRAMIENTAS_DEV_PATH/encargos_autonomos/98_indexar_encargos.R" --repo=. --validar=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/50_log.md 2>/dev/null; echo "rc $?"`
esperado: valida 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision / rc 0
obtenido: valida 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision / rc 0
medir: `bash 50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision/anexos/50_sonda_p94.sh privacidad`
esperado: archivos 6 / rut rc 1 / rutas rc 1 / correo rc 1
obtenido: archivos 6 / rut rc 1 / rutas rc 1 / correo rc 1
