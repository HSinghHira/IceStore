---
site: https://gitlab.com/ogarcia/lesma
source: https://github.com/ogarcia/lesma
keywords: [lesma, pastebin, paste, share text, curl, snippets]
variables:
  - name: LESMA_DEFAULT_EXPIRE_BROWSER
    group: Pastes
    default: "24"
    description: >-
      Hours a paste made in the browser lives by default.
  - name: LESMA_MAX_EXPIRE
    group: Pastes
    default: "720"
    description: >-
      Longest life of a paste, in hours.
  - name: LESMA_TEXT_SIZE_LIMIT
    group: Pastes
    default: "1MiB"
    description: >-
      Largest text paste.
  - name: LESMA_BINARY_SIZE_LIMIT
    group: Pastes
    default: "10MiB"
    description: >-
      Largest file upload.
---

# Lesma

Lesma is a small pastebin that works from the browser and from the command line. Paste text or upload a file, pick how long it lives and how many times it can be read, and share the link. Pastes can have a password.

## Features

- Paste from the browser or with curl
- Text and small files
- Expiry time and view limits
- Optional password per paste
- Syntax colours

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8185.
2. Paste text, set the expiry and save.
3. From a terminal, try curl -F lesma=@file.txt http://[ZIMAOS-IP-ADDRESS]:8185.

## Before you install

Start the installation. It is ready in a second. Anyone who can open the page can paste, so keep it on your home network.
