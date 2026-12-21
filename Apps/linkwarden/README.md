---
site: https://linkwarden.app/
source: https://github.com/linkwarden/linkwarden
keywords: [bookmarks, web archive, read later, links, collaboration, Pocket, Raindrop]
screenshots: [Dashboard, Desktop and phone, Browser extension]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: NEXT_PUBLIC_DISABLE_REGISTRATION
    group: Users
    default: "false"
    description: >-
      Set true to stop new accounts after you made yours.
  - name: NEXT_PUBLIC_CREDENTIALS_ENABLED
    group: Users
    default: "true"
    description: >-
      Set false to only allow sign-in providers.
  - name: DISABLE_NEW_SSO_USERS
    group: Users
    default: "false"
    description: >-
      Set true so sign-in providers can't make new accounts.
  - name: MAX_LINKS_PER_USER
    group: Users
    default: ""
    description: >-
      Most links each user may save.
  - name: ARCHIVE_TAKE_COUNT
    group: Archiving
    default: "5"
    description: >-
      How many links are archived at once.
  - name: BROWSER_TIMEOUT
    group: Archiving
    default: ""
    description: >-
      Seconds to wait for a page before giving up.
  - name: DISABLE_BROWSER
    group: Archiving
    default: "false"
    description: >-
      Set true to stop screenshots and PDFs (saves memory).
  - name: ALLOW_PRIVATE_NETWORK_ACCESS
    group: Archiving
    default: "false"
    description: >-
      Set true to save links to apps on your home network.
  - name: MONOLITH_CUSTOM_OPTIONS
    group: Archiving
    default: ""
    description: >-
      Extra options for the single-file web page copy.
  - name: NEXT_PUBLIC_OLLAMA_ENDPOINT_URL
    group: AI tagging
    default: ""
    description: >-
      Your Ollama address for AI tags, like
      http://192.168.1.20:6844.
  - name: OLLAMA_MODEL
    group: AI tagging
    default: ""
    description: >-
      The Ollama model, like phi3:mini-4k.
  - name: OPENAI_API_KEY
    group: AI tagging
    default: ""
    description: >-
      An OpenAI key, for AI tags with OpenAI.
  - name: OPENAI_MODEL
    group: AI tagging
    default: ""
    description: >-
      The OpenAI model, like gpt-4o-mini.
  - name: ANTHROPIC_API_KEY
    group: AI tagging
    default: ""
    description: >-
      An Anthropic key, for AI tags with Claude.
  - name: ANTHROPIC_MODEL
    group: AI tagging
    default: ""
    description: >-
      The Claude model.
  - name: NEXT_PUBLIC_EMAIL_PROVIDER
    group: Email
    default: "false"
    description: >-
      Set true to sign in and reset passwords by email.
  - name: EMAIL_FROM
    group: Email
    default: ""
    description: >-
      Who the emails come from.
  - name: EMAIL_SERVER
    group: Email
    default: ""
    description: >-
      Your mail server, like smtp://user:pass@smtp.example.com:587.
  - name: BASE_URL
    group: Email
    default: ""
    description: >-
      The address you open Linkwarden at, for links in emails.
  - name: NEXT_PUBLIC_OIDC_ENABLED
    group: Sign-in
    default: "false"
    description: >-
      Set true to sign in with an OpenID Connect server.
  - name: OIDC_CUSTOM_NAME
    group: Sign-in
    default: ""
    description: >-
      The name on the sign-in button.
  - name: OIDC_WELLKNOWN_URL
    group: Sign-in
    default: ""
    description: >-
      Your server's .well-known/openid-configuration address.
  - name: OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The client ID.
  - name: OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      The client secret.
  - name: NEXT_PUBLIC_AUTHENTIK_ENABLED
    group: Sign-in
    default: "false"
    description: >-
      Set true to sign in with Authentik.
  - name: AUTHENTIK_ISSUER
    group: Sign-in
    default: ""
    description: >-
      Your Authentik issuer address.
  - name: AUTHENTIK_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The Authentik client ID.
  - name: AUTHENTIK_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      The Authentik client secret.
  - name: NEXTAUTH_URL
    group: Sign-in
    default: "http://localhost:3000/api/v1/auth"
    description: >-
      Only change it for sign-in providers: your address followed by
      /api/v1/auth.
  - name: MEILI_HOST
    group: Search
    default: ""
    description: >-
      A Meilisearch server for faster search, like
      http://192.168.1.20:6810.
  - name: MEILI_MASTER_KEY
    group: Search
    default: ""
    description: >-
      That Meilisearch server's master key.
  - name: PROXY
    group: Advanced
    default: ""
    description: >-
      A proxy for fetching pages.
---

# Linkwarden

Linkwarden is a bookmark manager that keeps a copy of everything you save: a screenshot, a PDF, a single-file web page and a clean reading view, so links never go dead. Sort them into collections with tags, share collections with others, and search the full text. PostgreSQL is built in, so it is one container with nothing else to set up.

## Features

- Saves a screenshot, PDF, full web page and reader view of each link
- Collections, sub-collections and tags, shared with other users
- Full-text search, highlights and notes
- Browser extensions and mobile apps
- Import from your browser, Pocket, Omnivore and more
- Optional AI tagging with Ollama or cloud models

## How to use

1. Open Linkwarden right away and make your account.
2. Install the browser extension and point it at http://[ZIMAOS-IP-ADDRESS]:7069
3. Save a link and open its preserved copy.

## Before you install

Make your account right after installing; Linkwarden lets anyone who can open it sign up until you set NEXT_PUBLIC_DISABLE_REGISTRATION=true.

Every link is saved with a headless browser, which needs memory (2 GB or more) and disk space in /DATA/AppData/linkwarden/data.

Many settings are listed below; the sign-in providers are only a few of the dozens Linkwarden supports (see upstream's .env.sample).
