---
site: https://docs.imagor.net
source: https://github.com/cshum/imagor
keywords: [image processing, resize, thumbnail, crop, image server, libvips, webp, avif, thumbor, imgproxy]
services:
  - { name: Image links, path: /, icon: globe }
variables:
  - name: IMAGOR_SECRET
    group: Security
    default: ""
    description: >-
      Secret for signed links. Set it together with IMAGOR_UNSAFE=0 so
      only links signed with this secret work.
  - name: IMAGOR_SIGNER_TYPE
    group: Security
    default: "sha1"
    description: >-
      Hash used for signed links: sha1, sha256 or sha512.
  - name: HTTP_LOADER_ALLOWED_SOURCES
    group: Loading images
    default: ""
    description: >-
      Web hosts imagor may load pictures from, separated by commas (like
      *.example.com). Empty allows every host.
  - name: HTTP_LOADER_DISABLE
    group: Loading images
    default: "false"
    description: >-
      Set to true so imagor only loads pictures from its own images
      folder, never from the web.
  - name: HTTP_LOADER_MAX_ALLOWED_SIZE
    group: Loading images
    default: "0"
    description: >-
      Largest picture in bytes imagor downloads from the web. 0 means no
      limit.
  - name: HTTP_LOADER_BLOCK_PRIVATE_NETWORKS
    group: Loading images
    default: "false"
    description: >-
      Set to true so imagor won't load pictures from addresses on your
      home network.
  - name: FILE_STORAGE_BASE_DIR
    group: Loading images
    default: ""
    description: >-
      Folder where imagor keeps a copy of every picture it downloaded
      (like /data/storage). Empty turns it off.
  - name: FILE_RESULT_STORAGE_EXPIRATION
    group: Cache
    default: "0s"
    description: >-
      How long finished images stay in the cache folder, like 168h. 0s
      keeps them forever.
  - name: IMAGOR_AUTO_WEBP
    group: Output
    default: "false"
    description: >-
      Set to true to send WebP to browsers that support it.
  - name: IMAGOR_AUTO_AVIF
    group: Output
    default: "false"
    description: >-
      Set to true to send AVIF to browsers that support it.
  - name: IMAGOR_CACHE_HEADER_TTL
    group: Output
    default: "168h"
    description: >-
      How long browsers may keep a finished image.
  - name: SERVER_CORS
    group: Server
    default: "false"
    description: >-
      Set to true so web pages on other addresses can load images with
      scripts.
  - name: DEBUG
    group: Logs
    default: "false"
    description: >-
      Set to true for detailed logs.
---

# imagor

imagor is a fast image processing server. You ask for a picture with a link that says how to change it (size, crop, filters, format) and imagor sends the finished image back. It uses the same link style as thumbor, so it can replace it. It has no web page of its own: it is a service for your websites and apps.

## Features

- Resize, crop, smart crop, rotate and flip
- Filters: blur, watermark, fill, hue, quality, format and more
- WebP, AVIF, JPEG XL, PNG, GIF and animated images
- Loads pictures from the web or from its own images folder
- Keeps finished images in a cache folder
- thumbor compatible links, optional signed links

## How to use

1. In the Files app, make a folder named `images` in `AppData/imagor/data` and put a picture in it, like `photo.jpg`.
2. Open `http://[ZIMAOS-IP-ADDRESS]:7450/unsafe/fit-in/300x300/photo.jpg` to get it at 300 by 300.
3. Use any picture on the web the same way: `http://[ZIMAOS-IP-ADDRESS]:7450/unsafe/200x200/smart/https://example.com/image.png`

The link format and every filter are in the [imagor docs](https://docs.imagor.net/image-endpoint).

## Before you install

imagor has no web page; opening `http://[ZIMAOS-IP-ADDRESS]:7450` only shows its version. It starts with `IMAGOR_UNSAFE=1`, so anyone who can reach the port can use `/unsafe/` links. That is fine on a home network. To accept signed links only, set `IMAGOR_SECRET` and change `IMAGOR_UNSAFE` to `0`. More settings are in the Variables tab and are added in the app settings.
