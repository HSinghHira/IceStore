---
site: https://github.com/knrdl/hubleys-dashboard
source: https://github.com/knrdl/hubleys-dashboard
screenshots: [Start page]
keywords: [dashboard, start page, homepage, links, bookmarks, Homer, Heimdall, Dashy]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: UNSPLASH_API_KEY
    group: General
    default: ""
    description: >-
      Unsplash Access Key for Unsplash backgrounds.
  - name: SINGLE_USER_MODE
    group: General
    default: "true"
    description: >-
      false: users come from a sign-in proxy (Authelia and similar)
      through the Remote-* headers.
  - name: ADMINS
    group: General
    default: ""
    description: >-
      With SINGLE_USER_MODE=false: who is admin, such as user:me,
      group:admins.
  - name: ORIGIN
    group: General
    default: ""
    description: >-
      The address people use, such as https://home.example.com. Leave
      empty to follow the browser's address.
  - name: LOG_LEVEL
    group: General
    default: "info"
    description: >-
      debug, info, warn or error.
  - name: BACKGROUND_IMG_MAX_UPLOAD_MB
    group: General
    default: "10"
    description: >-
      Largest background photo you can upload, in MB.
  - name: HTTP_HEADER_USERID
    group: Sign-in proxy
    default: "Remote-User"
    description: >-
      Header with the user id.
  - name: HTTP_HEADER_USERNAME
    group: Sign-in proxy
    default: "Remote-Name"
    description: >-
      Header with the user name.
  - name: HTTP_HEADER_EMAIL
    group: Sign-in proxy
    default: "Remote-Email"
    description: >-
      Header with the email.
  - name: HTTP_HEADER_GROUPS
    group: Sign-in proxy
    default: "Remote-Groups"
    description: >-
      Header with the groups.
---

# Hubleys

Hubleys is a start page for your home server. It shows your apps as tiles and folders, with a search bar for the web or your tiles, the weather, a calendar, a clock, a stopwatch and a timer. Backgrounds can be your own photos, Unsplash pictures or colours. The tiles and links are set in one config.yml file. This version runs in single-user mode and works on a plain http address.

## Features

- App tiles and folders from one config.yml
- Search bar for DuckDuckGo, Wikipedia and more, or your tiles
- Weather and forecast (free OpenWeatherMap key)
- Calendar from iCal links, clock, stopwatch and timer
- Backgrounds: your photos, Unsplash or colours
- Messages and per-group tiles for several users behind a sign-in proxy

## How to use

1. Open Hubleys.
2. Edit config.yml in the app folder with the Files app to add your tiles.
3. Open Settings, then Admin, then Reload application.

## Before you install

Hubleys runs in **single-user mode**: there is no sign-in, so anyone who can open the address can change the settings. Tiles, folders, search engines and calendars are set in `/DATA/AppData/hubleys/data/config.yml` ([example](https://github.com/knrdl/hubleys-dashboard/blob/main/src/lib/server/sysconfig/default.yml)); click Settings, Admin, Reload application after a change. For several users, put a sign-in proxy such as Authelia in front and set `SINGLE_USER_MODE=false`.
