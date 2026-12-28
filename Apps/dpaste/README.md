---
site: https://github.com/DarrenOfficial/dpaste
source: https://github.com/DarrenOfficial/dpaste
keywords: [pastebin, paste, code snippets, syntax highlighting, Pastebin, GitHub Gist]
variables:
  - name: SECRET_KEY
    group: Security
    default: ""
    description: >-
      Django secret key. Blank uses the one made on the first start.
  - name: DATABASE_URL
    group: Database
    default: "sqlite:////db/dpaste.sqlite"
    description: >-
      Database to use, for example postgres://user:password@host/dpaste.
  - name: ALLOWED_HOSTS
    group: Security
    default: "*"
    description: >-
      Host names the site answers to, separated by commas.
  - name: DEBUG
    group: Advanced
    default: "False"
    description: >-
      True shows Django debug pages. Never on a public site.
---

# dpaste

dpaste is a lightweight Django pastebin. Paste code or text, pick one of hundreds of languages for syntax highlighting, choose when the snippet expires (or make it a one-time snippet that is deleted after it is read), and share the short link. Snippets can be viewed raw, downloaded, replied to and compared, and there is an API for posting from scripts and editors.

## Features

- Syntax highlighting for hundreds of languages
- Expiry times and one-time snippets
- Raw view, download and diff between versions
- Simple API for posting from the command line
- No accounts needed
- SQLite by default, PostgreSQL or MySQL with DATABASE_URL

## How to use

1. Open the app.
2. Paste your code, pick the language and when it should expire.
3. Share the link of the new snippet.

## Before you install

Anyone who can open the page can paste. Keep the port on your home network unless you want a public pastebin.
