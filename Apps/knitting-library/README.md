---
source: https://github.com/ZeetLex/knitting-library
screenshots: [Home, Pattern library, Statistics]
keywords: [knitting, patterns, crochet, yarn, crafts, hobby, Ravelry, PDF library]
variables:
  - name: TRUSTED_PROXIES
    group: Network
    default: ""
    description: >-
      Proxy IPs or ranges whose forwarded headers are trusted.
  - name: KNITTING_BASE_PATH
    group: Network
    default: ""
    description: >-
      A path prefix like /knitting when a reverse proxy serves it
      there.
  - name: ALLOWED_ORIGINS
    group: Network
    default: ""
    description: >-
      Other browser origins allowed to call the API, comma
      separated.
---

# Knitting Library

Knitting Library is a home for your knitting patterns. Upload PDFs and pictures, tag and search them, draw notes and mark your rows on the pattern, keep a stash of your yarn with photos, and track the projects you are working on. Several people can each have an account.

## Features

- Upload PDF and image patterns
- Tags, categories and search
- Draw on patterns and keep a row counter
- Yarn stash with photos
- Project tracking
- More than one user

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8706.
2. Make the first admin account. There is no default password.
3. Upload your first pattern.

## Before you install

The first account you make is the admin. Do it straight after you install. More settings are in the Variables tab; add them in the app settings.
