---
site: https://docs.codex.so
source: https://github.com/codex-team/codex.docs
screenshots: [A docs page]
keywords: [documentation, wiki, docs, knowledge base, Editor.js, GitBook, BookStack, notes]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: DOCS_TITLE
    group: General
    default: "CodeX Docs"
    description: >-
      Site title in the header.
  - name: DOCS_DESCRIPTION
    group: General
    default: ""
    description: >-
      Site description.
  - name: DOCS_START_PAGE
    group: General
    default: ""
    description: >-
      The page shown first, such as my-first-page.
---

# CodeX Docs

CodeX Docs is a light documentation site for a project, a team or your home lab. Pages are written in the Editor.js block editor with headings, lists, code, tables, images and embeds, and sit in a tree in the sidebar with search. Anyone with the address can read; one admin password lets you write. Pages are kept in a local database, so it runs as one small container.

## Features

- Editor.js block editor: headings, lists, code, tables, images, embeds
- Nested pages in a sidebar tree
- Search across pages
- Read for everyone, write with the admin password
- Custom title, start page and menu in docs-config.yaml
- Uploads kept in the app folder

## How to use

1. Open CodeX Docs and go to /auth.
2. Sign in with the password from the app log.
3. Click Add page and start writing.

## Before you install

Sign in at `/auth` with the **password from the CREDENTIALS box in the app log** (made on the first start; set `AUTH_PASSWORD` to pick your own). Everyone who can open the address can read the pages. The menu, title and start page can also be set in `/DATA/AppData/codex-docs/data/docs-config.yaml`; restart the app after a change.
