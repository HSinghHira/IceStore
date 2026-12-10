---
source: https://github.com/reaper47/recipya
screenshots: [Recipes]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: RECIPYA_SERVER_NO_SIGNUPS
    group: Sign-in
    default: "false"
    description: >-
      true turns off new sign-ups.
  - name: RECIPYA_SERVER_AUTOLOGIN
    group: Sign-in
    default: "false"
    description: >-
      true signs everyone in as the first user, with no
      password. Only for a single person on a trusted network.
  - name: RECIPYA_SERVER_URL
    group: Web
    default: "http://0.0.0.0"
    description: >-
      Address used in emails and shared links, like
      http://[ZIMAOS-IP-ADDRESS].
  - name: RECIPYA_EMAIL
    group: Email
    default: ""
    description: >-
      From address, for password resets and invites.
  - name: RECIPYA_EMAIL_SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server.
  - name: RECIPYA_EMAIL_SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: RECIPYA_EMAIL_SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: RECIPYA_DI_ENDPOINT
    group: Scanning
    default: ""
    description: >-
      Azure AI Document Intelligence address, for scanning
      recipes from photos.
  - name: RECIPYA_DI_KEY
    group: Scanning
    default: ""
    description: >-
      Azure AI Document Intelligence key.
---

# Recipya

Recipya is a clean, simple recipe manager for your family. Import recipes from thousands of websites, type them in, or scan them from a photo. Organize them into cookbooks, scale servings, convert between metric and imperial, see nutrition facts and share recipes with a link. It imports from Mealie, Tandoor, Nextcloud Cookbook and Paprika.

## Features

- Import from thousands of recipe websites
- Cookbooks to organize recipes
- Scale servings and convert units
- Nutrition facts
- Share recipes and cookbooks
- Import from Mealie, Tandoor, Nextcloud and Paprika

## How to use

1. Open the app and sign up with your email and a password.
2. Add a recipe from a link or by hand.
3. Group recipes into cookbooks.

## Before you install

Anyone who can reach the app can sign up until you set RECIPYA_SERVER_NO_SIGNUPS to true.
