---
source: https://github.com/lukewhrit/spacebin
keywords: [pastebin, paste, code sharing, snippets, hastebin, text sharing]
variables:
  - name: SPIRIT_USERNAME
    group: Privacy
    default: ""
    description: >-
      A Basic Auth user name. With a password, the whole site asks for
      them.
  - name: SPIRIT_PASSWORD
    group: Privacy
    default: ""
    description: >-
      The Basic Auth password.
  - name: SPIRIT_ACCOUNTS_ENABLED
    group: Accounts
    default: "false"
    description: >-
      Set to true so people can sign up and edit or delete their own
      documents.
  - name: SPIRIT_EXPIRATION_AGE
    group: Documents
    default: "0"
    description: >-
      Hours after which documents are deleted. 0 keeps them forever.
  - name: SPIRIT_MAX_SIZE
    group: Documents
    default: "400000"
    description: >-
      The longest document allowed, in characters.
  - name: SPIRIT_ID_TYPE
    group: Documents
    default: "key"
    description: >-
      Link style: key for random letters, phrase for words.
  - name: SPIRIT_ID_LENGTH
    group: Documents
    default: "8"
    description: >-
      How long document links are.
  - name: SPIRIT_RATELIMITER
    group: Server
    default: "200x5"
    description: >-
      Requests allowed per visitor, as requests x seconds.
  - name: SPIRIT_TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      Reverse proxy IP ranges (CIDRs), comma separated, so rate limits see
      real visitors.
  - name: SPIRIT_HEADLESS
    group: Server
    default: "false"
    description: >-
      Set to true to turn off the web page and keep only the API.
---

# Spacebin

Spacebin is a small pastebin for sharing text and code. Paste, get a short link and send it; use the web page or a plain HTTP API from your scripts, with optional accounts, collections and expiry.

## Features

- Paste text or code and get a short link, with syntax highlighting
- Simple HTTP API for scripts and the command line
- Collections that group several documents under one link
- Optional accounts to edit and delete your own documents
- Expiry for old documents, size limits and rate limiting
- Optional Basic Auth to keep the whole site private

## How to use

1. Open Spacebin from the your dashboard.
2. Type or paste your text and press save.
3. Copy the link from the address bar and share it.

## Before you install

Spacebin is open to anyone who can reach it: they can paste and read documents. To keep it private, set `SPIRIT_USERNAME` and `SPIRIT_PASSWORD` in the app settings and the whole site asks for them. Documents live in `/DATA/AppData/spacebin/data`. The app starts in a few seconds.
