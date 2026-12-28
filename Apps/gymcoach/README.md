---
site: https://github.com/gymcoach-app/gymcoach
source: https://github.com/gymcoach-app/gymcoach
screenshots: [Home, Progress charts, AI program]
keywords: [fitness, workout tracker, gym, strength training, running, AI coach, Strong, Hevy]
variables:
  - name: LLM_PROVIDER
    group: Coach
    default: "anthropic"
    description: >-
      anthropic, openrouter or openai-compatible.
  - name: ANTHROPIC_API_KEY
    group: Coach
    default: ""
    description: >-
      Anthropic API key.
  - name: ANTHROPIC_MODEL
    group: Coach
    default: ""
    description: >-
      Anthropic model.
  - name: OPENROUTER_API_KEY
    group: Coach
    default: ""
    description: >-
      OpenRouter API key.
  - name: OPENROUTER_MODEL
    group: Coach
    default: ""
    description: >-
      OpenRouter model.
  - name: OPENAI_COMPATIBLE_BASE_URL
    group: Coach
    default: ""
    description: >-
      Base URL of a local model server, e.g. Ollama.
  - name: OPENAI_COMPATIBLE_MODEL
    group: Coach
    default: ""
    description: >-
      Model name on that server.
  - name: OPENAI_COMPATIBLE_API_KEY
    group: Coach
    default: ""
    description: >-
      API key for that server.
  - name: SESSION_COOKIE_SECURE
    group: Security
    default: "false"
    description: >-
      true when you open the app over https.
  - name: JWT_SECRET
    group: Security
    default: ""
    description: >-
      Your own session secret. Blank uses the one made on the first start.
  - name: TRUSTED_PROXY_HOPS
    group: Security
    default: ""
    description: >-
      Number of reverse proxies in front of the app.
---

# GymCoach

GymCoach is a workout tracker for lifters and runners that keeps your training in your own database. Log sets, reps and weights, follow programs, see progress charts and personal records, import runs and rides from watch files, Strong, Apple Health or Strava, and, if you add an AI key, get a coach that reviews your training and suggests the next session.

## Features

- Fast set and rep logging with rest timers
- Programs, templates and personal records
- Progress charts and a home dashboard
- Imports from Strong, Apple Health, Strava and watch files
- Optional AI coach (Anthropic, OpenRouter or a local model)
- Multi-user, many languages, full export

## How to use

1. Open the app and create your account.
2. Start a workout and log your sets.
3. To turn on the coach, add ANTHROPIC_API_KEY (or another provider) in the app settings and restart the app.

## Before you install

Open the app and create your account. Every person signs up with their own account. The AI coach is optional and needs an API key from Anthropic, OpenRouter or a local model server, added in the app settings.
