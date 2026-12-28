---
site: https://github.com/rhasspy/wyoming-piper
source: https://github.com/linuxserver/docker-piper
keywords: [piper, text to speech, tts, home assistant, wyoming, voice assistant, ai]
variables:
  - name: PIPER_LENGTH
    group: Voice
    default: "1.0"
    description: >-
      Speaking speed. Below 1.0 is faster, above is slower.
  - name: PIPER_NOISE
    group: Voice
    default: "0.667"
    description: >-
      How much the voice varies.
  - name: PIPER_NOISEW
    group: Voice
    default: "0.333"
    description: >-
      How much the rhythm varies.
  - name: PIPER_SPEAKER
    group: Voice
    default: "0"
    description: >-
      The speaker number, for voices with several speakers.
  - name: NO_STREAMING
    group: Voice
    default: ""
    description: >-
      Set to true to turn off streaming sentence by sentence.
  - name: LOCAL_ONLY
    group: Voice
    default: ""
    description: >-
      Set to true to use only voices already downloaded.
---

# Piper

Piper is a fast neural text-to-speech system with natural voices in many languages. This app serves it over the Wyoming protocol, so Home Assistant's voice assistant and announcements can speak from your own server, with nothing sent to the cloud.

## Features

- Text-to-speech on your own server
- Wyoming protocol for Home Assistant
- Dozens of voices in many languages
- Fast enough for a Raspberry Pi

## How to use

1. Install the app and wait for it to download the voice.
2. In Home Assistant, add the Wyoming Protocol integration with host [ZIMAOS-IP-ADDRESS] and port 8524.
3. Pick it as text-to-speech in your voice assistant.

## Before you install

There is no web page. Home Assistant connects to it on port 8524. Change PIPER_VOICE to use another voice or language.
