---
site: https://tamariapp.com/
source: https://github.com/alexbates/Tamari
screenshots: [My Recipes on desktop and phone]
keywords: [recipes, recipe manager, meal planner, shopping list, cooking, Mealie, Tandoor]
variables:
  - name: REG_DISABLED
    group: Accounts
    default: "False"
    description: >-
      Set to True to stop new people registering.
  - name: REGISTRATION_VERIFICATION_REQUIRED
    group: Accounts
    default: "False"
    description: >-
      Set to True to make new users confirm their email. Needs the mail
      settings.
  - name: PUBLIC_URL
    group: Server
    default: ""
    description: >-
      Tamari's address with http:// or https://, like
      http://192.168.1.10:7580. Needed for links in emails.
  - name: MAIL_SERVER
    group: Email
    default: ""
    description: >-
      Your mail server, like smtp.example.com. Turns on password reset
      emails.
  - name: MAIL_PORT
    group: Email
    default: "25"
    description: >-
      Your mail server's port, like 587.
  - name: MAIL_USE_TLS
    group: Email
    default: ""
    description: >-
      Set to 1 to use TLS. Leave it out (not empty) for no TLS.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      Your mail account, also the address emails come from.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      Your mail account's password.
  - name: USE_PROXY_FIX
    group: Server
    default: "False"
    description: >-
      Set to True only when every visit comes through your HTTPS reverse
      proxy.
  - name: SECURE_COOKIES
    group: Server
    default: "False"
    description: >-
      Set to True when you only use Tamari over HTTPS.
---

# Tamari

Tamari is a full recipe manager for your home. Save your own recipes with photos, browse and import from over 230,000 recipes, build shopping lists from ingredients in one click and plan the week's meals.

## Features

- Save recipes with photos, times, servings, nutrition, ingredients and steps
- Explore and import from over 230,000 recipes from 200 websites
- Shopping lists per store, filled from a recipe in one click, with barcode scanning
- Meal planner up to 30 days ahead
- Favourites, categories, search as you type and public share links
- Several user accounts, light and dark themes, and a REST API

## How to use

1. Open Tamari from the your dashboard and click Register to make your account.
2. Add a recipe with + or import one from Explore.
3. Add its ingredients to a shopping list, or plan it on a day in the Meal Planner.

## Before you install

Anyone who can reach Tamari can register an account, so make yours first and then set `REG_DISABLED` to `True` in the app settings if you want to stop sign-ups. Your recipes and photos are kept in `/DATA/AppData/tamari/appdata`. The app starts in under a minute.
