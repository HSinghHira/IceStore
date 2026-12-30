---
source: https://github.com/podly-pure-podcasts/podly_pure_podcasts
screenshots: [Podcast feeds]
keywords: [podcasts, ad blocker, ad removal, Whisper, AI, RSS, podcast feed]
variables:
  - name: PODLY_TRUSTED_PROXY
    group: Network
    default: ""
    description: >-
      Your https reverse proxy's IPv4 address, so feed links use
      https.
  - name: SERVER_THREADS
    group: Performance
    default: "1"
    description: >-
      Web server worker threads.
---

# Podly

Podly takes the podcasts you follow, transcribes each new episode with Whisper, asks an AI model to find the ad breaks and cuts them out. You get a new private feed for each show that works in any podcast app. It works with OpenAI, Groq and other services, or a local model.

## Features

- Finds and removes ads from podcast episodes
- Whisper transcription
- Works with OpenAI, Groq, local and other AI services
- A private ad-free feed for each show
- Web page to add shows and check episodes

## How to use

1. Open the app log and find the CREDENTIALS box with the admin password.
2. Open http://[ZIMAOS-IP-ADDRESS]:8726, sign in and put your AI and Whisper settings in the config page.
3. Add a podcast and subscribe to its new feed in your podcast app.

## Before you install

Before you install: Podly needs an AI service, like an OpenAI or Groq API key, to find the ads. The admin password is made on the first start. It is in the CREDENTIALS box in the app log. More settings are in the Variables tab; add them in the app settings.
