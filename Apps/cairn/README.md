---
site: https://github.com/MorganKryze/cairn
source: https://github.com/MorganKryze/cairn
screenshots: [Start page light, Start page dark, Service details]
keywords: [start page, dashboard, homepage, links, homer, Heimdall, bookmarks]
services:
  - { name: Web App, path: /, icon: globe }
---

# cairn

cairn is a start page for your home server. List your apps in a YAML file, and cairn shows them as tidy cards with status, in your language, and updates the page when you change the file.

## Features

- Cards for every app, in categories
- Status pills that show if an app is up
- Many languages and themes
- Reloads when you change the file
- Can export as plain static files

## How to use

1. Open cairn from the your dashboard. It shows a getting-started page.
2. Make services.yaml in the config folder with the Files app.
3. Reload the page to see your apps.

## Before you install

Nothing needs to be set. cairn reads `services.yaml` from its config folder; until it exists it shows a getting-started page with an example.
