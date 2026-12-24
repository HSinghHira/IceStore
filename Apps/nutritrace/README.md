---
site: https://traceapps.github.io/docs/nutritrace/
source: https://github.com/TraceApps/nutritrace
screenshots: [Diary, Statistics]
keywords: [nutrition, calorie counter, food diary, diet, macros, fitness, MyFitnessPal, Cronometer, Lose It]
services:
  - { name: Web app, path: /, icon: globe }
variables:
  - name: PUBLIC_URL
    group: Server
    default: ""
    description: >-
      The address people open the app at, like http://192.168.1.20:7515.
      Links in emails use it.
  - name: JWT_SECRET
    group: Server
    default: ""
    description: >-
      Your own sign-in signing key. Leave it out: one is made on the first
      start and kept in the data folder. Changing it signs everyone out.
  - name: INSECURE_COOKIES
    group: Server
    default: "1"
    description: >-
      1 lets sign-in work on a plain http address. Set 0 when you only use
      it through HTTPS.
  - name: RECOVERY_TOKEN
    group: Sign-up and accounts
    default: ""
    description: >-
      A passphrase that can turn off user management from the login page
      if you are locked out.
  - name: MAX_SESSION_HOURS
    group: Sign-up and accounts
    default: "8760"
    description: >-
      How long a sign-in lasts, in hours.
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
      Set to true for TLS from the start (port 465).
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
      The sender address on emails.
  - name: OIDC_ISSUER
    group: Sign in with OIDC
    default: ""
    description: >-
      Your OIDC provider (Authentik, Keycloak, Pocket ID ...). Also set
      OIDC_CLIENT_ID and OIDC_CLIENT_SECRET.
  - name: OIDC_CLIENT_ID
    group: Sign in with OIDC
    default: ""
    description: >-
      The client id from your OIDC provider.
  - name: OIDC_CLIENT_SECRET
    group: Sign in with OIDC
    default: ""
    description: >-
      The client secret from your OIDC provider.
  - name: USDA_API_KEY
    group: Food data
    default: ""
    description: >-
      A free USDA FoodData Central key for USDA lookups for everyone.
  - name: MEALIE_URL
    group: Food data
    default: ""
    description: >-
      Address of your Mealie, for recipe import.
  - name: MEALIE_API_KEY
    group: Food data
    default: ""
    description: >-
      Mealie API key.
  - name: AI_PROVIDER
    group: AI
    default: ""
    description: >-
      Lock the Trace assistant to claude, openai, gemini or oai-compat.
      Keys are added in Settings.
  - name: MCP_ENABLED
    group: AI
    default: ""
    description: >-
      Set to 1 to let AI agents read your diary over MCP.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      error, warn, info, debug or trace.
---

# NutriTrace

NutriTrace is a nutrition tracker that runs on your own server. Log meals in the browser or the Android app, look foods up in Open Food Facts and USDA, follow calories and macros against your goals, and keep it all at home. It is a private alternative to MyFitnessPal, Lose It or Cronometer, and it can import from them.

## Features

- Food diary with barcode and Open Food Facts lookups
- Calorie and macro goals with an adaptive TDEE
- Meals, recipes and Mealie import
- Fasting timer, weight and wellness tracking
- Several users with sign-in, or single-user mode
- Works offline in the browser, plus an Android app

## How to use

1. Open NutriTrace from your dashboard.
2. Follow the first-run wizard: turn on user management and make your admin account, or skip it for single-user mode.
3. Search a food or scan a barcode to log your first meal.

## Before you install

Nothing has to be set first. The app is on `http://[ZIMAOS-IP-ADDRESS]:7515` and the first-run wizard makes the admin account. Its sign-in key (`JWT_SECRET`) is made on the first start and kept in `/DATA/AppData/nutritrace/data/db/.jwt_secret`. Sign-in cookies work on plain http (`INSECURE_COOKIES=1`). Upstream only publishes a `latest` image, so this app follows it. More settings, like email, OIDC, USDA, Mealie and AI, are in the Variables tab and are added in the app settings.
