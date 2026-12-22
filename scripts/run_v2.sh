#!/bin/bash
# Uso: scripts/run_v2.sh guiones/NN_tema.txt tema "primeras palabras del guion"
# Genera la voz con el estilo v2, recorta las instrucciones leídas en voz alta
# y revisa que se oiga "Manu". Resultado: audios/chef_manu_<tema>.mp3
# WORK = carpeta para archivos temporales (por defecto /tmp/chef_manu_work).
DIR=$(cd "$(dirname "$0")" && pwd); REPO=$(dirname "$DIR")
G=$(realpath "$1"); WORK=${WORK:-/tmp/chef_manu_work}; mkdir -p "$WORK"; cd "$WORK"
PREFIJO="$(cat "$REPO/estilo/estilo_v2.txt")
" "$DIR/tts.sh" "$G" "$2_orig.mp3" \
 && LO=14 HI=40 AFTER=exagerar "$DIR/cut.sh" "$2_orig.mp3" "$REPO/audios/chef_manu_$2.mp3" "$3" \
 && "$DIR/name.sh" "$REPO/audios/chef_manu_$2.mp3"
