#!/bin/bash
G=$1; OUT=$2; B=$(basename $G .txt)
python3 - "$G" "$B" <<'PY'
import json,sys,os
t=open(sys.argv[1]).read().strip()
json.dump({"contents":[{"parts":[{"text":os.environ.get("PREFIJO","Di con acento mexicano, como chef joven y simpático platicando con un amigo, natural y con energía: ")+t}]}],
 "generationConfig":{"responseModalities":["AUDIO"],"speechConfig":{"voiceConfig":{"prebuiltVoiceConfig":{"voiceName":"Puck"}}}}},open(sys.argv[2]+'.req.json','w'))
PY
for i in 1 2 3; do
 curl -s --max-time 180 "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.8-flash-tts:generateContent" -H 'Content-Type: application/json' -d @$B.req.json > $B.resp.json
 python3 -c "
import json,base64
d=json.load(open('$B.resp.json'))['candidates'][0]['content']['parts'][0]['inlineData']
open('$B.wav','wb').write(base64.b64decode(d['data']))" 2>/dev/null && break
 head -c 150 $B.resp.json; echo; sleep 20
done
ffmpeg -y -loglevel error -i $B.wav -af "silenceremove=start_periods=1:start_threshold=-40dB:stop_periods=-1:stop_duration=0.35:stop_threshold=-40dB:stop_silence=0.25:detection=peak,atempo=1.1" -b:a 192k $OUT
echo "$OUT $(ffprobe -v error -show_entries format=duration -of csv=p=0 $OUT)s"
