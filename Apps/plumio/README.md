---
site: https://github.com/albertasaftei/plumio
source: https://github.com/albertasaftei/plumio
screenshots: [Editor with live preview, Themes]
keywords: [notes, markdown, editor, encryption, knowledge base, Obsidian, Notion, writing]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: APP_URL
    group: General
    default: "http://localhost:3000"
    description: >-
      The address you open Plumio at, used in emails, like
      http://[ZIMAOS-IP-ADDRESS]:7933.
  - name: ALLOWED_ORIGINS
    group: General
    default: ""
    description: >-
      Origins that may call the API. Empty allows all. Once set, list
      the web address too, like
      http://[ZIMAOS-IP-ADDRESS]:7933,app://plumio.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server for emails such as password resets.
  - name: SMTP_PORT
    group: Email
    default: ""
    description: >-
      Mail server port.
  - name: SMTP_USER
    group: Email
    default: ""
    description: >-
      Mail server user.
  - name: SMTP_PASS
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: SMTP_FROM
    group: Email
    default: ""
    description: >-
      The From address for emails.
  - name: ALLOW_PRIVATE_SYNC_ENDPOINTS
    group: Sync
    default: "false"
    description: >-
      true allows sync targets on your home network.
  - name: JWT_SECRET
    group: Security
    default: ""
    description: >-
      Signs sign-ins. Made for you when empty.
  - name: ENCRYPTION_KEY
    group: Security
    default: ""
    description: >-
      64 hex characters for document encryption. Made for you when
      empty; never change it once documents are encrypted.
---

# Plumio

Plumio is a self-hosted markdown editor for you or your team. Write with a live preview or plain markdown, organise notes in folders with colours and favourites, and keep separate organisations for home and work. Documents can be encrypted, several users can share an instance, and there are themes from Sepia to Dracula.

## Features

- Markdown editor with live preview, code blocks and math
- Folders, favourites, colours, archive and trash
- Several users and organizations on one instance
- Optional document encryption
- Many themes, plus a desktop app that can connect to your server

## How to use

1. Open Plumio. The first page asks you to create the admin account.
2. Create folders and files from the side bar and start writing.
3. Invite more users and add organizations in the settings.

## Before you install

The first page asks you to create the admin account, so open Plumio right after installing. The secrets that sign sign-ins and encrypt documents are made on the first start and kept in `/DATA/AppData/plumio/data`; back up that folder, because encrypted documents can't be read without the key. To use the Plumio desktop app with this server, you can leave `ALLOWED_ORIGINS` empty (all allowed), or set it to `http://[ZIMAOS-IP-ADDRESS]:7933,app://plumio`.
