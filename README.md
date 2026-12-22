# Chef Manu: audios en español para TikTok

Voces en off de la serie **Chef Manu** (ciencia en la cocina y recetas mexicanas), generadas con Gemini TTS (voz *Puck*).

## Carpetas

- `guiones/`: el texto de cada video, solo lo que se lee en voz alta.
- `audios/`: los MP3 terminados (`chef_manu_<tema>.mp3`).
- `estilo/`: las indicaciones de voz.
  - `estilo_v1.txt`: chef joven platicando con un amigo (usado hasta el caldo tlalpeño).
  - `estilo_v2.txt`: tono buena onda, sarcasmo ligero, gancho con intriga (desde el mole).
- `scripts/`: el proceso para generar y revisar los audios.

## Cómo se genera un audio

```bash
scripts/run_v2.sh guiones/12_comida_avion.txt comida_avion "Por qué la comida"
```

1. `tts.sh` manda el estilo y el guion a `gemini-3.8-flash-tts`. Después quita silencios largos y acelera a 1.1×.
2. La voz suele leer las indicaciones de estilo en voz alta. `cut.sh` busca las pausas, transcribe cada una y corta donde empiezan las primeras palabras del guion. Con el estilo v2, si no las encuentra, corta justo después de "sin exagerar".
3. `name.sh` revisa que se oiga "Manu" y no otra cosa (una vez salió "Fanu").

Hace falta `ffmpeg`, `python3`, `curl` y acceso a la API de Gemini.
