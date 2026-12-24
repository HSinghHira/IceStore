---
site: https://yopass.se/
source: https://github.com/jhaals/yopass
keywords: [secret sharing, password sharing, one-time link, encryption, self-destructing messages, onetimesecret, Privnote]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: DEFAULT_EXPIRY
    group: Secrets
    default: "1h"
    description: >-
      The expiry picked by default, like 1h, 1d or 1w.
  - name: MAX_LENGTH
    group: Secrets
    default: "10000"
    description: >-
      The longest secret, in characters, that can be sent.
  - name: MAX_FILE_SIZE
    group: Secrets
    default: "512KB"
    description: >-
      The biggest file that can be uploaded, like 512KB or 5MB.
  - name: FORCE_ONETIME_SECRETS
    group: Secrets
    default: "false"
    description: >-
      Set to true so every secret can only be opened once.
  - name: DEFAULT_ONETIME_SECRETS
    group: Secrets
    default: "true"
    description: >-
      Set to false so the one-time box starts unticked.
  - name: DISABLE_UPLOAD
    group: Secrets
    default: "false"
    description: >-
      Set to true to turn off file uploads.
  - name: READ_ONLY
    group: Secrets
    default: "false"
    description: >-
      Set to true so this server only opens links and cannot make new secrets.
  - name: APP_NAME
    group: Look
    default: ""
    description: >-
      A name to show instead of Yopass.
  - name: LOGO_URL
    group: Look
    default: ""
    description: >-
      Address of a logo picture to show at the top.
  - name: PRIVACY_NOTICE_URL
    group: Look
    default: ""
    description: >-
      Link to your privacy notice, shown in the footer.
  - name: IMPRINT_URL
    group: Look
    default: ""
    description: >-
      Link to your imprint page, shown in the footer.
  - name: NO_LANGUAGE_SWITCHER
    group: Look
    default: "false"
    description: >-
      Set to true to hide the language menu.
  - name: TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      Comma-separated IPs or ranges of reverse proxies whose X-Forwarded-For headers are trusted.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much the server logs: error, warn, info or debug.
---

# Yopass

Yopass lets you send a password, an API key or a small file with a link instead of pasting it into email or chat. The secret is encrypted in your browser before it is sent, the key stays in the link, and the secret is deleted after it is opened once or when it expires. Memcached comes with the app, so nothing else is needed.

## Features

- End-to-end encryption in the browser (OpenPGP)
- One-time links, or links that last until they expire
- Expiry from one hour to a week
- Small file uploads
- No accounts and no tracking

## How to use

1. Open Yopass from your dashboard.
2. Type or paste the secret, pick an expiry and click Encrypt.
3. Send the link you get to the other person.

## Before you install

Nothing needs to be set. Yopass has no sign-in: anyone who can open the page can make secret links, so keep it on your home network or behind a reverse proxy with a login. Secrets are kept only in Memcached's memory, so they are gone after a restart. More settings are in the Variables tab; add them in the app settings.
