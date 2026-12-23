---
site: https://github.com/pawelmalak/flame
source: https://github.com/pawelmalak/flame
screenshots: [Home, Apps, Bookmarks]
keywords: [start page, dashboard, homepage, bookmarks, apps, Heimdall, Homer]
services:
  - { name: Web App, path: /, icon: globe }
---

# Flame

Flame is a self-hosted start page. Add your apps and bookmarks with a built-in editor, search the web from the same page, and pick from many themes. It can also find apps by their Docker labels.

## Features

- Apps and bookmark groups with icons
- Built-in editors, no config files
- Search bar with many search engines
- Weather and a greeting
- Many themes and custom CSS
- Find apps from Docker labels

## How to use

1. Open Flame from the your dashboard.
2. Sign in with the password from the log to edit.
3. Add your apps and bookmarks.

## Before you install

Nothing needs to be set. Each install makes its own password on first start; it is shown in the log (ZimaOS app settings) and saved in the data folder. Upstream ships flame_password, which this version replaces. Anyone can view the page; the password is only needed to edit it.
