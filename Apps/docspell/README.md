---
site: https://docspell.org
source: https://github.com/eikek/docspell
keywords: [documents, paperless, OCR, scanner, PDF, archive, DMS, Paperless-ngx]
screenshots: [Dashboard, Documents with suggested tags]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: DOCSPELL_SIGNUP_MODE
    group: Accounts
    default: "open"
    description: >-
      open lets anyone sign up, invite needs an invitation key, closed turns sign-up off.
  - name: DOCSPELL_INVITE_PASSWORD
    group: Accounts
    default: ""
    description: >-
      Password to make invitation keys when the mode is invite.
---

# Docspell

Docspell is a personal document organizer. Drop in scans and PDFs; it reads the text (OCR), finds dates, correspondents and other details, and suggests tags and folders so filing takes a click. Everything is searchable with full-text search. PostgreSQL, the web server and the job executor with OCR all run in this one app.

## Features

- OCR for scans and photos, PDF/A conversion
- Suggests correspondents, dates, tags and folders
- Full-text search over all documents
- Shared collectives for a family or team
- Upload from the browser, email, phone app or a watched folder
- Share links, notifications and a REST API

## How to use

1. Open Docspell and sign up. Use the same name for collective and user.
2. Upload a few scans and let Docspell read them.
3. Accept or change the suggested tags and correspondents.

## Before you install

Open Docspell and sign up: use the same name for the collective and the user. Office files (Word, Excel) are not converted in this version; PDFs, images and text work.
