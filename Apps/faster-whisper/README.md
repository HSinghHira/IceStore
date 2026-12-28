---
site: https://github.com/SYSTRAN/faster-whisper
source: https://github.com/linuxserver/docker-faster-whisper
keywords: [whisper, speech to text, home assistant, wyoming, voice assistant, stt, ai]
variables:
  - name: LOCAL_ONLY
    group: Models
    default: ""
    description: >-
      Set to true to use only models already in the config folder, with no
      downloads.
  - name: DEBUG
    group: Logs
    default: ""
    description: >-
      Set to true for debug logs.
---

# Faster Whisper

Faster Whisper is a quicker version of OpenAI's Whisper speech recognition. This app serves it over the Wyoming protocol, so Home Assistant's voice assistant can turn what you say into text on your own server, with nothing sent to the cloud.

## Features

- Speech-to-text on your own server
- Wyoming protocol for Home Assistant Assist
- Many languages, or detect the language
- Choose a small fast model or a large accurate one

## How to use

1. Install the app and wait for it to download the model (see the logs).
2. In Home Assistant, add the Wyoming Protocol integration with host [ZIMAOS-IP-ADDRESS] and port 8523.
3. Pick it as speech-to-text in your voice assistant.

## Before you install

There is no web page. Home Assistant connects to it on port 8523. The first start downloads the model, which can take a while.
