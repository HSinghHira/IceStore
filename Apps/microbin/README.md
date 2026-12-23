---
site: https://github.com/szabodanika/microbin
source: https://github.com/szabodanika/microbin
screenshots: [New paste]
keywords: [pastebin, file sharing, url shortener, paste, encryption, privatebin]
services:
  - { name: Web App, path: /, icon: globe }
  - { name: Admin, path: /admin, icon: grid }
variables:
  - name: MICROBIN_UPLOADER_PASSWORD
    group: Access
    default: ""
    description: >-
      A password people need to make pastes.
  - name: MICROBIN_PRIVATE
    group: Access
    default: "true"
    description: >-
      true hides pastes from the list page.
  - name: MICROBIN_NO_LISTING
    group: Access
    default: "false"
    description: >-
      true removes the list page.
  - name: MICROBIN_READONLY
    group: Access
    default: "false"
    description: >-
      true stops new pastes.
  - name: MICROBIN_PUBLIC_PATH
    group: Links
    default: ""
    description: >-
      The address MicroBin is opened at, used in shared links and QR
      codes.
  - name: MICROBIN_QR
    group: Links
    default: "false"
    description: >-
      true shows a QR code for each paste.
  - name: MICROBIN_DEFAULT_EXPIRY
    group: Pastes
    default: "24hour"
    description: >-
      The expiry picked first, like 1hour, 24hour or 1week.
  - name: MICROBIN_MAX_EXPIRY
    group: Pastes
    default: "1week"
    description: >-
      The longest expiry people can pick.
  - name: MICROBIN_ETERNAL_PASTA
    group: Pastes
    default: "false"
    description: >-
      true lets pastes never expire.
  - name: MICROBIN_MAX_FILE_SIZE_UNENCRYPTED_MB
    group: Pastes
    default: "2048"
    description: >-
      The biggest file, in MB, without encryption.
  - name: MICROBIN_HIGHLIGHTSYNTAX
    group: Look
    default: "true"
    description: >-
      Syntax highlighting for code.
  - name: MICROBIN_WIDE
    group: Look
    default: "false"
    description: >-
      true uses a wider page.
  - name: MICROBIN_DISABLE_TELEMETRY
    group: Other
    default: "false"
    description: >-
      true turns off anonymous telemetry.
---

# MicroBin

MicroBin is a small pastebin and file sharing app. Paste text or code, upload a file, or shorten a link, then share the address. Pastes can expire, burn after reading, and be encrypted in the browser.

## Features

- Text, code, files and URL redirects
- Expiry times and burn after reading
- Encryption in the browser or on the server
- Syntax highlighting and QR codes
- Private, read-only and editable pastes
- An admin page to see and remove pastes

## How to use

1. Open MicroBin from the your dashboard.
2. Paste text or pick a file, choose an expiry and save.
3. Share the address it gives you.

## Before you install

Nothing needs to be set. Each install makes its own admin password; it is shown in the log (ZimaOS app settings) and saved in the data folder. Upstream ships m1cr0b1n, which this version replaces. Anyone who can open MicroBin can paste, so keep it on your home network or set `MICROBIN_UPLOADER_PASSWORD`.
