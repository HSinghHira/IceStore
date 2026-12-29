---
site: https://gwfh.mranftl.com
source: https://github.com/majodev/google-webfonts-helper
screenshots: [Font picker]
keywords: [fonts, web fonts, typography, css, font download, Google Fonts, privacy]
services:
  - { name: Web page, path: /, icon: globe }
  - { name: API, path: /api/fonts, icon: code }
variables:
  - name: TIMEOUT_MS
    group: Server
    default: "60000"
    description: >-
      How long in milliseconds to wait for Google before giving up.
  - name: ENABLE_MIDDLEWARE_ACCESS_LOG
    group: Logs
    default: "false"
    description: >-
      Set to true to log every request.
---

# google-webfonts-helper

google-webfonts-helper lets you host Google Fonts yourself. Pick a font, its styles and character sets, and it gives you a zip with the font files and the CSS to paste into your site, so visitors' browsers never contact Google.

## Features

- Search every Google Font
- Pick styles, weights and character sets
- Zip download with woff2, woff, ttf, svg and eot files
- Ready CSS for modern or older browsers
- JSON API for scripts and build tools

## How to use

1. Open google-webfonts-helper and search for a font.
2. Pick the styles and character sets you need.
3. Copy the CSS and download the zip with the files.

## Before you install

**You must set `GOOGLE_FONTS_API_KEY` first.** Get a Google Fonts Developer API key in the Google Cloud console (APIs and Services, Credentials); without it no fonts are listed. Then open `http://[ZIMAOS-IP-ADDRESS]:7459`. More settings are in the Variables tab and are added in the app settings.
