---
site: https://barassistant.app/
source: https://github.com/karlomikus/bar-assistant
screenshots: [Cocktails]
keywords: [cocktails, recipes, bar, drinks, mixology, home bar, shopping list]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ALLOW_REGISTRATION
    group: Accounts
    default: "true"
    description: >-
      Set to false to hide sign-up once your accounts are made.
  - name: ENABLE_PASSWORD_LOGIN
    group: Accounts
    default: "true"
    description: >-
      Set to false to allow only sign-in providers.
  - name: AUTH_TOKEN_EXPIRATION_DAYS
    group: Accounts
    default: "14"
    description: >-
      How long you stay signed in, in days.
  - name: MAIL_REQUIRE_CONFIRMATION
    group: Email
    default: "false"
    description: >-
      Set to true to make new accounts confirm their email first.
  - name: MAIL_MAILER
    group: Email
    default: "smtp"
    description: >-
      How to send email.
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      SMTP server.
  - name: MAIL_PORT
    group: Email
    default: "587"
    description: >-
      SMTP port.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: MAIL_ENCRYPTION
    group: Email
    default: "tls"
    description: >-
      tls, ssl or leave it out.
  - name: MAIL_FROM_ADDRESS
    group: Email
    default: "no-reply@barassistant.app"
    description: >-
      The sender of emails.
  - name: MAIL_FROM_NAME
    group: Email
    default: "Bar Assistant"
    description: >-
      The sender's name.
  - name: GEN_AI_PROVIDER
    group: AI
    default: ""
    description: >-
      AI provider for recipe help, like openai or ollama. Leave it out to turn AI off.
  - name: GEN_AI_MODEL
    group: AI
    default: ""
    description: >-
      The AI model to use.
  - name: GEN_AI_IMAGE_PROVIDER
    group: AI
    default: ""
    description: >-
      AI provider for pictures.
  - name: GEN_AI_IMAGE_MODEL
    group: AI
    default: ""
    description: >-
      The AI model for pictures.
  - name: DEFAULT_LOCALE
    group: Web app
    default: ""
    description: >-
      Default language of the web app, like en-US.
  - name: SCRAPING_HTTP_PROXY
    group: Server
    default: ""
    description: >-
      Proxy used when importing recipes from websites.
---

# Bar Assistant

Bar Assistant keeps your home bar in order. Add the bottles on your shelf and it shows which cocktails you can make right now, with a starter set of about 700 recipes and pictures. Write your own recipes, rate and collect them, build a shopping list and a printable menu, and share a bar with friends. Salt Rim, the web app, and Meilisearch search are inside the app.

## Features

- Starter set of about 700 cocktails with pictures
- Your shelf and the cocktails you can make with it
- Fast search and filters by ingredient, method, strength and tags
- Your own recipes, ratings, notes and collections
- Shopping list, menus and calculators
- Several bars and users, with invites

## How to use

1. Open Bar Assistant from your dashboard.
2. Choose Register to make your account, then sign in.
3. Create a bar with the starter cocktails, then add the bottles you have to your shelf.

## Before you install

Bar Assistant needs no settings before installing. Anyone who can open it can register, so make your account first and then set `ALLOW_REGISTRATION` to `false` if you want. It works on any address; `PUBLIC_URL` is only for links in emails. The web app, the API and Meilisearch run inside the app, and your recipes and pictures stay in its two folders.
