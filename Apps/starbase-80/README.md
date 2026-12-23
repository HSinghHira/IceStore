---
site: https://github.com/notclickable-jordan/starbase-80
source: https://github.com/notclickable-jordan/starbase-80
screenshots: [Light mode, Dark mode]
keywords: [homepage, dashboard, start page, links, Homer, Homepage, Heimdall]
services:
  - { name: Homepage, path: /, icon: globe }
variables:
  - name: LOGO
    group: Look
    default: "/logo.png"
    description: >-
      The logo at the top. Leave it empty to hide it.
  - name: HEADER
    group: Look
    default: "true"
    description: >-
      false hides the title and logo.
  - name: HEADERLINE
    group: Look
    default: "true"
    description: >-
      false hides the line under the header.
  - name: HEADERTOP
    group: Look
    default: "false"
    description: >-
      true puts the header on top instead of on the left.
  - name: CATEGORIES
    group: Look
    default: "normal"
    description: >-
      small for smaller, uppercase category names.
  - name: BGCOLOR
    group: Look
    default: "theme(colors.slate.50)"
    description: >-
      Page colour in light mode, a hex colour or a Tailwind colour.
  - name: BGCOLORDARK
    group: Look
    default: "theme(colors.gray.950)"
    description: >-
      Page colour in dark mode.
  - name: CATEGORYBUBBLECOLORLIGHT
    group: Look
    default: "theme(colors.white)"
    description: >-
      Category bubble colour in light mode.
  - name: CATEGORYBUBBLECOLORDARK
    group: Look
    default: "theme(colors.black)"
    description: >-
      Category bubble colour in dark mode.
  - name: NEWWINDOW
    group: General
    default: "true"
    description: >-
      false opens links in the same tab.
  - name: HOVER
    group: Look
    default: "none"
    description: >-
      underline underlines names when you point at them.
---

# Starbase 80

Starbase 80 is a simple, good-looking homepage for your home server. It shows your apps and links in categories, each with a big icon, a name and a short description. Icons can be your own pictures, Dashboard Icons, selfh.st icons or any Material Design icon by name. It works in light and dark mode and on phones.

## Features

- Apps and links in categories with big icons
- Dashboard Icons, selfh.st icons, Material Design icons or your own pictures
- Light, dark or automatic theme
- Colours, title and logo set with variables
- One JSON file holds the whole page

## How to use

1. Open the Files app and go to /DATA/AppData/starbase-80/config.
2. Edit config.json: each category has a list of services with a name, uri, description and icon.
3. Restart the app. The page is rebuilt on every start.

## Before you install

The page is built from **`config.json`** in `/DATA/AppData/starbase-80/config`. The first start writes a starter file with two links; edit it in the Files app (format in the [upstream guide](https://github.com/notclickable-jordan/starbase-80#configuration)) and **restart the app** to see changes, because the page is rebuilt on every start (about a minute). Put your own icon pictures in the `icons` folder and use them as `/icons/<name>.png`.
