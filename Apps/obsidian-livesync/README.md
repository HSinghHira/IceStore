---
site: https://github.com/vrtmrz/obsidian-livesync
source: https://github.com/vrtmrz/obsidian-livesync
screenshots: [LiveSync plugin: remote database settings]
keywords: [Obsidian, sync, notes, CouchDB, LiveSync, markdown, Obsidian Sync, self-hosted]
services:
  - { name: Admin page, path: /_utils/, icon: server }
---

# Obsidian LiveSync

Self-hosted LiveSync is a community plugin that keeps your Obsidian vaults in sync across your computers and phones through your own server, with optional end-to-end encryption. This app is that server: Apache CouchDB, set up the way the plugin needs it (sign-in on, CORS for the Obsidian apps, large notes allowed), with its own admin password.

## Features

- Live sync of Obsidian notes between desktop and mobile
- Your notes stay on your ZimaOS
- End-to-end encryption with a passphrase only you know
- CouchDB settings for LiveSync written on the first start
- CouchDB admin page (Fauxton) to look at the databases

## How to use

1. Open the app logs and find the box marked CREDENTIALS.
2. In Obsidian, install the Self-hosted LiveSync community plugin and open its setup.
3. Choose manual setup with CouchDB. Server URI is http://[ZIMAOS-IP-ADDRESS]:7918, with the user and password from the logs, and a database name such as obsidiannotes.
4. Run the plugin's check, let it fix what it offers, then turn on LiveSync. Set up your other devices the same way, or with a Setup URI from the first one.

## Before you install

This is the server only: you sync from the Self-hosted LiveSync plugin inside Obsidian. The admin user is `admin` and its password is made on the first start and shown in the app logs, in the box marked CREDENTIALS; set `COUCHDB_PASSWORD` to use your own (it is applied again on every start). Desktop Obsidian can sync over plain http at `http://[ZIMAOS-IP-ADDRESS]:7918`. Obsidian on iPhone and Android only syncs over HTTPS with a valid certificate, so for phones point a reverse proxy or a tunnel with your own domain at this port. The CouchDB settings are in `/DATA/AppData/obsidian-livesync/config/10-livesync.ini`; edit them there and restart.
