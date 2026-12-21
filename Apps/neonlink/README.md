---
site: https://github.com/AlexSciFier/neonlink
source: https://github.com/AlexSciFier/neonlink
keywords: [bookmarks, start page, dashboard, links]
screenshots: [Dashboard, Links, Links in the dark theme]
variables:
  - name: FILE_SIZE_LIMIT
    group: Server
    default: "15728640"
    description: >-
      Largest background picture you can upload, in bytes.
  - name: URL_PASRER_SIZE_LIMIT
    group: Server
    default: "15728640"
    description: >-
      Largest page NeonLink reads when it fills in a link's title and icon, in
      bytes. The name is spelled this way upstream.
  - name: FASTIFY_PLUGIN_TIMEOUT
    group: Server
    default: "120000"
    description: >-
      Set to 0 if the app stops on start with an AVV_ERR_READY_TIMEOUT error on a slow machine.
  - name: FASTIFY_LOG_LEVEL
    group: Logs
    default: "error"
    description: >-
      error, warn, info or debug.
---

# NeonLink

NeonLink is a small, fast bookmark manager. Save links with tags, find them again with search, and lay your favourites out on a dashboard you can use as your browser's start page.

## Features

- Title, description and icon filled in from the link
- Tags, categories and search
- Dashboard with your own background picture
- Accounts for several people, light and dark themes
- Light enough for a Raspberry Pi

## How to use

1. Open the app and register your account. The first account is the admin.
2. In Settings, turn off registration so nobody else can sign up.
3. Add links, give them tags and pin your favourites to the dashboard.

## Before you install

Open `http://[ZIMAOS-IP-ADDRESS]:7321` right after installing and register: the first account becomes the admin, and anyone who opens the page can register until you turn registration off in Settings. Bookmarks, users and settings are kept in `/DATA/AppData/neonlink/data`. The few server settings are in the Variables tab and are added in the app settings. The app is ready a few seconds after it starts.
