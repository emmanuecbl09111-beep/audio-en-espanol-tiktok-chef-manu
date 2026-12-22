#!/bin/bash
IN=$1; OUT=$2; EXP=$3
tr1(){ ffmpeg -y -loglevel error -ss $1 -i $IN -t 2.5 c.mp3
python3 -c "
import json,base64
b=base64.b64encode(open('c.mp3','rb').read()).decode()
json.dump({'contents':[{'parts':[{'inlineData':{'mimeType':'audio/mpeg','data':b}},{'text':'Transcribe palabra por palabra exactamente lo que se oye, aunque esté incompleto o cortado.'}]}]},open('c.json','w'))"
for i in 1 2; do for m in gemini-3.5-transcribe gemini-3.1-flash-lite gemini-3.5-flash; do curl -s --max-time 90 "https://generativelanguage.googleapis.com/v1beta/models/$m:generateContent" -H 'Content-Type: application/json' -d @c.json > co.json; python3 -c "import json;print(json.load(open('co.json'))['candidates'][0]['content']['parts'][0]['text'].strip())" 2>/dev/null && return; done; sleep 10; done; echo "ERR"; }
echo "inicio: $(tr1 0)"
CANDS=$(ffmpeg -i $IN -t ${HI:-7.5} -af silencedetect=noise=-40dB:d=0.15 -f null - 2>&1 | grep -o 'silence_[se][a-z]*: [0-9.]*' | awk '{print $2}' | paste - - | awk '$1>'${LO:-3.5}' && $1<'${HI:-7}' {printf "%.2f\n", ($1+$2)/2}')
NEXT=0
for c in $CANDS; do t=$(tr1 $c); echo "corte $c: $t"
 if [ "$NEXT" = 1 ] && [ -n "$AFTER" ]; then ffmpeg -y -loglevel error -ss $c -i $IN -b:a 192k $OUT; echo "OK (tras '$AFTER') -> $OUT $(ffprobe -v error -show_entries format=duration -of csv=p=0 $OUT)s"; exit 0; fi
 [ -n "$AFTER" ] && echo "$t" | grep -qi "$AFTER" && ! echo "$t" | python3 -c "import sys,unicodedata as u;n=lambda s:''.join(ch for ch in u.normalize('NFD',s.lower()) if ch.isalpha());sys.exit(0 if n(sys.argv[1])[:6] in n(sys.stdin.read()) else 1)" "$EXP" && NEXT=1
 if python3 -c "import sys,unicodedata as u;n=lambda s:''.join(ch for ch in u.normalize('NFD',s.lower()) if ch.isalpha());sys.exit(0 if n(sys.argv[1]).startswith(n(sys.argv[2])) else 1)" "$t" "$EXP"; then
  ffmpeg -y -loglevel error -ss $c -i $IN -b:a 192k $OUT; echo "OK -> $OUT $(ffprobe -v error -show_entries format=duration -of csv=p=0 $OUT)s"; exit 0; fi
done
echo "NO CUT FOUND"; exit 1
