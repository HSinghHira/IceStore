---
site: https://codeberg.org/vixipy/Vixipy
source: https://github.com/searinminecraft/Vixipy
keywords: [pixiv, frontend, privacy, anime art, manga, illustrations, alternative frontend]
variables:
  - name: VIXIPY_INSTANCE_NAME
    group: Instance
    default: ""
    description: >-
      Short name shown in the header.
  - name: VIXIPY_NO_R18
    group: Content
    default: ""
    description: >-
      1 hides R-18 works.
  - name: VIXIPY_PIXIV_DIRECT_CONNECTION
    group: Network
    default: ""
    description: >-
      1 connects to pixiv directly if Cloudflare gives trouble.
  - name: VIXIPY_LOG_HTTP
    group: Logging
    default: ""
    description: >-
      0 turns off request logging.
  - name: VIXIPY_LOG_PIXIV
    group: Logging
    default: ""
    description: >-
      0 turns off pixiv API logging.
  - name: VIXIPY_QUART_RATE_LIMITER_ENABLED
    group: Protection
    default: ""
    description: >-
      1 turns on rate limiting (needs memcached).
  - name: VIXIPY_MEMCACHED_HOST
    group: Protection
    default: ""
    description: >-
      memcached host for caching and rate limiting.
  - name: VIXIPY_SECRET_KEY
    group: Security
    default: ""
    description: >-
      Session secret. Blank uses the one made on the first start.
---

# Vixipy

Vixipy is an alternative frontend for the art site pixiv. It shows rankings, artworks, manga, novels, users and search results through your own server, so pixiv sees your server instead of your browser, with no tracking scripts and a clean interface that works without JavaScript. You can sign in with your pixiv session token to see your feed and bookmarks, and every image is proxied.

## Features

- Rankings, artworks, manga, novels and users from pixiv
- Search with filters
- Images proxied through your server
- Works without JavaScript, no tracking
- Optional sign-in with your pixiv token
- Material You theming and many languages

## How to use

1. Open the app.
2. Browse the rankings or search for artworks and artists.
3. To see your own feed, sign in with your pixiv session token from the settings page.

## Before you install

Vixipy needs internet access to pixiv. Anyone who can open the page uses your server to reach pixiv, so keep the port on your home network.
