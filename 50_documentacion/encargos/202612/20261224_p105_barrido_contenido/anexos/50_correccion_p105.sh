#!/bin/bash
# 50_correccion_p105.sh - Comprueba la correccion del barrido (P-105) antes de publicarla.
# Se corre con bash desde la raiz del repositorio: bash <este archivo> <antes|rapido|completo|ci>.
# Solo escribe en "${TMPDIR:?}", con el prefijo p105c_.
X=50_documentacion/encargos/202612/20261224_p105_barrido_contenido
A="$X/anexos"
T="${TMPDIR:?}/p105c_"
MOD=10_utils/10_barrido_contenido.R; ARN=50_documentacion/andamios/50_verificar_barrido_contenido.R
RAMA=feat/p105-barrido-contenido; REPO=tomgc/transparencia_legislativa_chile
VIGENTE=1b2abd9; CICLO1=e9ea70d
n() { wc -l | tr -d ' '; }
casos() { grep -oE 'casos: [0-9]+ \| fallas: [0-9]+' "$1" | tail -n 1; }
case "$1" in
antes) # el repositorio como lo dejo el encargo, con el deposito sin versionar
  echo "rama $(git symbolic-ref --short HEAD)"
  echo "cabeza $(git rev-parse --short=7 HEAD)"
  echo "sin publicar $(git rev-list --count '@{u}..HEAD') sin bajar $(git rev-list --count 'HEAD..@{u}')"
  echo "arbol $(git --no-optional-locks status --porcelain --untracked-files=all | grep -vc "^?? $X/")"
  echo "deposito $(git --no-optional-locks status --porcelain --untracked-files=all | grep -c "^?? $X/")"
  git apply --check "$A/50_correccion_p105.txt" && echo "parche aplica"
  ;;
rapido) # despues de git apply: que cambio y que dicen los arneses
  echo "cambia $(git diff --name-only | tr '\n' ' ')"
  git show "$VIGENTE:$MOD" > "${T}vigente.R"; git show "$CICLO1:$MOD" > "${T}ciclo1.R"
  Rscript "$ARN" > "${T}arnes.txt" 2>&1; echo "arnes rc $? $(casos "${T}arnes.txt")"
  Rscript "$ARN" --modulo="${T}vigente.R" > "${T}arnes_v.txt" 2>&1; echo "arnes contra el modulo anterior rc $? $(casos "${T}arnes_v.txt")"
  Rscript --no-init-file "$A/50_diferencial_p105.R" "$MOD" "${T}vigente.R" "${T}ciclo1.R" > "${T}dif.txt" 2>&1; echo "diferencial rc $? $(tail -n 1 "${T}dif.txt")"
  echo "rut $(git diff -U0 | grep '^+' | grep -cE '(^|[^0-9])[0-9]{1,2}\.?[0-9]{3}\.?[0-9]{3}-[0-9kK]([^0-9]|$)') correo $(git diff -U0 | grep '^+' | grep -cE '[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[A-Za-z]{2,}')"
  ;;
completo) # la prueba de aceptacion del encargo, que barre todo lo versionado
  Rscript --no-init-file "$A/50_prueba_aceptacion_p105.R" > "${T}prueba.txt" 2>&1; echo "prueba rc $? $(casos "${T}prueba.txt")"
  echo "$(grep -oE 'COMPUERTA DE CONTENIDO: (PASA|DETIENE)' "${T}prueba.txt" | tail -n 1) | $(grep -oE '[0-9]+ archivos, [0-9]+ bytes barridos' "${T}prueba.txt" | tail -n 1)"
  ;;
ci) # <hash>: espera la corrida de verificacion.yml de ese commit y resume
  h=$(git rev-parse "$2"); t0=$(date +%s); id=; s=
  while [ $(($(date +%s) - t0)) -lt 540 ]; do
    id=$(gh run list -R "$REPO" -w verificacion.yml -b "$RAMA" -L 10 --json databaseId,headSha --jq ".[] | select(.headSha == \"$h\") | .databaseId" | head -n 1)
    if [ -n "$id" ]; then s=$(gh run view "$id" -R "$REPO" --json status,conclusion --jq '.status + " " + (.conclusion // "")'); case "$s" in completed*) break ;; esac; fi
    sleep 15
  done
  case "$s" in completed*) ;; *) echo "sin corrida terminada"; exit 1 ;; esac
  gh run view "$id" -R "$REPO" --log > "${T}ci.txt" 2> /dev/null
  echo "corrida $id $s"
  echo "arnes $(casos "${T}ci.txt") | $(grep -oE 'COMPUERTA DE CONTENIDO: (PASA|DETIENE)' "${T}ci.txt" | tail -n 1) | $(grep -oE '[0-9]+ archivos, [0-9]+ bytes barridos' "${T}ci.txt" | tail -n 1)"
  ;;
*) echo "subcomando desconocido: $1"; exit 2 ;;
esac
