---
site: https://sync-in.com
source: https://github.com/Sync-in/server
screenshots: [Files and sharing, List and grid views]
keywords: [file sharing, cloud storage, sync, WebDAV, collaboration, Nextcloud, Dropbox, Google Drive]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: SYNCIN_SERVER_PUBLICURL
    group: Server
    default: ""
    description: >-
      The address people use, like http://192.168.1.20:7786. Needed for links in emails and for document editors.
  - name: SYNCIN_MAIL_HOST
    group: Email
    default: ""
    description: >-
      SMTP server for notification emails.
  - name: SYNCIN_MAIL_PORT
    group: Email
    default: "25"
    description: >-
      SMTP port.
  - name: SYNCIN_MAIL_SENDER
    group: Email
    default: "Sync-in<notification@sync-in.com>"
    description: >-
      Sender of the emails.
  - name: SYNCIN_MAIL_AUTH_USER
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: SYNCIN_MAIL_AUTH_PASS
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: SYNCIN_MAIL_SECURE
    group: Email
    default: "false"
    description: >-
      true for TLS from the start (port 465).
  - name: SYNCIN_LOGGER_LEVEL
    group: Server
    default: "info"
    description: >-
      Log level, from trace to fatal.
  - name: FORCE_PERMISSIONS
    group: Server
    default: "false"
    description: >-
      Set to true once to fix the owner of every file in the data folder.
---

# Sync-in

Sync-in is a file cloud you run yourself. Keep files in personal and shared spaces, share links with passwords and end dates, sync with the desktop app or WebDAV, and search inside documents. MariaDB runs inside the app.

## Features

- Personal and shared spaces with fine-grained rights
- Share links with passwords, limits and end dates
- Desktop sync app and WebDAV
- Full-text search, comments and activity
- Local accounts, LDAP, OIDC and two-step sign-in

## How to use

1. Install the app and wait about a minute.
2. Open the app log and find the CREDENTIALS box with the admin password.
3. Sign in as admin and add your users and spaces.

## Before you install

The first sign-in is **admin** with a password made for your install. Find it in the app log in the box called CREDENTIALS. MariaDB runs inside the app.
