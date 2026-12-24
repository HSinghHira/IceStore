---
site: https://atomicdata.dev
source: https://github.com/ontola/atomic-server
screenshots: [Drive, Table, Document]
keywords: [headless cms, database, real-time, linked data, documents, tables, knowledge base, Notion, Airtable, Strapi]
services:
  - { name: Web app, path: /, icon: globe }
variables:
  - name: ATOMIC_PUBLIC_MODE
    group: Server
    default: "false"
    description: >-
      Set to true to skip every rights check, so all data can be read by
      anyone who can reach the port. Faster, but nothing is private.
  - name: ATOMIC_WRITE_RATE_LIMIT
    group: Server
    default: "6000"
    description: >-
      How many changes a signed-in person may save per minute.
  - name: ATOMIC_ANONYMOUS_WRITE_RATE_LIMIT
    group: Server
    default: "60"
    description: >-
      How many changes per minute are allowed from people who are not
      signed in.
  - name: ATOMIC_NOTIFY_WEBHOOK
    group: Notifications
    default: ""
    description: >-
      A web address that gets every notification that should be mailed,
      as a JSON POST. Without it, nothing is mailed.
  - name: ATOMIC_NOTIFY_LINK
    group: Notifications
    default: ""
    description: >-
      Link used in mailed notifications, with {subject} for the item,
      like http://192.168.1.20:7451/app/show?subject={subject}.
  - name: ATOMIC_ENABLE_VECTOR_INDEX
    group: Search
    default: "false"
    description: >-
      Set to true to turn on meaning-based (vector) search. It downloads
      an embedding model and uses more CPU on every change.
  - name: OPENROUTER_API_KEY
    group: Search
    default: ""
    description: >-
      OpenRouter API key, to make vector search embeddings there instead
      of on this server. Needs OPENROUTER_EMBEDDING_MODEL too.
  - name: OPENROUTER_EMBEDDING_MODEL
    group: Search
    default: ""
    description: >-
      The OpenRouter embedding model id to use with OPENROUTER_API_KEY.
  - name: RUST_LOG
    group: Logs
    default: "info"
    description: >-
      How much the log shows: error, warn, info, debug or trace.
---

# Atomic Server

Atomic Server is a small, fast server for structured data. It is a headless CMS with a web app for documents, tables, chat and files, a real-time database with full-text search, and an API for your own websites and apps. Everything it stores is linked data with its own address.

## Features

- Documents, tables, folders, chat and file uploads
- Real-time sync between everyone who has a page open
- Full-text search
- Custom classes and properties (your own data models)
- Rights and invites per item
- JSON-AD API with JavaScript and Rust libraries

## How to use

1. Open Atomic Server. The first page sets up your account.
2. Make a new drive, then add documents, tables or folders.
3. Invite other people from an item's share menu.

## Before you install

**You must set `ATOMIC_SERVER_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7451`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7451`. Every item gets an address that starts with it, so set it before the first start. Then open the app and create your account on the first page; the first account is the admin. Keep the secret key it shows somewhere safe, you need it to sign in on another browser. More settings are in the Variables tab and are added in the app settings.
