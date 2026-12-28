#!/bin/bash
# 50_sonda_p105.sh - Mediciones del encargo P-105. Se corre con bash desde la raiz
# del repositorio: bash <este archivo> <subcomando> [argumentos]. No escribe en el
# repositorio: sus temporales van a "${TMPDIR:?}" con el prefijo p105_.
X=50_documentacion/encargos/202612/20261224_p105_barrido_contenido
A="$X/anexos"
T="${TMPDIR:?}/p105_"
RAMA=feat/p105-barrido-contenido
REPO=tomgc/transparencia_legislativa_chile
BASE=04ed983
n() { wc -l | tr -d ' '; }
estado_git() { git --no-optional-locks -c core.quotePath=false status --porcelain --no-renames --untracked-files=all; }
permitidas() { # rutas que el encargo puede tocar, por tarea
  # T2 y T3 pueden reparar lo que destapen en el modulo y en el arnes. La primera
  # linea es una centinela: un archivo de patrones vacio no se comporta igual en todo grep.
  M=10_utils/10_barrido_contenido.R; V=50_documentacion/andamios/50_verificar_barrido_contenido.R
  echo '## centinela_p105'
  case "$1" in
    T1) echo "$M" ;;
    T2) printf '%s\n' "$V" "$M" ;;
    T3) printf '%s\n' .github/workflows/refresh-semanal.yml .github/workflows/verificacion.yml "$M" "$V" ;;
    T4) printf '%s\n' 50_documentacion/activa/decisiones/20261224_decision_barrido_contenido.md 50_documentacion/activa/documentacion_tecnica_v1.md \
          50_documentacion/activa/50_procedimiento_actualizacion.md 50_documentacion/activa/50_datos_versionados_autorizados.md README.md CLAUDE.md ;;
    T5 | todas) permitidas T3; permitidas T4 ;;
  esac
}
propios() { git log --format=%H "$(cat "${T}origin_main.txt")..HEAD"; } # incluye docs(encargo)
lineas_nuevas() { git diff -U0 "$(cat "${T}inicial.txt")" HEAD -- "$@" | grep '^+' | grep -v '^+++'; }

case "$1" in
estado) # H1: el repositorio al empezar, una clave por linea
  echo "repo $(basename "$(git remote get-url origin)" .git)"
  echo "rama $(git symbolic-ref --short HEAD)"
  git merge-base --is-ancestor "$BASE" HEAD; echo "base $?"
  echo "adelante $(git rev-list --count origin/main..HEAD)"
  echo "atras $(git rev-list --count HEAD..origin/main)"
  git rev-parse -q --verify "refs/heads/$RAMA" > /dev/null; echo "rama local $?"
  git rev-parse -q --verify "refs/remotes/origin/$RAMA" > /dev/null; echo "rama remota $?"
  echo "stash $(git stash list | n)"
  echo "staging $(git diff --cached --name-only | n)"
  echo "arbol $(estado_git | grep -vc "^?? $X/")"
  echo "insumo $(git rev-parse --short=7 origin/fix/encargo-a-derivacion-y-barrido)"
  echo "d72 $(git grep -Il 'D72' -- '*.md' '*.R' ":!$X" | n)"
  ;;
partida) # H2: los insumos y los archivos de partida son los que el redactor audito
  i=0; d=0; e=0
  while read -r b r; do
    case "$b" in final:*) continue ;; esac
    if [ "$b" = nuevo ]; then if [ -e "$r" ]; then e=$((e + 1)); echo "existe $r"; fi
    elif [ "$(git hash-object "$r")" = "$b" ]; then i=$((i + 1)); else d=$((d + 1)); echo "distinto $r"; fi
  done < "$A/50_partida_p105.txt"
  echo "iguales $i | distintos $d | nuevos que ya existen $e"
  ;;
mensaje) # el ultimo commit no atribuye nada a la herramienta
  echo "atribucion $(git log -1 --format='%B%n%an%n%ae%n%cn%n%ce' | grep -ciE 'claude|anthropic') | $(git log -1 --format=%s)"
  ;;
fijar) # guarda los valores de partida que otros subcomandos comparan
  git rev-parse --short HEAD > "${T}inicial.txt"; md5 -q "$X/50_encargo.md" > "${T}encargo_md5.txt"
  git rev-parse main > "${T}main.txt"; git rev-parse origin/main > "${T}origin_main.txt"; git config --global --list | md5 -q > "${T}config.txt"
  echo "inicial $(cat "${T}inicial.txt")"; echo "encargo_md5 $(cat "${T}encargo_md5.txt")"; echo "origin_main $(cut -c1-7 "${T}origin_main.txt")"
  ;;
aceptacion) # <nombre> [opciones de la prueba]: corre la prueba y resume
  q="$2"; shift 2
  Rscript --no-init-file "$A/50_prueba_aceptacion_p105.R" "$@" > "${T}ac_$q.txt" 2>&1; r=$?
  p=igual; [ "$(git hash-object "$A/50_prueba_aceptacion_p105.R")" = "$(awk '/50_prueba_aceptacion_p105.R$/ { print $1 }' "$A/50_partida_p105.txt")" ] || p=distinta
  echo "$(grep '^casos: ' "${T}ac_$q.txt" | tail -n 1) | rc $r | prueba $p"
  ;;
fallas) grep -E '^(FALLA|Error|Se detiene)' "${T}ac_$2.txt" ;;
arneses) # los dos arneses anteriores y, si existe, el del modulo
  for a in 50_verificar_registro_pasos 50_verificar_refresh_p113 50_verificar_barrido_contenido; do
    f="50_documentacion/andamios/$a.R"; [ -e "$f" ] || { echo "$a no existe"; continue; }
    Rscript "$f" > "${T}$a.txt" 2>&1; r=$?
    echo "$a rc $r $(grep -oE '[0-9]+ casos, [0-9]+ fallas|casos: [0-9]+ \| fallas: [0-9]+' "${T}$a.txt" | tail -n 1)"
  done
  ;;
alcance) # <tarea>: lo que cambio en el arbol cae en su ALCANCE, y el encargo no cambio
  permitidas "$2" > "${T}alc.txt"
  estado_git | cut -c4- | sed 's/^"//; s/"$//' | grep -v "^$X/" | LC_ALL=C sort > "${T}cambios.txt"
  echo "fuera $(grep -vxF -f "${T}alc.txt" "${T}cambios.txt" | n)"
  cat "${T}cambios.txt"
  if [ "$(md5 -q "$X/50_encargo.md")" = "$(cat "${T}encargo_md5.txt")" ]; then echo "encargo igual"; else echo "encargo distinto"; fi
  ;;
textos) # T4: cada documento quedo como lo dejo la sesion redactora
  k=0; t=0
  while read -r b r; do case "$b" in final:*) t=$((t + 1)); if [ "final:$(git hash-object "$r" 2> /dev/null)" = "$b" ]; then k=$((k + 1)); else echo "distinto $r"; fi ;; esac; done < "$A/50_partida_p105.txt"
  echo "textos iguales $k de $t"
  ;;
invariantes) # seccion 3 del encargo, una clave por candado
  I=$(cat "${T}inicial.txt")
  echo "crudo $(git diff --name-only "$I" HEAD -- 20_insumos 40_salidas docs | n)"
  echo "utils $(git diff --name-only "$I" HEAD -- 10_utils/10_utils.R 10_utils/10_configuracion.R 10_utils/10_locale.R 10_utils/10_diff_conteos.R 30_procesamiento 00_run_all.R | n)"
  echo "insumos $(git diff --name-only "$I" -- "$X/50_encargo.md" $(awk -v a="$A/" 'index($2, a) == 1 { print $2 }' "$A/50_partida_p105.txt") "$A/50_sonda_p105.sh" "$A/50_partida_p105.txt" | n)"
  permitidas todas > "${T}alc.txt"
  echo "fuera de alcance $(git diff --name-only "$I" HEAD | grep -vxF -f "${T}alc.txt" | grep -v -e "^$X/50_log.md$" -e "^$A/50_[0-9a-z_]*\.txt$" -e '^50_documentacion/encargos/50_indice_encargos.md$' | n)"
  k=0; for h in $(propios); do git merge-base --is-ancestor "$h" origin/main && k=$((k + 1)); done
  echo "main $([ "$(git rev-parse main)" = "$(cat "${T}main.txt")" ] && echo igual || echo distinto) $k"
  echo "rama de la sesion 24 $(git rev-parse --short=7 origin/fix/encargo-a-derivacion-y-barrido)"
  m=0; i=0
  for h in $(propios); do
    a=$(git log -1 --format=%B "$h" | awk -v p='^[[:space:]]*(co-authored-by:.*(claude|anthropic)|claude-session:|(🤖[[:space:]]*)?generated with .?claude)' 'tolower($0) ~ p' | n)
    b=$(git log -1 --format='%ae%n%ce%n%an%n%cn' "$h" | grep -ciE 'anthropic|claude'); m=$((m + a)); i=$((i + b))
  done
  echo "atribucion $m $i"
  echo "rut $(lineas_nuevas . | grep -cE '[0-9]{1,2}\.?[0-9]{3}\.?[0-9]{3}-[0-9kK]([^0-9]|$)')"
  echo "correo $(lineas_nuevas 10_utils 50_documentacion/andamios .github 50_documentacion/activa README.md CLAUDE.md | grep -E '[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[A-Za-z]{2,}' | grep -vc 'users.noreply.github.com')"
  echo "rutas absolutas $(lineas_nuevas '*.R' '*.yml' | grep -cE "[\"'](/[U]sers/|/[h]ome/|~/|[A-Za-z]:[\\\\/])|(^|[^A-Za-z0-9_.])setwd[[:space:]]*\(")"
  echo "raya larga $(lineas_nuevas 10_utils 50_documentacion/andamios .github 50_documentacion/activa README.md CLAUDE.md | grep -c "$(printf '\342\200\224')")"
  echo "config $([ "$(git config --global --list | md5 -q)" = "$(cat "${T}config.txt")" ] && echo igual || echo distinta)"
  echo "encargo $([ "$(md5 -q "$X/50_encargo.md")" = "$(cat "${T}encargo_md5.txt")" ] && echo igual || echo distinto)"
  ;;
remoto) # despues de un git fetch: si otra sesion publico en main, y que toco
  k=$(git rev-list --count "$(cat "${T}origin_main.txt")..origin/main")
  permitidas todas > "${T}alc.txt"
  echo "origin/main avanzo $k | rutas del alcance $(git diff --name-only "$(cat "${T}origin_main.txt")" origin/main | grep -cxF -f "${T}alc.txt")"
  ;;
plantados) # control positivo de los detectores de 'invariantes' y de 'alcance'
  g=-; a=@
  echo "rut $(printf '+x %s.%s.%s%s%s\n+y 18232-25\n' 12 345 678 "$g" 5 | grep -cE '[0-9]{1,2}\.?[0-9]{3}\.?[0-9]{3}-[0-9kK]([^0-9]|$)')"
  echo "correo $(printf '+ana%sejemplo.cl\n+sin correo\n' "$a" | grep -cE '[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[A-Za-z]{2,}')"
  echo "rutas $(printf '%s\n' '+x <- "/U''sers/a"' '+set''wd("a")' '+y <- here::here("a")' | grep -cE "[\"'](/[U]sers/|/[h]ome/|~/|[A-Za-z]:[\\\\/])|(^|[^A-Za-z0-9_.])setwd[[:space:]]*\(")"
  echo "atribucion $(printf '%s: Claude <x>\nfeat: algo\n' 'Co-Authored-By' | awk -v p='^[[:space:]]*(co-authored-by:.*(claude|anthropic)|claude-session:)' 'tolower($0) ~ p' | n)"
  echo "raya $(printf 'a \342\200\224 b\nc\n' | grep -c "$(printf '\342\200\224')")"
  permitidas todas > "${T}alc.txt"; echo "alcance $(printf '%s\n' 10_utils/10_utils.R CLAUDE.md | grep -vxF -f "${T}alc.txt" | n)"
  e() { [ "$(md5 -q "$1")" = "$(cat "${T}encargo_md5.txt")" ] && echo igual || echo distinto; }
  { cat "$X/50_encargo.md"; echo x; } > "${T}enc.txt"; echo "encargo $(e "$X/50_encargo.md") $(e "${T}enc.txt")"
  ;;
panel) # <ronda> [rol]: arma una carpeta por rol; con <rol>, una carpeta nueva para relanzar solo ese
  [ -e 10_utils/10_barrido_contenido.R ] || { echo "sin modulo: el panel no corre"; exit 1; }
  hechas=0; repos=0
  for rol in ${3:-1 2 3}; do
    P="${T}panel_$2_$rol"; [ -n "${3:-}" ] && P="${P}_bis"
    [ -e "$P" ] && { echo "ya existe la carpeta del rol $rol"; exit 1; }
    mkdir -p "$P"
    if [ "$rol" = 2 ]; then nuevo=b; control=a; else nuevo=a; control=b; fi
    cp 10_utils/10_barrido_contenido.R "$P/modulo_$nuevo.R"; cp "$A/50_modulo_control_p105.R" "$P/modulo_$control.R"
    cp 10_utils/10_utils.R "$P/utils.R"; cp "$A/50_especificacion_p105.md" "$P/especificacion.md"
    echo "ronda $2 rol $rol: el control es modulo_$control.R" >> "${T}panel_clave.txt"
    hechas=$((hechas + 1))
    [ "$rol" = 3 ] || continue
    for k in 1 2 3 4; do
      R="$P/repo_$k"; mkdir -p "$R"
      git archive --format=tar HEAD .gitignore 10_utils/10_utils.R 10_utils/10_configuracion.R 10_utils/10_locale.R 20_insumos/territorio 20_insumos/camara/.gitkeep \
        20_insumos/camara/20260706_diputados.rds 20_insumos/senado/.gitkeep 20_insumos/senado/20260812_tramitacion_pedidos.txt \
        40_salidas/json/indice_diputados.json 40_salidas/json/perfiles/1009.json docs/data/indice_diputados.json docs/data/perfiles/1009.json | tar -xf - -C "$R"
      git -C "$R" init -q -b main && git -C "$R" config user.name prueba && git -C "$R" config user.email prueba && git -C "$R" config core.hooksPath .git/sin_ganchos \
        && git -C "$R" add -A && git -C "$R" commit -q -m base && repos=$((repos + 1))
    done
  done
  echo "carpetas $hechas | repos $repos"
  ;;
ci) # <hash> [segundos] [otra]: espera la corrida de verificacion.yml de ese commit y resume.
  # Con `otra` pasa por alto la ultima que resumio: es para un relanzamiento sobre el mismo commit.
  no=0; [ "${4:-}" = otra ] && no=$(cat "${T}ci_id.txt")
  h=$(git rev-parse "$2"); lim="${3:-540}"; t0=$(date +%s); id=; s=
  while [ $(($(date +%s) - t0)) -lt "$lim" ]; do
    id=$(gh run list -R "$REPO" -w verificacion.yml -b "$RAMA" -L 10 --json databaseId,headSha --jq ".[] | select(.headSha == \"$h\" and .databaseId != $no) | .databaseId" | head -n 1)
    if [ -n "$id" ]; then s=$(gh run view "$id" -R "$REPO" --json status,conclusion --jq '.status + " " + (.conclusion // "")'); case "$s" in completed*) break ;; esac; fi
    sleep 15
  done
  [ -n "$id" ] || { echo "sin corrida"; exit 1; }
  echo "$id" > "${T}ci_id.txt"
  case "$s" in completed*) ;; *) echo "corrida en curso"; exit 1 ;; esac
  gh run view "$id" -R "$REPO" --log > "${T}ci.txt" 2> /dev/null
  [ -s "${T}ci.txt" ] || { echo "corrida $s, registro todavia vacio"; exit 1; }
  u() { sort -u | tr '\n' ' ' | sed 's/ $//'; }
  echo "corrida $s"
  echo "compuerta $(grep -oE 'COMPUERTA DE CONTENIDO: (PASA|DETIENE)' "${T}ci.txt" | u)"
  l=$(grep 'bytes barridos' "${T}ci.txt" | tail -n 1)
  echo "archivos $(echo "$l" | grep -oE '[0-9]+ archivo' | grep -oE '[0-9]+') | bytes $(echo "$l" | grep -oE '[0-9]+ bytes barridos' | grep -oE '[0-9]+')"
  echo "arnes $(grep -oE 'casos: [0-9]+ \| fallas: [0-9]+' "${T}ci.txt" | tail -n 1)"
  ;;
corpus) # <nombre>: archivos y bytes que barrio la compuerta en la corrida <nombre> de la prueba
  l=$(grep 'bytes barridos' "${T}ac_$2.txt" | tail -n 1)
  echo "archivos $(echo "$l" | grep -oE '[0-9]+ archivo' | grep -oE '[0-9]+') | bytes $(echo "$l" | grep -oE '[0-9]+ bytes barridos' | grep -oE '[0-9]+')"
  ;;
privacidad)
  set -- "$X/50_log.md"; for f in "$A"/50_0_*.txt "$A"/50_r_*.txt "$A"/50_t[0-9]_*.txt "$A"/50_medir_*.txt; do [ -e "$f" ] && set -- "$@" "$f"; done
  echo "archivos $#"
  grep -lE '[0-9]{1,2}\.?[0-9]{3}\.?[0-9]{3}-[0-9kK]([^0-9]|$)' "$@"; echo "rut rc $?"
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
