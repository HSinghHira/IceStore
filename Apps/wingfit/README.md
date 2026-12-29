---
site: https://wingfit.fr
source: https://github.com/itskovacs/wingfit
screenshots: [Planning, Statistics, Program]
keywords: [fitness, workout planner, gym, training log, personal records, strength training, Strong, Hevy]
variables:
  - name: REGISTER_ENABLE
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false so no new accounts can be made.
  - name: SECRET_KEY
    group: Sign-up and accounts
    default: ""
    description: >-
      The key that signs sign-in tokens. Left empty it is made new
      on each start
  - name: ACCESS_TOKEN_EXPIRE_MINUTES
    group: Sign-up and accounts
    default: "30"
    description: >-
      Minutes a sign-in token lasts before it is renewed.
  - name: REFRESH_TOKEN_EXPIRE_MINUTES
    group: Sign-up and accounts
    default: "1440"
    description: >-
      Minutes before you must sign in again.
  - name: OIDC_DISCOVERY_URL
    group: Sign in with OIDC
    default: ""
    description: >-
      The discovery address of your OIDC provider
  - name: OIDC_CLIENT_ID
    group: Sign in with OIDC
    default: ""
    description: >-
      The client ID from your OIDC provider.
  - name: OIDC_CLIENT_SECRET
    group: Sign in with OIDC
    default: ""
    description: >-
      The client secret from your OIDC provider.
  - name: OIDC_REDIRECT_URI
    group: Sign in with OIDC
    default: ""
    description: >-
      The address your provider sends people back to after
      sign-in.
---

# Wingfit

Wingfit is a simple fitness planner. Plan your training week in blocks like weightlifting, running or mobility, save programs you can reuse, track your personal records and see charts of how you are doing.

## Features

- Weekly planner with workout blocks
- Reusable training programs
- Personal records with history
- Statistics and charts, with optional Whoop data
- Accounts for several people, with optional OIDC sign-in

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8560 in your browser.
2. Click Register and make your account.
3. Add workout blocks to the days in your week.
4. Log your personal records on the PR page.

## Before you install

The first account you make is yours. Anyone on your network can also register, until you set REGISTER_ENABLE to false. Wingfit makes a new sign-in key each time it starts, so after a restart you sign in again. More settings are in the Variables tab; add them in the app settings.
