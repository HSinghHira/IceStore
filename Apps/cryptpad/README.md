---
site: https://cryptpad.org/
source: https://github.com/cryptpad/cryptpad
screenshots: [CryptDrive, Apps]
keywords: [office suite, documents, spreadsheets, kanban, whiteboard, forms, encryption, collaboration, Google Docs, Microsoft 365]
services:
  - { name: CryptPad, path: /, icon: globe }
variables:
  - name: CPAD_SANDBOX_DOMAIN
    group: Server
    default: ""
    description: >-
      The second address the editors load from. Empty uses CPAD_MAIN_DOMAIN with port 7608. Set it when you use two https domains, like https://sandbox.example.com.
  - name: CPAD_INSTALL_OFFICE
    group: Features
    default: ""
    description: >-
      Set to yes to download the office editors (Spreadsheet, Document, Presentation) on start. Setting it means you accept the Euro-Office license.
---

# CryptPad

CryptPad is a collaboration suite where everything is encrypted in your browser before it reaches the server. Write rich text and code, plan with kanban boards, draw on whiteboards, collect answers with forms, share files in CryptDrive and work on the same document together in real time. The server never sees your content.

## Features

- Rich text, code and Markdown, slides, kanban, whiteboard and forms
- Spreadsheets, documents and presentations (optional office add-on)
- CryptDrive for files and folders, teams and shared folders
- Real-time editing with others, comments and history
- End-to-end encryption, guests can work without an account

## How to use

1. Set `CPAD_MAIN_DOMAIN` to `http://[ZIMAOS-IP-ADDRESS]:7607` with your ZimaOS IP before you install.
2. Open the link from the app's logs to make the first admin account.
3. Open CryptPad from your dashboard and click New to start a document.

## Before you install

**You must set `CPAD_MAIN_DOMAIN` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7607`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7607`. CryptPad loads its editors from a second address to keep them apart from your keys; that is the same address on port 7608 (`CPAD_SANDBOX_DOMAIN`, worked out for you).

The first start takes a few minutes while CryptPad builds its pages. The log then shows a link with `/install/` in it: open it to make the first admin account. Upstream recommends https for real use; to use your own domains, point a reverse proxy at ports 7607 and 7608 and set `CPAD_MAIN_DOMAIN` and `CPAD_SANDBOX_DOMAIN` to the two https addresses. Settings like upload size and admins live in `config/config.js` in the app folder (open it with the Files app). The office editors (Spreadsheet, Document, Presentation) are optional: set `CPAD_INSTALL_OFFICE=yes` in the app settings, which accepts their license. More settings are in the Variables tab; add them in the app settings.
