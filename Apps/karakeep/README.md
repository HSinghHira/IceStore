---
site: https://karakeep.app
source: https://github.com/karakeep-app/karakeep
screenshots: [Home, Home (dark)]
keywords: [bookmarks, read later, notes, web archive, search, Pocket, Raindrop, Hoarder]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: DISABLE_SIGNUPS
    group: Accounts
    default: "false"
    description: >-
      Set to true to stop new sign-ups.
  - name: DISABLE_PASSWORD_AUTH
    group: Accounts
    default: "false"
    description: >-
      Set to true to only allow sign-in with OAuth.
  - name: EMAIL_VERIFICATION_REQUIRED
    group: Accounts
    default: "false"
    description: >-
      Set to true to ask new users to confirm their email (needs SMTP).
  - name: OAUTH_WELLKNOWN_URL
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect discovery address of your sign-in provider.
  - name: OAUTH_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      OAuth client ID.
  - name: OAUTH_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      OAuth client secret.
  - name: OAUTH_PROVIDER_NAME
    group: Sign-in
    default: "Custom Provider"
    description: >-
      Name shown on the sign-in button.
  - name: OPENAI_API_KEY
    group: AI
    default: ""
    description: >-
      OpenAI key for automatic tags and summaries.
  - name: OPENAI_BASE_URL
    group: AI
    default: ""
    description: >-
      Address of another OpenAI-compatible service.
  - name: OLLAMA_BASE_URL
    group: AI
    default: ""
    description: >-
      Address of your Ollama server for local AI tags.
  - name: INFERENCE_TEXT_MODEL
    group: AI
    default: ""
    description: >-
      Model used for text tags (leave empty for the default).
  - name: INFERENCE_IMAGE_MODEL
    group: AI
    default: ""
    description: >-
      Model used for image tags (leave empty for the default).
  - name: INFERENCE_LANG
    group: AI
    default: "english"
    description: >-
      Language the tags are written in.
  - name: CRAWLER_FULL_PAGE_ARCHIVE
    group: Saving pages
    default: "false"
    description: >-
      Set to true to keep a full offline copy of every page.
  - name: CRAWLER_FULL_PAGE_SCREENSHOT
    group: Saving pages
    default: "false"
    description: >-
      Set to true to keep a full-page screenshot.
  - name: CRAWLER_VIDEO_DOWNLOAD
    group: Saving pages
    default: "false"
    description: >-
      Set to true to download videos from saved links.
  - name: MAX_ASSET_SIZE_MB
    group: Saving pages
    default: "50"
    description: >-
      Largest file you can upload
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      SMTP server for emails.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      SMTP port.
  - name: SMTP_SECURE
    group: Email
    default: "false"
    description: >-
      Set to true for SMTP over TLS.
  - name: SMTP_USER
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: SMTP_FROM
    group: Email
    default: ""
    description: >-
      Address emails come from.
  - name: LOG_LEVEL
    group: Server
    default: "info"
    description: >-
      How much is written to the log.
---

# Karakeep

Karakeep (formerly Hoarder) is a place to keep everything you want to come back to: links, notes and images. It saves a copy of each page, finds the title and picture, makes everything searchable and can tag things for you with AI. Search (Meilisearch) and a headless Chrome for saving pages run inside the app.

## Features

- Save links, notes, images and PDFs
- Full-text search over everything you saved
- Saves a full copy of each page so it never disappears
- Automatic tags with OpenAI or your own Ollama
- Lists, highlights, RSS feeds and rules
- Browser extensions and phone apps

## How to use

1. Set PUBLIC_URL to your ZimaOS address before you install.
2. Open Karakeep and make your account. The first account is the admin.
3. Install the browser extension or phone app and point it at your address.

## Before you install

**Set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7797`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP. The first account you make is the admin.
