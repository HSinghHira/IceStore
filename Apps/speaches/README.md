---
site: https://speaches.ai/
source: https://github.com/speaches-ai/speaches
keywords: [speaches, whisper, speech to text, text to speech, openai, tts, stt]
variables:
  - name: API_KEY
    group: API
    default: ""
    description: >-
      A key that callers must send. Leave it blank for no key.
  - name: WHISPER__INFERENCE_DEVICE
    group: Models
    default: "cpu"
    description: >-
      Where Whisper runs.
  - name: ENABLE_UI
    group: Web
    default: "True"
    description: >-
      Set to False to turn the web page off.
---

# Speaches

Speaches is a speech server with an OpenAI-compatible API. It turns speech into text with faster-whisper and text into speech with Piper and Kokoro, so apps that talk to OpenAI's audio API can use your own server instead. It has a small web page to try it.

## Features

- Speech to text with Whisper models
- Text to speech with Piper and Kokoro
- OpenAI-compatible API
- Downloads models when needed
- Runs on the processor, no GPU needed

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8275.
2. Pick a model and try it in the web page.
3. Point your app's OpenAI address at http://[ZIMAOS-IP-ADDRESS]:8275/v1.

## Before you install

Models are downloaded the first time you use them, so the first request is slow. Open http://[ZIMAOS-IP-ADDRESS]:8275 to try it.
