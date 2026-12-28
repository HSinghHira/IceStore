---
site: https://joplinapp.org/
source: https://github.com/linuxserver/docker-joplin
screenshots: [Notes on desktop and phone]
keywords: [joplin, notes, note taking, markdown, to-do, Evernote, OneNote]
variables:
  - name: CUSTOM_USER
    group: Login
    default: "zima"
    description: >-
      The username for the web desktop.
  - name: PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first start, shown
      in the CREDENTIALS box.
  - name: LC_ALL
    group: Desktop
    default: ""
    description: >-
      The desktop language, like de_DE.UTF-8 or fr_FR.UTF-8.
---

# Joplin

Joplin is a free, open-source app for notes and to-do lists, with notebooks, tags, Markdown and sync. This app runs the desktop version of Joplin on your home server and shows it in a browser tab, so your notes are on any computer or tablet. It works well with Joplin Server for sync.

## Features

- Notes and to-do lists in notebooks
- Markdown editor with a live preview
- Tags, search and attachments
- Sync with Joplin Server, Nextcloud, WebDAV or Dropbox
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8510 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Write notes in Joplin, and set up sync under Tools, Options, Synchronisation.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8510` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
