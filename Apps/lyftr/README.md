---
site: https://github.com/Cawlumm/lyftr
source: https://github.com/Cawlumm/lyftr
screenshots: [Home, Nutrition, Sign in]
keywords: [fitness, workout, gym, weightlifting, nutrition, macros, weight, Strong, Hevy, MyFitnessPal]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: REGISTRATION
    group: Accounts
    default: "first-user"
    description: >-
      first-user lets only the first person sign up; open lets anyone;
      closed lets no one.
  - name: INVITE_CODE
    group: Accounts
    default: ""
    description: >-
      A code of 16 or more characters that people must type to sign up. Blank means no code.
  - name: DEMO_MODE
    group: Accounts
    default: "false"
    description: >-
      true turns on demo mode.
  - name: TERMS_URL
    group: Legal
    default: ""
    description: >-
      A link to your terms of use. Set it together with PRIVACY_URL.
  - name: PRIVACY_URL
    group: Legal
    default: ""
    description: >-
      A link to your privacy policy. Set it together with TERMS_URL.
  - name: CORS_ORIGIN
    group: Web
    default: ""
    description: >-
      Other web addresses allowed to call the API.
---

# Lyftr

Lyftr is a self-hosted fitness tracker. Log your lifts with sets, reps and rest timers, follow programs, track food and macros, and watch your weight and strength trends, on your own server and from its Android app.

## Features

- Workout log with sets, reps and rest timer
- Hundreds of exercises with muscle groups
- Programs and routines
- Food log with calories and macros
- Weight tracking with trends
- Android app that syncs with your server

## How to use

1. Open Lyftr and create your account. The first account is the only one that can sign up.
2. Log your first workout or meal.
3. Point the Lyftr Android app at http://[ZIMAOS-IP-ADDRESS]:7425 to sync.

## Before you install

Create your account right after the install: the first account is the only one that can sign up. The web app and its API run in one container; the JWT secret is made for each install.
