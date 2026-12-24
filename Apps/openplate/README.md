---
site: https://openplate.de
source: https://github.com/LowCarbCheck/openplate
screenshots: [Diary, Add food, Goals]
keywords: [food diary, nutrition, macros, low carb, calories, AI, MyFitnessPal, Cronometer]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: FOOD_DB_API_URL
    group: Food database
    default: "https://lowcarbcheck.org"
    description: >-
      The public food database. Empty turns it off, so no food names
      leave your server.
  - name: FOOD_DB_API_KEY
    group: Food database
    default: ""
    description: >-
      Optional free key for the food database, for more lookups.
  - name: FOOD_DB_BACKFILL
    group: Food database
    default: ""
    description: >-
      true sends foods saved from an AI answer to LowCarbCheck as
      proposals (needs a key).
  - name: FOOD_DB_DAILY_CALL_LIMIT
    group: Food database
    default: "3200"
    description: >-
      Most food database calls a day.
  - name: DEFAULT_UI_LANGUAGE
    group: General
    default: "en"
    description: >-
      en, de, fr, it, es or tr.
  - name: UPDATE_CHECK
    group: General
    default: ""
    description: >-
      off stops the update check to openplate.de.
  - name: DEFAULT_INFERENCE_BASE_URL
    group: AI
    default: ""
    description: >-
      An OpenAI-compatible vision endpoint everyone here may use with
      one tap (its key is public to every browser).
  - name: DEFAULT_INFERENCE_API_KEY
    group: AI
    default: ""
    description: >-
      Key for that endpoint.
  - name: DEFAULT_INFERENCE_MODEL
    group: AI
    default: "openplate-plate-1"
    description: >-
      Model for that endpoint.
  - name: CSP_CONNECT_EXTRA
    group: AI
    default: ""
    description: >-
      Extra addresses the browser may call, such as your own AI
      endpoint, space separated.
  - name: CORE_URL
    group: Sync
    default: ""
    description: >-
      Address of an openplate-core server for accounts and sync.
  - name: INSTANCE_MODE
    group: Sync
    default: "open"
    description: >-
      open, or managed (needs CORE_URL).
  - name: NUTRIENT_REFERENCE_BASIS
    group: General
    default: "dge"
    description: >-
      Reference values: dge, efsa or us.
  - name: LOG_LEVEL
    group: General
    default: "info"
    description: >-
      debug, info, warn or error.
---

# openplate

openplate is a carb-first food diary. Photograph your plate and the AI provider you choose (OpenRouter, Mistral, Anthropic or any OpenAI-compatible endpoint, with your own key) estimates carbs, protein, fat and fiber, or search a food database. There are no accounts: the diary stays in your browser on each device, and the server keeps nothing. Back it up with the JSON export.

## Features

- Plate photo to macros with your own AI key
- Food search in the LowCarbCheck database
- Low-carb, calories or high-protein goals
- Pantry, fasting timer, nutrients and insights
- No accounts: the diary stays in your browser
- JSON export and import
- Six languages

## How to use

1. Open openplate and click Open the tracker.
2. Pick how you eat and set your goals.
3. Add your AI key in Settings to scan plate photos, or search for foods.

## Before you install

openplate keeps **no data on the server**: the diary lives in the browser of each device you use, so back it up with the JSON export in Settings. Plate photos are sent to the AI provider you add in Settings, with your own key. On `http://[ZIMAOS-IP-ADDRESS]:7960` the diary and plate photos work; installing it as an app, offline use and the one-click OpenRouter connect need HTTPS through a reverse proxy.
