---
source: https://github.com/lingarr-translate/lingarr
keywords: [subtitles, translation, radarr, sonarr, arr]
screenshots: [TV shows with subtitle languages, Translation jobs]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: RADARR_URL
    group: Radarr and Sonarr
    default: ""
    description: >-
      Radarr's address, like http://[ZIMAOS-IP-ADDRESS]:7878. Also
      settable in the app's Settings.
  - name: RADARR_API_KEY
    group: Radarr and Sonarr
    default: ""
    description: >-
      Radarr's API key, from Radarr Settings, General.
  - name: SONARR_URL
    group: Radarr and Sonarr
    default: ""
    description: >-
      Sonarr's address, like http://[ZIMAOS-IP-ADDRESS]:8989.
  - name: SONARR_API_KEY
    group: Radarr and Sonarr
    default: ""
    description: >-
      Sonarr's API key, from Sonarr Settings, General.
  - name: SERVICE_TYPE
    group: Translation
    default: ""
    description: >-
      The translation service, like libretranslate, deepl, openai,
      anthropic, gemini, localai or google. A JSON list such as
      ["openai","deepl"] adds fallbacks in order. Rebuilds the service
      list on every start; leave it empty to choose in the app.
  - name: SOURCE_LANGUAGES
    group: Translation
    default: ""
    description: >-
      Languages to translate from, as JSON, like
      [{"name":"English","code":"en"}].
  - name: TARGET_LANGUAGES
    group: Translation
    default: ""
    description: >-
      Languages to translate into, as JSON, like
      [{"name":"Dutch","code":"nl"}].
  - name: USE_BATCH_TRANSLATION
    group: Translation
    default: "false"
    description: >-
      true sends AI services many subtitle lines at once, which is
      faster and cheaper.
  - name: AI_PROMPT
    group: Translation
    default: ""
    description: >-
      Your own instructions for AI translation. Empty keeps the
      built-in prompt.
  - name: LIBRE_TRANSLATE_URL
    group: Services
    default: ""
    description: >-
      Your LibreTranslate address, like http://[ZIMAOS-IP-ADDRESS]:5000.
  - name: LIBRE_TRANSLATE_API_KEY
    group: Services
    default: ""
    description: >-
      Only when your LibreTranslate needs a key.
  - name: DEEPL_API_KEY
    group: Services
    default: ""
    description: >-
      Your DeepL API key.
  - name: OPENAI_API_KEY
    group: Services
    default: ""
    description: >-
      Your OpenAI API key.
  - name: OPENAI_MODEL
    group: Services
    default: ""
    description: >-
      The OpenAI model to use.
  - name: ANTHROPIC_API_KEY
    group: Services
    default: ""
    description: >-
      Your Anthropic API key.
  - name: ANTHROPIC_MODEL
    group: Services
    default: ""
    description: >-
      The Anthropic (Claude) model to use.
  - name: GEMINI_API_KEY
    group: Services
    default: ""
    description: >-
      Your Google Gemini API key.
  - name: GEMINI_MODEL
    group: Services
    default: ""
    description: >-
      The Gemini model to use.
  - name: DEEPSEEK_API_KEY
    group: Services
    default: ""
    description: >-
      Your DeepSeek API key.
  - name: MISTRAL_API_KEY
    group: Services
    default: ""
    description: >-
      Your Mistral API key.
  - name: XAI_API_KEY
    group: Services
    default: ""
    description: >-
      Your xAI API key.
  - name: LOCAL_AI_ENDPOINT
    group: Services
    default: ""
    description: >-
      An OpenAI-style address for a local model, like Ollama at
      http://[ZIMAOS-IP-ADDRESS]:11434/v1/chat/completions.
  - name: LOCAL_AI_MODEL
    group: Services
    default: ""
    description: >-
      The local model's name, like llama3.1.
  - name: LOCAL_AI_API_KEY
    group: Services
    default: ""
    description: >-
      Only when your local endpoint needs a key.
  - name: MAX_CONCURRENT_JOBS
    group: Jobs
    default: "1"
    description: >-
      How many translations run at the same time.
  - name: JOB_TIMEOUT_MINUTES
    group: Jobs
    default: "30"
    description: >-
      Minutes without progress before a job is tried again.
  - name: AUTH_ENABLED
    group: Sign-in
    default: "true"
    description: >-
      false turns the login off. Only for use behind another login.
  - name: TELEMETRY_ENABLED
    group: Other
    default: "false"
    description: >-
      true sends anonymous totals (files and lines translated) to the
      Lingarr project once a week.
  - name: BASE_PATH
    group: Other
    default: ""
    description: >-
      Serve Lingarr under a sub-path behind a reverse proxy, like
      /lingarr.
---

# Lingarr

Lingarr translates subtitle files into the languages you want. It reads your movies and shows from Radarr and Sonarr and writes the translated subtitle next to the original, so your media player picks it up.

## Features

- Works with your Radarr and Sonarr library
- LibreTranslate, DeepL, Google, Bing, Yandex and Microsoft
- AI translation with OpenAI, Anthropic, Gemini, Mistral, DeepSeek, xAI, or a local model through Ollama
- Fallback services when the first one fails
- Automatic translation of new subtitles on a schedule
- Job list with progress, and statistics

## How to use

1. Open Lingarr from the ZimaOS dashboard and make your account.
2. In **Settings**, add Radarr and Sonarr with their addresses and API keys.
3. Pick a translation service and your languages, then translate a movie or episode from its subtitle badge.

## Before you install

- **Lingarr sees all of your ZimaOS storage at `/DATA`**, the same paths Radarr and Sonarr from IceStore use, so the subtitle paths they report just work. If your Radarr or Sonarr shows other paths (like `/movies`), they won't match.
- **You need a translation service.** LibreTranslate or a local Ollama model are free; DeepL and the AI services need an API key.
- The IceStore app uses SQLite in the `config` folder instead of the separate MySQL database in upstream's example.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default. Settings set this way are written into Lingarr on every start.

Lingarr is at http://[ZIMAOS-IP-ADDRESS]:7121.
