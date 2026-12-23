---
site: https://github.com/RafayelGardishyan/Forked
source: https://github.com/RafayelGardishyan/Forked
screenshots: [Recipe, Recipe index, Editor]
keywords: [recipes, recipe book, cookbook, meal, cooking, kitchen, Paprika, Mealie]
services:
  - { name: Editor, path: /, icon: globe }
  - { name: Read-only book, path: /, icon: external-link, port: 7901 }
variables:
  - name: SITE_TITLE
    group: Site
    default: "Recipes"
    description: >-
      The title in the browser tab and on printouts.
  - name: SITE_FOOTER_TEXT
    group: Site
    default: ""
    description: >-
      Text at the bottom of every page, like your name.
  - name: SITE_FOOTER_URL
    group: Site
    default: ""
    description: >-
      A link for the footer text.
  - name: PUBLIC_BASE_URL
    group: Site
    default: ""
    description: >-
      An address printed in the corner of printed recipes, like
      http://[ZIMAOS-IP-ADDRESS]:7901.
---

# Forked

Forked is a personal recipe book that looks like a ring-binder notebook. Write your recipes once, scale them to any yield, switch between metric and imperial, and print them neatly. PostgreSQL is inside the one container.

## Features

- Recipes sorted A to Z like a notebook with tabs
- Scale ingredients to any number of servings
- Metric and imperial units
- Clean printouts of every recipe
- A read-only copy you can share with family and friends

## How to use

1. Open Forked on port 7900. This is the copy you can edit.
2. Click New Recipe and write your first recipe.
3. Share `http://[ZIMAOS-IP-ADDRESS]:7901` with others. They can read and print, but not change anything.

## Before you install

Forked runs in its two-port mode. Port 7900 is the editor and has no sign-in, so keep it on your home network (or behind a VPN). Port 7901 is the same book, read only, and is safe to share. Upstream's passkey sign-in needs HTTPS, so it is not used here. The first start makes the database and takes about a minute. More settings, like the site title and footer, are in the Variables tab and are added in the app settings.
