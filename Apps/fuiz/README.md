---
site: https://fuiz.org/
source: https://github.com/fuiz/website
keywords: [quiz, live quiz, trivia, classroom, polls, word cloud, Kahoot, Mentimeter, Quizizz]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: PUBLIC_URL
    group: Addresses
    default: ""
    description: >-
      The address people use, like https://quiz.example.com. Leave it empty: Fuiz then uses whatever address the browser opened it at. Set it when the join link or QR code must show one fixed address.
  - name: FUIZ_ALLOWED_ORIGINS
    group: Addresses
    default: ""
    description: >-
      Web addresses allowed to talk to the game server, as a JSON list like ["https://quiz.example.com"]. Empty allows every address.
  - name: CORKBOARD_ALLOWED_ORIGINS
    group: Addresses
    default: ""
    description: >-
      The same for the image server.
  - name: OPENAI_BASE_URL
    group: AI tags for library quizzes
    default: ""
    description: >-
      An OpenAI-compatible API (OpenAI, Ollama, OpenRouter, LiteLLM) used to suggest tags for library quizzes, like http://[ZIMAOS-IP-ADDRESS]:11434/v1.
  - name: OPENAI_API_KEY
    group: AI tags for library quizzes
    default: ""
    description: >-
      The API key for that service, if it needs one.
  - name: AI_MODEL
    group: AI tags for library quizzes
    default: "gpt-4o-mini"
    description: >-
      The model name to use.
  - name: AUTH_GOOGLE_ID
    group: Google Drive backups
    default: ""
    description: >-
      Google OAuth client ID, so people can back up their quizzes and reports to their Google Drive.
  - name: AUTH_GOOGLE_SECRET
    group: Google Drive backups
    default: ""
    description: >-
      Google OAuth client secret.
  - name: AUTH_GOOGLE_REDIRECT_URI
    group: Google Drive backups
    default: ""
    description: >-
      The redirect address registered with Google, like https://quiz.example.com/api/gdrive/callback.
  - name: GIT_PROVIDER
    group: Library publishing
    default: ""
    description: >-
      Where published library quizzes are kept (gitlab). See upstream's self-hosted guide for the GIT_* and GITLAB_* settings.
---

# Fuiz

Fuiz is a free and open source live quiz platform, like Kahoot. Make a fuiz in the browser, press Start, and players join on their phones with a game code or a QR code. Nobody needs an account. Its website, game server and image server run together in this one app.

## Features

- Live games with a game code, a QR code and a lobby
- Many slide types: multiple choice, true or false, short answer, slider, ranking, polls, word clouds and more
- Images in questions, stored on your server
- Teams, auto-advance and a leaderboard
- Quizzes kept in your browser, with import and export
- No accounts and no tracking, in many languages

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:7598` and go to Create.
2. Make a fuiz, then press Start.
3. Players open the join address shown on the screen and type the game code, or scan the QR code.

## Before you install

There is nothing to set. Upstream's setup needs a domain and gives Fuiz one fixed address; here Fuiz uses the address your browser opened it at, so it works at your ZimaOS IP and behind your own reverse proxy alike. Set `PUBLIC_URL` only if the join link must always show one address.

Quizzes you make are kept in your browser. Export the ones you want to keep.
