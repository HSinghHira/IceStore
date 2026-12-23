---
site: https://github.com/TempoWorks/txtdot
source: https://github.com/TempoWorks/txtdot
screenshots: [Home, Search]
keywords: [proxy, text, reader mode, privacy, lightweight, web pages, ad-free]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SEARX_URL
    group: Search
    default: ""
    description: >-
      The address of a SearXNG server, to turn on search.
  - name: SEARCH_BY_DEFAULT
    group: Search
    default: "false"
    description: >-
      true shows the search box first instead of the address box.
  - name: PROXY_RES
    group: Proxy
    default: "true"
    description: >-
      Load images and other files through txtdot.
  - name: IMG_COMPRESS
    group: Proxy
    default: "true"
    description: >-
      Shrink images on the way through. Needs PROXY_RES.
  - name: WEBDER_URL
    group: Proxy
    default: ""
    description: >-
      The address of a WebDer server, for pages that need a real browser.
  - name: TIMEOUT
    group: Server
    default: "0"
    description: >-
      How long to wait for a page, in milliseconds. 0 waits forever.
  - name: REVERSE_PROXY
    group: Server
    default: "false"
    description: >-
      true when txtdot sits behind a reverse proxy.
  - name: SWAGGER
    group: Server
    default: "false"
    description: >-
      true adds API docs at /doc.
---

# txtdot

txtdot is a proxy that fetches a web page for you and gives back only the text, links and images. Ads, pop-ups and heavy scripts are left behind, so pages load fast even on a slow phone.

## Features

- Strips pages down to readable text, links and pictures
- Images go through the proxy and can be compressed
- Engines for sites like StackOverflow and Habr
- Optional search through a SearXNG server
- An API to get the clean page as HTML or text

## How to use

1. Open txtdot from the your dashboard.
2. Paste the address of a page into the box.
3. Read the clean version and follow links inside txtdot.

## Before you install

Nothing needs to be set. txtdot has no sign-in, so anyone who can open it can make your server fetch pages; keep it on your home network.
