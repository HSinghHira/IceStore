---
site: https://ahmetoner.github.io/whisper-asr-webservice/
source: https://github.com/ahmetoner/whisper-asr-webservice
screenshots: [API page]
keywords: [whisper, speech to text, transcription, subtitles, asr, openai whisper, bazarr]
variables:
  - name: ASR_DEVICE
    group: Model
    default: "cpu"
    description: >-
      cpu or cuda.
  - name: ASR_QUANTIZATION
    group: Model
    default: ""
    description: >-
      float32, float16 or int8 (faster_whisper).
  - name: MODEL_IDLE_TIMEOUT
    group: Model
    default: "0"
    description: >-
      Seconds before an unused model is unloaded. 0 keeps it loaded.
---

# Whisper ASR Webservice

Whisper ASR Webservice turns speech into text with OpenAI's Whisper models, on your own server. Send audio or video files to its API, or try it in the built-in API page, and get text, subtitles (SRT, VTT) or JSON back. It also detects the language.

## Features

- Speech to text with Whisper
- faster-whisper, openai-whisper and WhisperX engines
- Text, SRT, VTT, TSV and JSON output
- Language detection
- Works with Bazarr and other apps

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8194/docs.
2. Try the /asr call with an audio file.
3. Or point Bazarr's Whisper provider at http://[ZIMAOS-IP-ADDRESS]:8194.

## Before you install

Start the installation. The first start downloads the model, which can take a few minutes. The base model is small and runs on the CPU. Set ASR_MODEL to small or medium for better text, which needs more memory.
