---
source: https://github.com/orhun/rustypaste
keywords: [pastebin, file upload, cli, file sharing]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: AUTH_TOKEN
    group: Tokens
    default: "(made for you)"
    description: >-
      Token needed to upload. Blank means one is made and
      printed in the log.
  - name: DELETE_TOKEN
    group: Tokens
    default: "(made for you)"
    description: >-
      Token needed to delete a paste. Blank means one is made
      and kept in data/icestore/secrets.env.
  - name: RUST_LOG
    group: Logging
    default: "info"
    description: >-
      Log detail: error, warn, info or debug.
---

# rustypaste

rustypaste is a tiny, fast server for sharing files and text from the command line. Send a file with curl and get back a short link to share. Links can expire after a time you choose, can be one-shot (deleted after the first view), or can shorten a long URL. It needs no database: files are kept in a folder.

## Features

- Upload files and text with one curl command
- Short, readable random links
- Expiring and one-shot links
- URL shortener
- Upload token for this install
- One config.toml file that reloads by itself

## How to use

1. Copy the TOKEN from the CREDENTIALS box in the app log.
2. Upload with curl -F file=@notes.txt -H 'Authorization: TOKEN' and the app address.
3. Share the link it prints.

## Before you install

rustypaste has no web page for uploading: you upload with curl or the rustypaste-cli tool. Reading a link works in any browser.
