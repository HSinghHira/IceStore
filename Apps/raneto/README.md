---
site: https://raneto.com
source: https://github.com/ryanlelek/Raneto
screenshots: [Home, Page]
keywords: [knowledge base, wiki, markdown, documentation, notes, flat file, Confluence, BookStack]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: RANETO_ADMIN_USER
    group: Account
    default: "admin"
    description: >-
      The user name for editing.
  - name: RANETO_ADMIN_PASSWORD
    group: Account
    default: ""
    description: >-
      Your own password for editing. Empty means the one made at install,
      shown in the log.
  - name: SESSION_COOKIE_SECURE
    group: Web
    default: "false"
    description: >-
      true marks the sign-in cookie secure and upgrades requests to https.
      Only use it behind HTTPS.
---

# Raneto

Raneto is a simple knowledge base built from Markdown files. Organize pages in categories, search everything, and edit, add or delete pages right in the browser. There is no database: your pages are plain files you can also edit yourself.

## Features

- Pages are plain Markdown files
- Categories, sorting and a custom home page
- Full-text search
- Edit, add and delete pages in the browser
- Sign-in for editing, optionally for reading too
- Code highlighting and GitHub-flavored Markdown

## How to use

1. Open the app log and find the CREDENTIALS box.
2. Open Raneto and sign in with Login at the top.
3. Open a page and use Actions to edit it, or add a category.

## Before you install

Raneto makes the editor password on the first start. Find it in the CREDENTIALS box in the app log. Your pages are Markdown files in the content folder.
