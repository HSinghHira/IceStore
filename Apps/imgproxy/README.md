---
site: https://imgproxy.net
source: https://github.com/imgproxy/imgproxy
keywords: [image resizing, image processing, thumbnails, cdn, convert, Cloudinary]
services:
  - { name: Health check, path: /health, icon: check }
variables:
  - name: IMGPROXY_KEY
    group: Signing
    default: ""
    description: >-
      Hex-encoded key for signed addresses. Set it together with IMGPROXY_SALT so only addresses your apps sign work.
  - name: IMGPROXY_SALT
    group: Signing
    default: ""
    description: >-
      Hex-encoded salt for signed addresses.
  - name: IMGPROXY_ALLOWED_SOURCES
    group: Sources
    default: ""
    description: >-
      Only fetch images from these addresses, separated by commas, like https://example.com/.
  - name: IMGPROXY_MAX_SRC_RESOLUTION
    group: Limits
    default: "50"
    description: >-
      Largest source image, in megapixels.
  - name: IMGPROXY_MAX_SRC_FILE_SIZE
    group: Limits
    default: "0"
    description: >-
      Largest source file, in bytes. 0 means no limit.
  - name: IMGPROXY_WORKERS
    group: Limits
    default: ""
    description: >-
      How many images are processed at once. Empty uses twice the number of CPU cores.
  - name: IMGPROXY_ENABLE_WEBP_DETECTION
    group: Formats
    default: "false"
    description: >-
      Set to true to send WebP to browsers that support it.
  - name: IMGPROXY_ENABLE_AVIF_DETECTION
    group: Formats
    default: "false"
    description: >-
      Set to true to send AVIF to browsers that support it.
  - name: IMGPROXY_QUALITY
    group: Formats
    default: "80"
    description: >-
      Default quality for JPEG, WebP and AVIF.
  - name: IMGPROXY_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      error, warn, info or debug.
---

# imgproxy

imgproxy is a fast image server for websites and apps. Ask for any picture through an address that says how you want it, and imgproxy fetches it, resizes, crops or converts it on the fly and sends it back, so you never store dozens of sizes.

## Features

- Resize, crop, rotate, blur, sharpen and add watermarks
- Converts to WebP, AVIF, JPEG, PNG and more, picking the best one for each browser
- Smart cropping that keeps the interesting part
- Signed addresses so only your apps can use it
- Reads from the web, S3, Google Cloud and Azure
- Very fast, built on libvips

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:7306/health` to check it runs.
2. Ask for a picture, like `http://[ZIMAOS-IP-ADDRESS]:7306/unsafe/rs:fit:300:300/plain/https://example.com/photo.jpg`.
3. Set `IMGPROXY_KEY` and `IMGPROXY_SALT` before you use it from a website, so only signed addresses work.

## Before you install

imgproxy has no web page and keeps no data: it answers image addresses on port 7306. Until you add `IMGPROXY_KEY` and `IMGPROXY_SALT` (hex strings, for example from `openssl rand -hex 32`) in the app settings, anyone on your network can use unsigned `/unsafe/...` addresses. Source limits, formats and workers are in the Variables tab. The app is ready a few seconds after it starts.
