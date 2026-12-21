---
source: https://github.com/static-web-server/static-web-server
keywords: [web server, static site, hosting, files, Nginx]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SERVER_BASIC_AUTH
    group: Security
    default: ""
    description: >-
      Sign-in as user:bcrypt-hash (made with htpasswd -nbB).
      Empty means no sign-in.
  - name: SERVER_DIRECTORY_LISTING_FORMAT
    group: Listing
    default: "html"
    description: >-
      html or json.
  - name: SERVER_DIRECTORY_LISTING_ORDER
    group: Listing
    default: "6"
    description: >-
      Sort order: 0-5 by name, size or date; 6 none.
  - name: SERVER_COMPRESSION
    group: Performance
    default: "true"
    description: >-
      false turns off compression.
  - name: SERVER_CACHE_CONTROL_HEADERS
    group: Performance
    default: "true"
    description: >-
      false turns off caching headers.
  - name: SERVER_CORS_ALLOW_ORIGINS
    group: Advanced
    default: ""
    description: >-
      Origins allowed to fetch your files (CORS), or *.
  - name: SERVER_PAGE_FALLBACK
    group: Advanced
    default: ""
    description: >-
      Page served for unknown paths (single-page apps), like
      /public/index.html.
  - name: SERVER_PAGE404
    group: Advanced
    default: ""
    description: >-
      Custom 404 page path.
  - name: SERVER_LOG_LEVEL
    group: Advanced
    default: "error"
    description: >-
      Log level: error, warn, info, debug, trace.
---

# Static Web Server

Static Web Server (SWS) is a small, very fast web server written in Rust. Drop a website built with Hugo, Astro, Jekyll or plain HTML into its folder and it is online on your network, with compression, caching headers, an optional file list, basic sign-in, CORS and single-page app fallback.

## Features

- Very fast and tiny (a few MB)
- Gzip, Brotli and Zstandard compression
- Optional directory listing (HTML or JSON)
- Basic sign-in with a password
- CORS, custom headers and redirects
- Fallback page for single-page apps

## How to use

1. Put your site or files in /DATA/AppData/static-web-server/public.
2. Open the app to see them.

## Before you install

Anyone on your network can open what you put in the public folder, unless you set SERVER_BASIC_AUTH.
