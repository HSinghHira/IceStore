---
site: https://algernon.roboticoverlords.org
source: https://github.com/xyproto/algernon
screenshots: [Styled Markdown, Lua error page]
keywords: [web server, markdown, lua, static site, http2, nginx, Apache]
services:
  - { name: Website, path: /, icon: globe }
variables:
  - name: ALGERNON_MODE
    group: Server
    default: "dev"
    description: >-
      dev shows Lua errors in the browser and turns caching off, so a saved
      file shows on the next reload. Set to prod for caching and no error
      pages.
  - name: ALGERNON_ARGS
    group: Server
    default: ""
    description: >-
      Extra algernon command line flags, separated by spaces, like --nolimit
      or --theme=dark.
---

# Algernon

Algernon is a small, self-contained web server. Drop Markdown, HTML, Lua, Pongo2, Amber or JSX files in a folder and it serves them as web pages, with server-side Lua for small apps and APIs and a built-in key/value database.

## Features

- Markdown pages with built-in themes
- Server-side Lua for pages, forms and JSON APIs
- Pongo2, Amber, HTML and JSX templates
- Built-in database, users and permissions
- Dev mode that shows changes and errors at once, or a cached production mode
- A welcome page on first start so you can see it works

## How to use

1. Open Algernon from your dashboard to see the welcome page.
2. Open /DATA/AppData/algernon/www with the Files app and replace index.md with your own files.
3. Reload the page in your browser to see your changes.

## Before you install

Algernon serves the files in `/DATA/AppData/algernon/www`. On first start it puts a welcome page there; replace it with your own Markdown, HTML or Lua files using the Files app. There is no sign-in: anyone who can open `http://[ZIMAOS-IP-ADDRESS]:7551` can see the pages. It starts in dev mode, which shows errors and does not cache files; set `ALGERNON_MODE=prod` in the app settings for a finished site. Every other setting is optional and listed in the Variables tab.
