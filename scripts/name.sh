#!/bin/bash
ffmpeg -y -loglevel error -i $1 -t 3.5 c.mp3
python3 -c "
import json,base64
b=base64.b64encode(open('c.mp3','rb').read()).decode()
json.dump({'contents':[{'parts':[{'inlineData':{'mimeType':'audio/mpeg','data':b}},{'text':'Escucha con atención el nombre después de \"Chef\". ¿Se oye claramente \"Manu\" o suena a otra cosa? Responde solo con lo que se oye y qué tan claro es.'}]}]},open('q.json','w'))"
for m in gemini-3.5-flash gemini-3.1-flash-lite; do curl -s --max-time 90 "https://generativelanguage.googleapis.com/v1beta/models/$m:generateContent" -H 'Content-Type: application/json' -d @q.json > o.json; python3 -c "import json;print('  $m:',json.load(open('o.json'))['candidates'][0]['content']['parts'][0]['text'].strip())" 2>/dev/null || echo "  $m $(grep -o '"code": [0-9]*' o.json)"; done
