#!/bin/bash
# 50_sonda_p94.sh - Mediciones del encargo P-94. Se corre con bash desde la raiz
# del repositorio: bash <este archivo> <subcomando> [argumentos]. Solo escribe en
# "${TMPDIR:?}", con el prefijo p94_ (dos clones y sus temporales).
X=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision
A="$X/anexos"
X105=50_documentacion/encargos/202612/20261224_p105_barrido_contenido
T="${TMPDIR:?}/p94_"
RAMA=feat/p94-proyectos-por-comision
REPO=tomgc/transparencia_legislativa_chile
MOD=10_utils/10_grupos_boletin.R; ARN=50_documentacion/andamios/50_verificar_grupos_p94.R; P39=30_procesamiento/39_consolidar_json.R; VER=.github/workflows/verificacion.yml
DEC=50_documentacion/activa/decisiones/20261224_decision_proyectos_por_comision.md
n() { wc -l | tr -d ' '; }
estado_git() { git --no-optional-locks -c core.quotePath=false status --porcelain --no-renames --untracked-files=all; }
permitidas() { # patrones extendidos, anclados, de lo que cada tarea puede tocar
  case "$1" in
    T1) printf '%s\n' "$MOD" ;;
    T2) printf '%s\n' "$ARN" "$MOD" ;;
    T3) printf '%s\n' "$P39" "$VER" "$MOD" "$ARN" ;;
    T4) printf '%s\n' '(40_salidas/json|docs/data)/(indice_grupos|grupos/[0-9]{2})\.json' ;;
    T5) printf '%s\n' docs/index.html README.md CLAUDE.md 50_documentacion/activa/documentacion_tecnica_v1.md "$DEC" ;;
    T6 | todas) permitidas T3; permitidas T4; permitidas T5 ;;
  esac
}
fuera() { permitidas "$1" | sed 's/^/^/; s/$/$/' > "${T}alc.txt"; grep -vE -f "${T}alc.txt"; }
propios() { git log --format=%H "$(cat "${T}base.txt")..HEAD"; }
lineas_nuevas() { git diff -U0 "$(cat "${T}inicial.txt")" HEAD -- "$@" | grep '^+' | grep -v '^+++'; }
limpios() { # arneses limpios y con fallas en un registro
  echo "$(grep -oE '[0-9]+ casos, 0 fallas|casos: [0-9]+ \| fallas: 0($|[^0-9])' "$1" | n) limpios, $(grep -oE '[0-9]+ casos, [1-9][0-9]* fallas|casos: [0-9]+ \| fallas: [1-9][0-9]*' "$1" | n) con fallas"
}

case "$1" in
estado) # H1: el repositorio al empezar, una clave por linea
  echo "repo $(basename "$(git remote get-url origin)" .git)"
  case "$(git symbolic-ref --short HEAD)" in main | feat/p105-barrido-contenido) echo "rama de partida si" ;; *) echo "rama de partida no" ;; esac
  echo "p105 cerrado $(git ls-files "$X105/50_log.md" | n)"
  echo "sin publicar $(git rev-list --count '@{u}..HEAD')"
  echo "sin bajar $(git rev-list --count 'HEAD..@{u}')"
  git rev-parse -q --verify "refs/heads/$RAMA" > /dev/null; echo "rama local $?"
  git rev-parse -q --verify "refs/remotes/origin/$RAMA" > /dev/null; echo "rama remota $?"
  echo "stash $(git stash list | n)"
  echo "staging $(git diff --cached --name-only | n)"
  echo "arbol $(estado_git | grep -vc -e "^?? $X/" -e "^?? $X105/50_evaluacion.md$")"
  echo "insumo $(git rev-parse --short=7 origin/fix/encargo-a-derivacion-y-barrido)"
  echo "d73 $(git grep -Il 'D73' -- '*.md' '*.R' ':!50_documentacion/encargos' | n)"
  ;;
partida) # H2: los insumos y los archivos de partida son los que el redactor audito
  i=0; d=0; e=0
  while read -r b r; do
    case "$b" in final:*) continue ;; esac
    if [ "$b" = nuevo ]; then if [ -e "$r" ]; then e=$((e + 1)); echo "existe $r"; fi
    elif [ "$(git hash-object "$r")" = "$b" ]; then i=$((i + 1)); else d=$((d + 1)); echo "distinto $r"; fi
  done < "$A/50_partida_p94.txt"
  echo "iguales $i | distintos $d | nuevos que ya existen $e"
  ;;
evaluacion) # FASE 0: la evaluacion de P-105, si espera ser versionada, y si trae un dato personal o una ruta
  e="$X105/50_evaluacion.md"
  if estado_git | grep -qxF "?? $e"; then echo "evaluacion por versionar | calces $(grep -cE -e '(^|[^0-9])[0-9]{1,2}\.?[0-9]{3}\.?[0-9]{3}-[0-9kK]([^0-9]|$)' -e '/[U]sers/|/[h]ome/|/[v]ar/folders|/[p]rivate/' -e '[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[A-Za-z]{2,}' "$e")"
  else echo "evaluacion: nada que versionar"; fi
  ;;
mensaje) # el ultimo commit no atribuye nada a la herramienta
  echo "atribucion $(git log -1 --format='%B%n%an%n%ae%n%cn%n%ce' | grep -ciE 'claude|anthropic') | $(git log -1 --format=%s)"
  ;;
fijar) # guarda los valores de partida que otros subcomandos comparan
  git rev-parse HEAD~1 > "${T}base.txt"; git rev-parse --short HEAD > "${T}inicial.txt"; md5 -q "$X/50_encargo.md" > "${T}encargo_md5.txt"
  git rev-parse main > "${T}main.txt"; git rev-parse origin/main > "${T}origin_main.txt"; git config --global --list | md5 -q > "${T}config.txt"
  echo "inicial $(cat "${T}inicial.txt")"; echo "encargo_md5 $(cat "${T}encargo_md5.txt")"; echo "origin_main $(cut -c1-7 "${T}origin_main.txt")"
  ;;
aceptacion) # <nombre> [opciones de la prueba]: corre la prueba y resume
  q="$2"; shift 2
  Rscript --no-init-file "$A/50_prueba_aceptacion_p94.R" "$@" > "${T}ac_$q.txt" 2>&1; r=$?
  p=igual; [ "$(git hash-object "$A/50_prueba_aceptacion_p94.R")" = "$(awk '/50_prueba_aceptacion_p94.R$/ { print $1 }' "$A/50_partida_p94.txt")" ] || p=distinta
  echo "$(grep '^casos: ' "${T}ac_$q.txt" | tail -n 1) | rc $r | prueba $p"
  ;;
fallas) grep -E '^(FALLA|Error)' "${T}ac_$2.txt" ;;
arneses) # los tres arneses anteriores y, si existe, el de los grupos
  for a in 50_verificar_registro_pasos 50_verificar_refresh_p113 50_verificar_barrido_contenido 50_verificar_grupos_p94; do
    f="50_documentacion/andamios/$a.R"; [ -e "$f" ] || { echo "$a no existe"; continue; }
    Rscript "$f" > "${T}$a.txt" 2>&1; echo "$a rc $? $(limpios "${T}$a.txt")"
  done
  ;;
clon) # <nombre>: clona HEAD en el temporal y corre ahi el pipeline completo, sin red. Un nombre
  # que empieza con `antes` parte de hash_inicial.
  d="${T}clon_$2"; [ -e "$d" ] && { echo "ya existe el clon $2"; exit 1; }
  git clone -q --no-hardlinks . "$d" || exit 1
  [ "${2#antes}" != "$2" ] && git -C "$d" checkout -q "$(cat "${T}inicial.txt")"
  nada=http://127.0.0.1:9
  (cd "$d" && http_proxy=$nada https_proxy=$nada HTTP_PROXY=$nada HTTPS_PROXY=$nada Rscript -e 'source("00_run_all.R"); run_all()') > "${T}clon_$2.txt" 2>&1; r=$?
  echo "corrida $2 rc $r | $(grep -oE 'RESUMEN: [0-9]+ pasos ejecutados, [0-9]+ saltados' "${T}clon_$2.txt" | sed 's/RESUMEN: //') | capturas descargadas $(grep -c 'captura guardada' "${T}clon_$2.txt")"
  ;;
datos) # <nombre del clon>: los grupos del repositorio son los que produjo ese clon
  c="${T}clon_$2"; k=0; t=0; for r in 40_salidas/json docs/data; do
    for f in "$c/$r/indice_grupos.json" "$c/$r"/grupos/*.json; do g="$r${f#"$c/$r"}"; t=$((t + 1)); if cmp -s "$f" "$g"; then k=$((k + 1)); else echo "distinto $g"; fi; done; done
  echo "iguales $k de $t | en el repositorio $(ls 40_salidas/json/indice_grupos.json docs/data/indice_grupos.json 40_salidas/json/grupos/*.json docs/data/grupos/*.json 2> /dev/null | n)"
  ;;
peso) # bytes de los sesenta archivos de grupos: lo que T4 le agrega a la compuerta
  echo "bytes $(cat 40_salidas/json/indice_grupos.json docs/data/indice_grupos.json 40_salidas/json/grupos/*.json docs/data/grupos/*.json | wc -c | tr -d ' ')"
  ;;
alcance) # <tarea>: lo que cambio en el arbol cae en su ALCANCE, y el encargo no cambio
  estado_git | cut -c4- | sed 's/^"//; s/"$//' | grep -v "^$X/" | LC_ALL=C sort > "${T}cambios.txt"
  echo "fuera $(fuera "$2" < "${T}cambios.txt" | n)"; fuera "$2" < "${T}cambios.txt"
  echo "rutas $(n < "${T}cambios.txt")"
  if [ "$(md5 -q "$X/50_encargo.md")" = "$(cat "${T}encargo_md5.txt")" ]; then echo "encargo igual"; else echo "encargo distinto"; fi
  ;;
textos) # T5: la pantalla y cada documento quedaron como los dejo la sesion redactora
  k=0; t=0
  while read -r b r; do case "$b" in final:*) t=$((t + 1)); if [ "final:$(git hash-object "$r" 2> /dev/null)" = "$b" ]; then k=$((k + 1)); else echo "distinto $r"; fi ;; esac; done < "$A/50_partida_p94.txt"
  echo "textos iguales $k de $t"
  ;;
invariantes) # seccion 3 del encargo, una clave por candado
  I=$(cat "${T}inicial.txt")
  echo "crudo $(git diff --name-only "$I" HEAD -- 20_insumos | n)"
  echo "publicado antes $(git diff --name-only "$I" HEAD -- 40_salidas docs/data | grep -vE '/(indice_grupos|grupos/[0-9]{2})\.json$' | n)"
  echo "pipeline $(git diff --name-only "$I" HEAD -- 10_utils 30_procesamiento 00_run_all.R .github | grep -vxF -e "$MOD" -e "$P39" -e "$VER" | n)"
  echo "insumos $(git diff --name-only "$I" -- "$X/50_encargo.md" $(awk -v a="$A/" 'index($2, a) == 1 { print $2 }' "$A/50_partida_p94.txt") "$A/50_sonda_p94.sh" "$A/50_partida_p94.txt" | n)"
  echo "fuera de alcance $(git diff --name-only "$I" HEAD | fuera todas | grep -v -e "^$X/50_log.md$" -e "^$A/50_[0-9a-z_]*\.txt$" -e '^50_documentacion/encargos/50_indice_encargos.md$' | n)"
  k=0; for h in $(propios); do git merge-base --is-ancestor "$h" origin/main && k=$((k + 1)); done
  echo "main $([ "$(git rev-parse main)" = "$(cat "${T}main.txt")" ] && echo igual || echo distinto) $k"
  echo "rama de la sesion 24 $(git rev-parse --short=7 origin/fix/encargo-a-derivacion-y-barrido)"
  m=0; for h in $(propios); do m=$((m + $(git log -1 --format='%B%n%an%n%ae%n%cn%n%ce' "$h" | grep -ciE 'claude|anthropic'))); done
  echo "atribucion $m"
  echo "rut $(lineas_nuevas . | grep -cE '(^|[^0-9])[0-9]{1,2}\.?[0-9]{3}\.?[0-9]{3}-[0-9kK]([^0-9]|$)')"
  echo "rutas absolutas $(lineas_nuevas '*.R' '*.yml' '*.html' | grep -cE "[\"'](/[U]sers/|/[h]ome/|~/|[A-Za-z]:[\\\\/])|(^|[^A-Za-z0-9_.])setwd[[:space:]]*\(")"
  echo "raya larga $(lineas_nuevas 10_utils 30_procesamiento 50_documentacion/andamios 50_documentacion/activa .github docs/index.html README.md CLAUDE.md | grep -c "$(printf '\342\200\224')")"
  echo "config $([ "$(git config --global --list | md5 -q)" = "$(cat "${T}config.txt")" ] && echo igual || echo distinta)"
  echo "encargo $([ "$(md5 -q "$X/50_encargo.md")" = "$(cat "${T}encargo_md5.txt")" ] && echo igual || echo distinto)"
  ;;
remoto) # despues de un git fetch: si otra sesion publico en main, y que toco
  k=$(git rev-list --count "$(cat "${T}origin_main.txt")..origin/main"); a=$(git diff --name-only "$(cat "${T}origin_main.txt")" origin/main | n)
  echo "origin/main avanzo $k | rutas del alcance $((a - $(git diff --name-only "$(cat "${T}origin_main.txt")" origin/main | fuera todas | n)))"
  ;;
plantados) # control positivo de los detectores de 'invariantes' y de 'alcance'
  g=-
  echo "rut $(printf '+x %s.%s.%s%s%s\n+y 18232-25\n' 12 345 678 "$g" 5 | grep -cE '(^|[^0-9])[0-9]{1,2}\.?[0-9]{3}\.?[0-9]{3}-[0-9kK]([^0-9]|$)')"
  echo "atribucion $(printf '%s: Claude <x>\nfeat: algo\n' 'Co-Authored-By' | grep -ciE 'claude|anthropic')"
  echo "raya $(printf 'a \342\200\224 b\nc\n' | grep -c "$(printf '\342\200\224')")"
  echo "alcance $(printf '%s\n' 10_utils/10_utils.R docs/data/perfiles/1009.json docs/data/grupos/13.json CLAUDE.md | fuera todas | n)"
  e() { [ "$(md5 -q "$1")" = "$(cat "${T}encargo_md5.txt")" ] && echo igual || echo distinto; }
  { cat "$X/50_encargo.md"; echo x; } > "${T}enc.txt"; echo "encargo $(e "$X/50_encargo.md") $(e "${T}enc.txt")"
  ;;
compuerta) # la compuerta de P-105 sobre lo versionado, con su volumen
  Rscript -e 'source("10_utils/10_utils.R"); source("10_utils/10_barrido_contenido.R"); quit(status = compuerta_contenido())' > "${T}compuerta.txt" 2>&1; r=$?
  l=$(grep 'bytes barridos' "${T}compuerta.txt" | tail -n 1)
  echo "$(grep -oE 'COMPUERTA DE CONTENIDO: (PASA|DETIENE)' "${T}compuerta.txt" | tail -n 1) | rc $r | archivos $(echo "$l" | grep -oE '[0-9]+ archivo' | grep -oE '[0-9]+') | bytes $(echo "$l" | grep -oE '[0-9]+ bytes barridos' | grep -oE '[0-9]+')"
  ;;
auditor) # <ronda> <cifras|pantalla> <clon>: carpeta de trabajo de un auditor, sin el modulo ni
  # la prueba. Las tendencias salen del clon: el indice publicado es de un refresh anterior.
  d="${T}auditor_$2_$3"; c="${T}clon_$4"; [ -e "$d" ] && { echo "ya existe la carpeta"; exit 1; }
  [ -e "$c/docs/data/indice_diputados.json" ] || { echo "no existe el clon $4"; exit 1; }
  t="$d"; [ "$3" = pantalla ] && t="$d/data"
  mkdir -p "$t" && cp "$A/50_auditores_p94.md" "$d/contrato.md" && cp docs/data/indice_grupos.json "$c/docs/data/indice_diputados.json" "$t/" && cp -R docs/data/grupos "$t/grupos" || { echo "carpeta incompleta"; exit 1; }
  if [ "$3" = cifras ]; then
    mkdir "$d/proyectos" && cp docs/data/proyectos/*.json "$d/proyectos/" &&
      cp 20_insumos/camara/20261224_votos_long_2026_tope-inf.rds 20_insumos/camara/20261224_detalle_proyectos_xml_2026_tope-inf.rds "$d/" || { echo "carpeta incompleta"; exit 1; }
  else
    git diff "$(cat "${T}inicial.txt")" HEAD -- docs/index.html README.md CLAUDE.md 50_documentacion/activa > "$d/cambios.txt" &&
      cp docs/index.html README.md CLAUDE.md 50_documentacion/activa/documentacion_tecnica_v1.md "$DEC" "$A/50_decisiones_p94.md" "$d/" || { echo "carpeta incompleta"; exit 1; }
  fi
  echo "archivos $(find "$d" -type f | n)"
  ;;
ci) # <hash> [segundos] [otra]: espera la corrida de verificacion.yml de ese commit y resume.
  # Con `otra` pasa por alto la ultima que resumio completa: es para un relanzamiento sobre el
  # mismo commit, y se puede repetir hasta que la nueva termine.
  no=0; [ "${4:-}" = otra ] && no=$(cat "${T}ci_id.txt" 2> /dev/null || echo 0)
  h=$(git rev-parse "$2"); lim="${3:-540}"; t0=$(date +%s); id=; s=
  while [ $(($(date +%s) - t0)) -lt "$lim" ]; do
    id=$(gh run list -R "$REPO" -w verificacion.yml -b "$RAMA" -L 10 --json databaseId,headSha --jq ".[] | select(.headSha == \"$h\" and .databaseId != $no) | .databaseId" | head -n 1)
    if [ -n "$id" ]; then s=$(gh run view "$id" -R "$REPO" --json status,conclusion --jq '.status + " " + (.conclusion // "")'); case "$s" in completed*) break ;; esac; fi
    sleep 15
  done
  [ -n "$id" ] || { echo "sin corrida"; exit 1; }
  case "$s" in completed*) ;; *) echo "corrida en curso"; exit 1 ;; esac
  gh run view "$id" -R "$REPO" --log > "${T}ci.txt" 2> /dev/null
  [ -s "${T}ci.txt" ] || { echo "corrida $s, registro todavia vacio"; exit 1; }
  echo "$id" > "${T}ci_id.txt"
  l=$(grep 'bytes barridos' "${T}ci.txt" | tail -n 1)
  echo "corrida $s"
  echo "arneses $(limpios "${T}ci.txt")"
  echo "$(grep -oE 'COMPUERTA DE CONTENIDO: (PASA|DETIENE)' "${T}ci.txt" | tail -n 1) | archivos $(echo "$l" | grep -oE '[0-9]+ archivo' | grep -oE '[0-9]+') | bytes $(echo "$l" | grep -oE '[0-9]+ bytes barridos' | grep -oE '[0-9]+')"
  ;;
privacidad)
  set -- "$X/50_log.md"; for f in "$A"/50_0_*.txt "$A"/50_r_*.txt "$A"/50_t[0-9]_*.txt "$A"/50_medir_*.txt; do [ -e "$f" ] && set -- "$@" "$f"; done
  echo "archivos $#"
  grep -lE '(^|[^0-9])[0-9]{1,2}\.?[0-9]{3}\.?[0-9]{3}-[0-9kK]([^0-9]|$)' "$@"; echo "rut rc $?"
  grep -lE '/[U]sers/|/[h]ome/|/[v]ar/folders|/[p]rivate/' "$@"; echo "rutas rc $?"
  grep -lE '[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[A-Za-z]{2,}' "$@"; echo "correo rc $?"
  ;;
log) # FASE L paso 7
  L="$X/50_log.md"
  echo "lineas $(n < "$L") | primera $(head -n 1 "$L") | termina en salto $(tail -c 1 "$L" | n)"
  for p in '^### FASE' '^esperado:' '^- faltante: esperado de' '^obtenido:' '^## J'; do echo "$p: $(grep -c -e "$p" "$L")"; done
  Rscript --no-init-file "$HERRAMIENTAS_DEV_PATH/encargos_autonomos/medir.R" --revisar="$L" 2> /dev/null | grep '^esperado:'
  ;;
*) echo "subcomando desconocido: $1"; exit 2 ;;
esac
