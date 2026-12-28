#!/bin/bash
# 50_correccion_p94.sh - Aplica en dos pasos la correccion de la seccion de comisiones (P-94) y la comprueba.
# Se corre con bash desde la raiz del repositorio: bash <este archivo> <antes|codigo|datos|ci HASH>.
# `datos` corre el pipeline sin red en un clon del temporal, y copia y agrega solo los grupos.
X=50_documentacion/encargos/202612/20261224_p94_proyectos_por_comision
S="$X/anexos/50_sonda_p94.sh"; T="${TMPDIR:?}/p94_"
n() { wc -l | tr -d ' '; }
huella() { if command -v md5 > /dev/null; then md5 -q; else md5sum | cut -d' ' -f1; fi; }
case "$1" in
antes) # la rama del encargo, con la evaluacion y esta correccion ya versionadas y publicadas
  echo "rama $(git symbolic-ref --short HEAD)"
  echo "sin publicar $(git rev-list --count '@{u}..HEAD') sin bajar $(git rev-list --count 'HEAD..@{u}')"
  echo "arbol $(git --no-optional-locks status --porcelain --untracked-files=all | n)"
  git apply --check "$X/anexos/50_correccion_p94.txt" && echo "parche aplica"
  ;;
codigo) # con el parche aplicado y agregado con git add
  echo "cambia $(git diff --cached --name-only | n) archivos, $(git diff --cached --name-only | grep -cE '^(20_insumos|40_salidas|docs/data)/') de datos"
  bash "$S" arneses
  bash "$S" aceptacion corr
  ;;
datos) # con el codigo ya en un commit
  bash "$S" clon corr || exit 1
  for r in 40_salidas/json docs/data; do cp "${T}clon_corr/$r"/grupos/*.json "$r/grupos/" || exit 1; done
  bash "$S" datos corr
  # La compuerta mira lo que se va a commitear, asi que los grupos se agregan antes.
  git add -- 40_salidas/json/grupos docs/data/grupos
  git diff --cached --name-only > "${T}corr.txt"
  echo "cambia $(n < "${T}corr.txt") archivos, $(grep -cvE '^(40_salidas/json|docs/data)/grupos/[0-9][0-9]\.json$' "${T}corr.txt") que no son de grupos"
  echo "huella $(cat 40_salidas/json/grupos/*.json docs/data/grupos/*.json | huella)"
  bash "$S" compuerta
  ;;
ci) bash "$S" ci "$2" ;;
*) echo "subcomando desconocido: $1"; exit 2 ;;
esac
