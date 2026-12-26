---
site: https://www.documize.com/
source: https://github.com/documize/community
screenshots: [Spaces]
keywords: [wiki, knowledge base, documentation, docs, team, Confluence, Notion, intranet]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: DOCUMIZEOFFLINE
    group: Server
    default: ""
    description: >-
      Set to 1 for offline mode: Documize stops contacting documize.com.
---

# Documize

Documize keeps your team's documents in spaces: guides, processes, specs and notes. Write with a rich editor or Markdown, add code, tables, diagrams and attachments, and organize pages with categories and labels. Permissions decide who can read or edit each space, documents can go through approval and versions, and full-text search finds everything. PostgreSQL is inside the app.

## Features

- Spaces with categories, labels and permissions
- Rich text, Markdown, code, tables and diagrams
- Document versions, approvals and feedback
- Full-text search across every space
- Templates and reusable content blocks
- User groups, activity reports and an API

## How to use

1. Open Documize from your dashboard.
2. Fill in the setup page: your site name and the admin account.
3. Click + Space to make your first space, then add a document.

## Before you install

Documize opens on your network right away; there is nothing to set first. On the first visit its setup page asks for your site name and the admin account, so do that straight after installing. PostgreSQL runs inside the app and keeps everything in the data folder.
