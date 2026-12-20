---
site: https://notemark.docs.enchantedcode.co.uk
source: https://github.com/enchant97/note-mark
keywords: [notes, note taking, markdown, notebook]
screenshots: [Note view]
services:
  - { name: Web App, path: /, icon: globe }
  - { name: API docs, path: /api/docs, icon: code }
variables:
  - name: ENABLE_INTERNAL_LOGIN
    group: Sign-in
    default: "true"
    description: >-
      Allow signing in with a Note Mark password. Set false to only allow
      OIDC.
  - name: ENABLE_ANONYMOUS_USER_SEARCH
    group: Sign-in
    default: "true"
    description: >-
      Let visitors who are not signed in search for users.
  - name: AUTH_TOKEN__EXPIRY
    group: Sign-in
    default: "259200"
    description: >-
      How long you stay signed in, in seconds. The default is 3 days.
  - name: AUTH_TOKEN__SECRET
    group: Security
    default: ""
    description: >-
      Base64 secret of at least 32 bytes that signs sign-ins. Leave blank:
      one is made on first start and kept in the data folder.
  - name: OIDC__DISPLAY_NAME
    group: OIDC
    default: ""
    description: >-
      The sign-in button name, like Authentik. Set all OIDC values or none.
  - name: OIDC__PROVIDER_NAME
    group: OIDC
    default: ""
    description: >-
      A short id for the provider, kept in the database, like authentik.
  - name: OIDC__ISSUER_URL
    group: OIDC
    default: ""
    description: >-
      Your provider's issuer address.
  - name: OIDC__CLIENT_ID
    group: OIDC
    default: ""
    description: >-
      The client id you made at your provider.
  - name: OIDC__ENABLE_USER_CREATION
    group: OIDC
    default: "true"
    description: >-
      Make a Note Mark user the first time someone signs in with OIDC.
  - name: FILE_SIZE_LIMIT
    group: Files
    default: "12M"
    description: >-
      Biggest file you can attach to a note.
  - name: CUSTOM_CSS_PATH
    group: Look
    default: ""
    description: >-
      Path to a CSS file inside the container to change the look, like
      /data/custom.css.
  - name: LOGGING__LEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info, warn or error.
  - name: LOGGING__ENABLE_JSON
    group: Logs
    default: "true"
    description: >-
      Write the log as JSON. Set false for plain lines.
---

# Note Mark

Note Mark is a fast, simple notes app for Markdown. Write and read notes in your browser, add pictures and files, and keep everything as plain Markdown files on your own server.

## Features

- GitHub-style Markdown, with a fast editor and shortcuts
- Notes kept as normal files and folders
- Attach images and other files to a note
- Share notes, with friendly links
- Dark and light themes, works on phones, OIDC sign-in

## How to use

1. Open Note Mark and make your account with Sign Up.
2. Set ENABLE_INTERNAL_SIGNUP to false so no one else can.
3. Make a note and start writing.

## Before you install

Note Mark has no default login: make your account at http://[ZIMAOS-IP-ADDRESS]:7018 with Sign Up, then set ENABLE_INTERNAL_SIGNUP to false so no one else can. The token secret is made on first start and kept in the data folder. PUBLIC_URL can stay on localhost for normal use in your home network; set it to the address people really use (your https domain behind a reverse proxy) for OIDC sign-in and secure cookies. Notes are plain files under data/notes; if you change them outside Note Mark, run `docker exec note-mark /note-mark clear-cache`.
