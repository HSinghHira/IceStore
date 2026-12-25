---
site: https://codewithcj.github.io/SparkyFitness/
source: https://github.com/CodeWithCJ/SparkyFitness
screenshots: [Diary, Food diary, Food database]
keywords: [fitness, calories, nutrition, food diary, exercise, weight, health, MyFitnessPal]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: SPARKY_FITNESS_DISABLE_SIGNUP
    group: Accounts
    default: "false"
    description: >-
      Set to true to stop new sign-ups.
  - name: SPARKY_FITNESS_EMAIL_HOST
    group: Email
    default: ""
    description: >-
      SMTP server for emails and magic links.
  - name: SPARKY_FITNESS_EMAIL_PORT
    group: Email
    default: ""
    description: >-
      SMTP port.
  - name: SPARKY_FITNESS_EMAIL_SECURE
    group: Email
    default: ""
    description: >-
      Set to true for SMTP over TLS.
  - name: SPARKY_FITNESS_EMAIL_USER
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: SPARKY_FITNESS_EMAIL_PASS
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: SPARKY_FITNESS_EMAIL_FROM
    group: Email
    default: ""
    description: >-
      Address emails come from.
  - name: SPARKY_FITNESS_OIDC_AUTH_ENABLED
    group: Sign-in
    default: ""
    description: >-
      Set to true to sign in with your OpenID Connect provider.
  - name: SPARKY_FITNESS_OIDC_ISSUER_URL
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect issuer address.
  - name: SPARKY_FITNESS_OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect client ID.
  - name: SPARKY_FITNESS_OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect client secret.
  - name: SPARKY_FITNESS_OIDC_PROVIDER_NAME
    group: Sign-in
    default: ""
    description: >-
      Name shown on the sign-in button.
  - name: SPARKY_FITNESS_LOG_LEVEL
    group: Server
    default: "ERROR"
    description: >-
      How much the server writes to the log.
---

# SparkyFitness

SparkyFitness is a family health tracker you host yourself, like MyFitnessPal. Log meals with food search and barcodes, track exercise, water, weight and body measurements, set goals and see charts. Each person in your home gets their own account, and you can share diaries. PostgreSQL runs inside the app.

## Features

- Food diary with food search, barcodes and custom foods
- Exercise, steps, water and sleep
- Weight and body measurement charts
- Goals and reports
- Family accounts and sharing
- AI helper with your own AI key, and phone app sync

## How to use

1. Set PUBLIC_URL to your ZimaOS address before you install.
2. Open SparkyFitness and sign up.
3. Set your goals, then start logging food and exercise.

## Before you install

**Set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7803`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP. Sign-in only accepts requests from that address.
