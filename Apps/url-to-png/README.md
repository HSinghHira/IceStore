---
site: https://jasonraimondi.github.io/url-to-png/
source: https://github.com/jasonraimondi/url-to-png
keywords: [screenshot, API, headless browser, thumbnail, Playwright, link preview, Open Graph, PNG]
services:
  - { name: API, path: /ping, icon: code }
variables:
  - name: LOG_LEVEL
    group: General
    default: "debug"
    description: >-
      How much it writes to the log: debug, info, warn or error.
  - name: NODE_ENV
    group: General
    default: "development"
    description: >-
      Set production for shorter logs.
  - name: ALLOW_LIST
    group: Sites
    default: ""
    description: >-
      Only these domains may be opened, separated by commas.
  - name: BLOCK_LIST
    group: Sites
    default: ""
    description: >-
      These domains may not be opened, separated by commas, like
      localhost.
  - name: CACHE_CONTROL
    group: General
    default: "public, max-age=86400, immutable"
    description: >-
      The Cache-Control header on answers.
  - name: BROWSER_TIMEOUT
    group: Browser
    default: "10000"
    description: >-
      How long to wait for a page, in milliseconds.
  - name: BROWSER_WAIT_UNTIL
    group: Browser
    default: "domcontentloaded"
    description: >-
      When a page counts as loaded: load, domcontentloaded or
      networkidle.
  - name: DEFAULT_WIDTH
    group: Defaults
    default: "250"
    description: >-
      Picture width in pixels when none is asked for.
  - name: DEFAULT_HEIGHT
    group: Defaults
    default: "250"
    description: >-
      Picture height in pixels when none is asked for.
  - name: DEFAULT_VIEWPORT_WIDTH
    group: Defaults
    default: "1080"
    description: >-
      Browser window width.
  - name: DEFAULT_VIEWPORT_HEIGHT
    group: Defaults
    default: "1080"
    description: >-
      Browser window height.
  - name: DEFAULT_IS_DARK_MODE
    group: Defaults
    default: "false"
    description: >-
      Ask pages for dark mode.
  - name: DEFAULT_DEVICE_SCALE_FACTOR
    group: Defaults
    default: "1"
    description: >-
      2 for sharp, retina pictures.
  - name: POOL_MAX
    group: Browser
    default: "10"
    description: >-
      Most browser pages open at once.
  - name: METRICS
    group: General
    default: "false"
    description: >-
      Turn on Prometheus metrics.
  - name: CRYPTO_KEY
    group: Security
    default: ""
    description: >-
      A key so only encrypted request links are answered.
  - name: AWS_BUCKET
    group: S3
    default: ""
    description: >-
      Bucket for STORAGE_PROVIDER=s3.
  - name: AWS_ACCESS_KEY_ID
    group: S3
    default: ""
    description: >-
      S3 access key.
  - name: AWS_SECRET_ACCESS_KEY
    group: S3
    default: ""
    description: >-
      S3 secret key.
  - name: AWS_ENDPOINT_URL_S3
    group: S3
    default: ""
    description: >-
      S3 address, for MinIO, Garage and others.
  - name: AWS_DEFAULT_REGION
    group: S3
    default: "us-east-1"
    description: >-
      S3 region.
  - name: AWS_FORCE_PATH_STYLE
    group: S3
    default: "false"
    description: >-
      true for MinIO and most self-hosted S3.
---

# URL-to-PNG

URL-to-PNG runs a headless Chromium and turns any web page into a PNG picture. Ask for http://[ZIMAOS-IP-ADDRESS]:7931/?url=https://example.com and you get a screenshot back, at the size you ask for, in light or dark mode, as a phone or a desktop, and with the full page if you like. Use it for link previews, thumbnails, dashboards and Open Graph images.

## Features

- One URL in, a PNG out
- Width, height, viewport, full page, mobile and dark mode options
- Keeps made screenshots on disk, in S3 or in CouchDB
- Allow and block lists for the sites it may open
- Optional encrypted request links so others can't misuse it

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7931/?url=https://example.com in a browser to get a screenshot.
2. Add &width=1200&height=630 for a set size, or &isFullHeight=true for the whole page.
3. Use the same address in your apps or HTML img tags.

## Before you install

URL-to-PNG is an API, not a website: open `http://[ZIMAOS-IP-ADDRESS]:7931/?url=https://example.com` and you get a PNG of that page back. `/ping` shows that it is running. It opens any address it is given, including ones on your home network, so keep it on your home network or set `ALLOW_LIST`. Screenshots are kept in the data folder so the same request is fast next time; set `STORAGE_PROVIDER=stub` to keep nothing. It runs as root (`user: "0:0"`) so it can write to the data folder ZimaOS makes.
