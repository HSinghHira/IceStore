---
site: https://glasshome.app
source: https://github.com/glasshome/homeassistant-addon
screenshots: [Midnight Glass, Chalkboard theme]
keywords: [home assistant, dashboard, smart home, wall tablet, home automation, lovelace]
variables:
  - name: TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      Addresses of your reverse proxy, comma separated, like
      127.0.0.0/8, so GlassHome trusts its headers.
---

# GlassHome

GlassHome is a dashboard for Home Assistant that looks good on a wall tablet, a phone or a computer. Drag widgets for lights, locks, climate, media and weather onto rooms, pick a theme like Midnight Glass or Chalkboard, and control your home from one page.

## Features

- Drag-and-drop widgets for lights, locks, climate, media, weather and scenes
- Rooms and people, with a greeting for each person
- Many themes, light and dark
- Made for wall tablets, phones and desktops
- Signs in to Home Assistant, so no extra accounts

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8570 in your browser.
2. Type your Home Assistant address, like http://192.168.1.20:8123, and sign in.
3. Pick a theme and add widgets to your rooms.

## Before you install

You need Home Assistant running somewhere on your network. You can type its address on the first page, or set HA_URL before installing. More settings are in the Variables tab; add them in the app settings.
