---
source: https://github.com/hywax/mafl
keywords: [dashboard, start page, homepage, homelab]
screenshots: [Dark and light home page, Themes]
services:
  - { name: Web App, path: /, icon: globe }
---

# Mafl

Mafl is a small home page (start page) for your home server. List your apps and links in one YAML file, grouped the way you like, with icons, tags, status dots that show if each service is up, and live widgets such as weather and time for some services. It has light and dark themes and loads fast.

## Features

- All your services on one page, in groups
- Online status dot for each service
- Icons from many icon sets or your own
- Tags, themes and several layouts
- Widgets for weather and some services
- One config.yml file, no database

## How to use

1. Make /DATA/AppData/mafl/data/config.yml with the Files app.
2. List your services in it.
3. Reload the page.

## Before you install

Mafl shows an error until you make /DATA/AppData/mafl/data/config.yml. Write it with the Files app after installing.
