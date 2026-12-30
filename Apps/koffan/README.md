---
source: https://github.com/PanSalut/Koffan
screenshots: [Lists in light and dark]
keywords: [shopping list, groceries, household, family, lists, Bring, AnyList, offline]
variables:
  - name: APP_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The shared password. Made on first start when empty.
  - name: SESSION_DURATION
    group: Sign-in
    default: "168h"
    description: >-
      How long a sign-in lasts, like 12h or 7d.
  - name: MULTI_USER
    group: Accounts
    default: "false"
    description: >-
      Set to true for personal accounts and workspaces.
  - name: ADMIN_USER
    group: Accounts
    default: "admin"
    description: >-
      With MULTI_USER, the first admin's name. Its password is
      APP_PASSWORD.
  - name: API_TOKEN
    group: API
    default: ""
    description: >-
      A token that turns on the REST API.
  - name: WEBHOOK_URL
    group: API
    default: ""
    description: >-
      An address that gets item events.
  - name: WEBHOOK_SECRET
    group: API
    default: ""
    description: >-
      A secret that signs webhook payloads.
  - name: LOGIN_MAX_ATTEMPTS
    group: Security
    default: "5"
    description: >-
      Failed sign-ins before a lockout.
---

# Koffan

Koffan is a light shopping list app for families. Add items, sort them into sections, tick them off in the shop and see changes from others right away. It works offline on your phone as an app and syncs when you are back online. One shared password signs everyone in, or turn on accounts for several households.

## Features

- Shared lists that update live
- Sections, quantities and notes
- Works offline and syncs later
- Item history and suggestions
- Optional accounts and workspaces
- REST API and webhooks

## How to use

1. Open the app log and find the CREDENTIALS box with the password.
2. Open http://[ZIMAOS-IP-ADDRESS]:8712 and sign in with that password.
3. Add your first items and share the address with your family.

## Before you install

Koffan makes its password on the first start. It is in the CREDENTIALS box in the app log. Set APP_PASSWORD in the app settings to choose your own. More settings are in the Variables tab; add them in the app settings.
