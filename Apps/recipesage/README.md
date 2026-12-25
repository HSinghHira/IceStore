---
site: https://recipesage.com/
source: https://github.com/julianpoy/RecipeSage
screenshots: [My recipes, New recipe, Recipes in one place]
keywords: [recipes, cooking, meal planning, shopping list, grocery, Paprika, Mealie, Tandoor]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: DISABLE_REGISTRATION
    group: Accounts
    default: "false"
    description: >-
      Set to true to stop new people from making accounts.
  - name: AI_PROVIDER
    group: AI
    default: "openrouter"
    description: >-
      The AI provider for clipping and assistant features (openrouter or openai).
  - name: AI_API_KEY
    group: AI
    default: ""
    description: >-
      Your AI provider API key. AI features stay off without it.
  - name: AI_API_BASE_URL
    group: AI
    default: ""
    description: >-
      The address of your own OpenAI-style AI server.
  - name: AI_MODEL_WEBPAGE
    group: AI
    default: "google/gemini-2.5-flash-lite"
    description: >-
      The model that reads recipe web pages.
  - name: AI_MODEL_TEXT
    group: AI
    default: "google/gemini-2.5-flash-lite"
    description: >-
      The model that reads pasted recipe text.
  - name: AI_MODEL_OCR
    group: AI
    default: "google/gemini-2.5-flash"
    description: >-
      The model that reads recipe photos.
  - name: AI_MODEL_DOCUMENT
    group: AI
    default: "google/gemini-2.5-flash"
    description: >-
      The model that reads recipe documents.
  - name: AI_MODEL_MODERATION
    group: AI
    default: "google/gemini-2.5-flash"
    description: >-
      The model that checks shared content.
  - name: AI_MODEL_VISION
    group: AI
    default: "anthropic/claude-sonnet-4.6"
    description: >-
      The model that looks at pictures.
  - name: AI_MODEL_NUTRITION
    group: AI
    default: "google/gemini-2.5-flash-lite"
    description: >-
      The model that works out nutrition.
  - name: AI_MODEL_ASSISTANT
    group: AI
    default: "anthropic/claude-sonnet-4.6"
    description: >-
      The model for the cooking assistant.
  - name: AI_MODEL_ASSISTANT_LOW
    group: AI
    default: "google/gemini-2.5-flash"
    description: >-
      The quick model for the cooking assistant.
  - name: SCRAPFLY_API_KEY
    group: Clipping
    default: ""
    description: >-
      A Scrapfly key for clipping sites that block bots.
  - name: GROCERY_CATEGORIZER_URL
    group: Shopping
    default: "https://grocery-categorizer.recipesage.com/"
    description: >-
      The service that sorts shopping list items into aisles.
  - name: MAX_IMPORT_FILE_SIZE_MB
    group: Import
    default: ""
    description: >-
      The largest import file in MB.
---

# RecipeSage

RecipeSage is a personal recipe keeper, meal planner and shopping list. Save recipes by hand, clip them from websites or import them from Paprika, Pepperplate, Living Cookbook and other apps. Plan meals on a calendar, turn them into shopping lists, and share recipes, plans and lists with family and friends in real time. PostgreSQL, Valkey and the realtime server run inside this one app.

## Features

- Save recipes with pictures, ingredients, steps, notes and labels
- Clip recipes from websites, or import from Paprika, Pepperplate and more
- Meal plans on a calendar
- Shopping lists grouped by aisle that update live for everyone
- Share recipes and lists with friends and family
- Print or export your recipes

## How to use

1. Set PUBLIC_URL to the address you open RecipeSage on before you install.
2. Open the app and make an account with Register. The first account is yours.
3. Add recipes, then plan meals and make shopping lists.

## Before you install

RecipeSage links recipe pictures with PUBLIC_URL, so set it to http://[ZIMAOS-IP-ADDRESS]:7840 with your ZimaOS IP address before you install. There is no default account: open the app and register. Shopping list aisles use RecipeSage's public sorting service unless you change GROCERY_CATEGORIZER_URL.
