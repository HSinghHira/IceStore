---
site: https://github.com/b310-digital/mindwendel
source: https://github.com/b310-digital/mindwendel
screenshots: [Start page, Brainstorming board with ideas]
keywords: [brainstorming, ideas, whiteboard, collaboration, workshop, retrospective]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: MW_FEATURE_BRAINSTORMING_REMOVAL_AFTER_DAYS
    group: General
    default: ""
    description: >-
      Days after which a brainstorming is removed. Default 30.
  - name: MW_DEFAULT_LOCALE
    group: General
    default: ""
    description: >-
      Language of the app, en or de.
---

# mindwendel

mindwendel is a simple brainstorming board. Start a brainstorming, share the link, and everyone adds ideas, likes the good ones and sorts them into lanes and labels in real time. No one needs an account. PostgreSQL runs inside the app.

## Features

- Start a brainstorming in seconds and share the link
- Add, like, label and sort ideas in real time
- Lanes to group ideas
- Export ideas as CSV
- Old brainstormings are removed after 30 days

## How to use

1. Open mindwendel from the your dashboard.
2. Name a brainstorming and start it.
3. Share the link, and keep the admin link to manage the brainstorming later.

## Before you install

`URL_HOST` must be the address you open mindwendel at, like `192.168.1.20`, without http:// or a port, or the live updates do not connect. Brainstormings are removed after 30 days by default. Files on ideas are off because they need S3 storage. The secret keys are made on the first start and kept in the app's data folder.
