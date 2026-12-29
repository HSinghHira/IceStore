---
site: https://docs.openreader.richardr.dev/
source: https://github.com/richardr1126/openreader
screenshots: [Reader, Library, Add documents]
keywords: [text to speech, TTS, audiobooks, PDF, EPUB, read aloud, Kokoro, Speechify, NaturalReader]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ADMIN_EMAILS
    group: Accounts
    default: ""
    description: >-
      Comma-separated emails that get admin rights.
  - name: API_BASE
    group: Voices
    default: ""
    description: >-
      Default address of an OpenAI-compatible voice server
  - name: API_KEY
    group: Voices
    default: ""
    description: >-
      Default key for that voice server.
---

# OpenReader

OpenReader reads your documents to you. Upload PDFs, EPUBs, Word files or plain text, pick a voice, and listen while the sentence being read is highlighted. Use OpenAI, ElevenLabs or Deepinfra voices, or a free local voice server like Kokoro. You can also export a whole book as an audiobook.

## Features

- Read PDF, EPUB, DOCX, TXT and Markdown aloud
- Highlights each sentence as it is read
- Many voices from OpenAI, ElevenLabs, Deepinfra or local Kokoro and KittenTTS
- Export audiobooks as M4B or MP3
- Accounts, a library and reading progress

## How to use

1. Set PUBLIC_URL to your ZimaOS address before you install.
2. Open OpenReader and make your account.
3. Add a voice provider in the settings, then upload a document and press play.

## Before you install

**Set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7813`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP. OpenReader needs a voice provider: an API key (OpenAI, ElevenLabs, Deepinfra) or a local voice server like Kokoro.
