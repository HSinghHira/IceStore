---
site: https://www.onlyoffice.com/
source: https://github.com/ONLYOFFICE/DocumentServer
keywords: [office, documents, spreadsheets, presentations, word, excel, powerpoint, Microsoft Office, Google Docs]
screenshots: [Docs, sheets, slides and PDFs, Editors]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: JWT_SECRET
    group: Security
    default: ""
    description: >-
      Empty uses the one made on first start (shown in the logs).
  - name: JWT_ENABLED
    group: Security
    default: "true"
    description: >-
      Keep true. Turning it off lets anyone use your server.
  - name: JWT_HEADER
    group: Security
    default: "Authorization"
    description: >-
      The header the token is sent in.
  - name: ALLOW_PRIVATE_IP_ADDRESS
    group: Network
    default: "false"
    description: >-
      Set true when Nextcloud or your other app is on your home
      network (192.168.x.x).
  - name: ALLOW_META_IP_ADDRESS
    group: Network
    default: "false"
    description: >-
      Allow cloud metadata addresses. Keep false.
  - name: USE_UNAUTHORIZED_STORAGE
    group: Network
    default: "false"
    description: >-
      Set true if your app uses a self-signed https certificate.
  - name: WOPI_ENABLED
    group: Integrations
    default: "false"
    description: >-
      Set true for WOPI integrations.
  - name: PLUGINS_ENABLED
    group: Editors
    default: "true"
    description: >-
      Set false to hide the editor plugins.
---

# ONLYOFFICE Docs

ONLYOFFICE Docs is an online office suite: documents, spreadsheets, presentations, PDFs and forms, with real-time co-editing and full Microsoft Office compatibility. Connect it to Nextcloud, Seafile, ownCloud, Moodle and other apps so their files open in ONLYOFFICE editors right in the browser.

## Features

- Documents, spreadsheets, presentations, PDF editor and forms
- Full compatibility with DOCX, XLSX and PPTX
- Real-time co-editing, comments, track changes and version history
- Works inside Nextcloud, Seafile, ownCloud, Moodle and more
- A JWT secret kept for each install, shown in the logs

## How to use

1. Open the app's logs and copy the JWT secret from the box marked CREDENTIALS.
2. In Nextcloud, install the ONLYOFFICE app and set its server to http://[ZIMAOS-IP-ADDRESS]:7084
3. Paste the JWT secret into the same settings page and save.

## Before you install

ONLYOFFICE Docs is the editing server only. You use it from Nextcloud, Seafile, ownCloud or another app that has an ONLYOFFICE connector.

The JWT secret is made once per install and printed in the app's logs (box marked CREDENTIALS); every connected app needs it.

When your file app is on your home network, add ALLOW_PRIVATE_IP_ADDRESS=true in the app settings, or ONLYOFFICE refuses to download files from it.

It needs about 2 GB of memory and takes a few minutes to start.
