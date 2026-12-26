---
site: https://macrotrackr.com/
source: https://github.com/arogan178/macrotrackr
screenshots: [Weight goal and progress, Adding a meal, Macro targets, Daily summary]
keywords: [nutrition, calories, macros, diet, meal tracker, fitness, weight, MyFitnessPal, Cronometer]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ENABLE_SIGNUPS
    group: Accounts
    default: "1"
    description: >-
      Set to 0 to stop new accounts. The first account can always register.
  - name: PUBLIC_URL
    group: Server
    default: ""
    description: >-
      Only behind a reverse proxy with your own domain: the https address people use, like https://food.example.com. It keeps the sign-in cookie secure and is the allowed origin.
  - name: SUPPORT_EMAIL
    group: Server
    default: "support@local.invalid"
    description: >-
      The contact address the app shows.
  - name: ENABLE_METRICS
    group: Server
    default: "false"
    description: >-
      Set to true to serve Prometheus metrics at /metrics.
  - name: METRICS_API_KEY
    group: Server
    default: ""
    description: >-
      Key for /metrics, sent as X-Metrics-Key. Set it whenever metrics are on.
  - name: TRUST_PROXY
    group: Server
    default: "true"
    description: >-
      Trusts the client address from the nginx inside the app. Leave it on.
---

# MacroTrackr

MacroTrackr tracks what you eat. Log meals with calories, protein, carbs and fat, search foods or scan a barcode, save meals you eat often, and set daily targets from a weight goal. Charts show your intake and your weight over time. Each person in your home gets their own account. The backend and the web app are inside this one app, with the data in one SQLite file.

## Features

- Meal and food logging with calories, protein, carbs and fat
- Food search and barcode scanning
- Saved meals and quick re-logging
- Weight goals with daily calorie and macro targets
- Progress charts and a weight log
- Accounts for everyone in your home, works on phones too

## How to use

1. Open MacroTrackr from your dashboard.
2. Click Sign up and make your account. The first account is yours.
3. Set your targets under Goals, then log your first meal from Home.

## Before you install

MacroTrackr opens on your network right away; there is nothing to set first. Click Sign up and make your account. Anyone who can open the page can sign up until you set `ENABLE_SIGNUPS` to `0`. Everything is kept in one SQLite file in the data folder.
