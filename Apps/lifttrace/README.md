---
site: https://traceapps.github.io/docs/lifttrace/
source: https://github.com/TraceApps/lifttrace
screenshots: [Diary, Statistics, Exercises, Programs]
keywords: [workout tracker, weightlifting, gym, fitness, training log, exercise, Strong, Hevy, FitNotes]
services:
  - { name: Web app, path: /, icon: globe }
variables:
  - name: PUBLIC_URL
    group: Server
    default: ""
    description: >-
      The address people open LiftTrace at, like http://192.168.1.20:7458.
      Links in emails use it.
  - name: JWT_SECRET
    group: Server
    default: ""
    description: >-
      Signs sign-in sessions. It is made on the first start; changing it
      signs everyone out.
  - name: TOKEN_ENC_KEY
    group: Server
    default: ""
    description: >-
      Key that encrypts saved OIDC client secrets. Empty derives it from
      JWT_SECRET.
  - name: RECOVERY_TOKEN
    group: Server
    default: ""
    description: >-
      A token you pick, needed for the "Disable user management" recovery
      option on the sign-in page if you get locked out.
  - name: MAX_SESSION_HOURS
    group: Server
    default: "8760"
    description: >-
      Longest a sign-in lasts, in hours.
  - name: EXERCISE_SOURCES
    group: Exercises
    default: "wger,free-db"
    description: >-
      Exercise libraries loaded on the first start: wger, free-db,
      exercisedb, exercisedb-oss.
  - name: UPDATE_CHECK
    group: Server
    default: ""
    description: >-
      Set to off so LiftTrace never asks GitHub about new releases.
  - name: SMTP_HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server for password resets and invites.
  - name: SMTP_PORT
    group: Email (SMTP)
    default: "587"
    description: >-
      Mail server port.
  - name: SMTP_SECURE
    group: Email (SMTP)
    default: "false"
    description: >-
      true for TLS (port 465), false for STARTTLS.
  - name: SMTP_USER
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server user name.
  - name: SMTP_PASS
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server password.
  - name: SMTP_FROM
    group: Email (SMTP)
    default: ""
    description: >-
      Sender address, like "LiftTrace" <noreply@example.com>.
  - name: AI_PROVIDER
    group: AI coach
    default: ""
    description: >-
      claude, openai, gemini or oai-compat. Set it to use one shared AI
      key for everyone (locks the AI fields in Settings).
  - name: AI_API_KEY
    group: AI coach
    default: ""
    description: >-
      API key for the AI provider.
  - name: AI_MODEL
    group: AI coach
    default: ""
    description: >-
      Model name. Required for oai-compat.
  - name: AI_BASE_URL
    group: AI coach
    default: ""
    description: >-
      Address of an OpenAI-compatible server (Ollama, LM Studio), for
      oai-compat.
  - name: AI_ENABLED
    group: AI coach
    default: ""
    description: >-
      Set to true to turn the AI coach on for every user.
  - name: OIDC_ISSUER
    group: Sign in with OIDC
    default: ""
    description: >-
      Issuer address of your OIDC provider (Authentik, Pocket ID,
      Keycloak). Providers can also be added in Settings.
  - name: OIDC_CLIENT_ID
    group: Sign in with OIDC
    default: ""
    description: >-
      OIDC client id.
  - name: OIDC_CLIENT_SECRET
    group: Sign in with OIDC
    default: ""
    description: >-
      OIDC client secret.
  - name: OIDC_DISPLAY_NAME
    group: Sign in with OIDC
    default: ""
    description: >-
      Name on the sign-in button.
  - name: MCP_ENABLED
    group: Integrations
    default: "0"
    description: >-
      Set to 1 to offer the MCP endpoint at /api/mcp for AI assistants.
  - name: PUBLIC_API_ENABLED
    group: Integrations
    default: "0"
    description: >-
      Set to 1 to offer the REST API at /api/v1 for scripts.
  - name: WEBHOOKS_ENABLED
    group: Integrations
    default: "0"
    description: >-
      Set to 1 to allow outgoing webhooks set up in Settings.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      error, warn, info or debug.
---

# LiftTrace

LiftTrace is a workout tracker you host yourself. Log sets, run training programs, follow your progress on charts and browse a big exercise library, from the browser or the Android app. All data stays in one SQLite file on your server.

## Features

- Log workouts, sets, rest timers and personal records
- Training programs and trainer accounts
- Exercise library from wger and free-exercise-db
- Progress charts, body stats and progress photos
- Installable web app and Android app with offline sync
- Optional AI coach (Claude, OpenAI, Gemini or a local model)
- Several users, invites and OIDC sign-in

## How to use

1. Open LiftTrace and finish the setup screen.
2. Pick a program or start an empty workout.
3. Log your sets. Your history and charts fill in as you train.

## Before you install

Nothing needs to be set. The JWT secret is made on the first start and kept in the data folder. `INSECURE_COOKIES=1` lets you sign in over plain http at `http://[ZIMAOS-IP-ADDRESS]:7458`; set it to `0` behind an https reverse proxy. The Android app needs https (see upstream's DEPLOY.md). More settings are in the Variables tab and are added in the app settings.
