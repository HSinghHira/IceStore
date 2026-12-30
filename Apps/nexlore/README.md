---
site: https://github.com/DerKezorm/nexlore
source: https://github.com/DerKezorm/nexlore
screenshots: [Map, Note, Recipe]
keywords: [notes, Markdown, Obsidian, wiki, knowledge base, backlinks, second brain, Logseq]
variables:
  - name: NEXLORE_SETUP_TOKEN
    group: Setup
    default: ""
    description: >-
      Your own setup code for the first account, at least 16
      characters. Empty means a code is written to the log.
  - name: NEXLORE_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nexlore, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXLORE_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXLORE_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXLORE_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nexlore

nexlore is a notes app for your own server. Notes are Markdown files on your disk, written in an easy editor, linked with wiki links and backlinks and laid out as a map you can zoom into. It has daily notes, tasks, templates, canvases and spaces you share with others.

## Features

- Markdown files on your own disk
- Easy editor with wiki links and backlinks
- A map of your notes to zoom into
- Daily notes, tasks and templates
- Spaces shared with other people
- Accounts by invitation or OpenID Connect

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8645 in your browser.
2. Open the nexlore log in the ZimaOS app settings and copy the setup code.
3. Type the setup code and make your account. The first account runs the server.

## Before you install

Nothing needs to be set before you install. The setup code for the first account is in the app log. Back up the data folder. It holds the database and the key nexlore made for itself on first start. More settings are in the Variables tab; add them in the app settings.
