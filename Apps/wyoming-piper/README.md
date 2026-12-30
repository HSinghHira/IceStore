---
source: https://github.com/OHF-Voice/wyoming-piper
keywords: [text to speech, TTS, Piper, Home Assistant, Wyoming, voice assistant, Assist, local voice]
---

# Wyoming Piper

Wyoming Piper is a text to speech server that speaks the Wyoming protocol used by Home Assistant. It runs Piper, a fast neural voice that works fully on your own machine, even on a Raspberry Pi. Add it to Home Assistant as a Wyoming integration to give your voice assistant a voice, or try voices on its web page.

## Features

- Fast neural text to speech that runs locally
- Dozens of languages and voices, downloaded on first use
- Wyoming protocol for Home Assistant Assist
- Small web page to test voices
- Light enough for a Raspberry Pi

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8679 to test the voice.
2. In Home Assistant, add the Wyoming Protocol integration with host [ZIMAOS-IP-ADDRESS] and port 8680.
3. Pick Piper as the text to speech engine in your voice assistant.

## Before you install

The first start downloads the voice and can take a few minutes. To change the voice, edit the command in the app settings and replace en_US-lessac-medium with another Piper voice name.
