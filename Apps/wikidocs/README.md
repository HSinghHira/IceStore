---
source: https://github.com/Zavy86/WikiDocs
keywords: [wiki, markdown, documentation, notes, flat-file]
screenshots: [Home page, Markdown editor]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SECRET
    group: Advanced
    default: "(made for you)"
    description: >-
      Key that signs sign-ins and hashes passwords. Blank
      means one is made and kept. Never change it later.
  - name: SECRET_FILE
    group: Advanced
    default: ""
    description: >-
      Path of a file with the secret instead. Wins over
      SECRET.
---

# Wiki|Docs

Wiki|Docs is a simple wiki that keeps every page as a plain Markdown file in folders, with no database. Write pages in a Markdown editor with a toolbar, nest them in namespaces, attach files, pin important pages, see older versions and restore them, and print or export pages. Accounts and roles decide who can read and edit.

## Features

- Pages as plain Markdown files, no database
- Editor with toolbar and live preview
- Attachments, versions and trash
- Pinned pages and full-text search
- Accounts with roles
- Public or private wiki

## How to use

1. Open the app and follow the setup page to make the administrator.
2. Add pages with the + button.
3. Edit any page with the pencil button.

## Before you install

Open the app soon after installing: the first visitor makes the administrator account.
