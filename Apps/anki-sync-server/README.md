---
site: https://github.com/chrislongros/anki-sync-server-enhanced
source: https://github.com/chrislongros/anki-sync-server-enhanced
screenshots: [Dashboard]
keywords: [Anki, flashcards, sync server, AnkiWeb, AnkiDroid, spaced repetition, study]
variables:
  - name: SYNC_USER2
    group: Users
    default: ""
    description: >-
      Another user as name:password. Up to SYNC_USER99.
  - name: PASSWORDS_HASHED
    group: Users
    default: ""
    description: >-
      Set to true when the SYNC_USER passwords are pbkdf2 hashes.
---

# Anki Sync Server

Anki Sync Server lets Anki on your computer, phone and AnkiWeb-free devices sync through your own server in place of AnkiWeb. It is built from the official Anki source and adds several users, automatic backups, a web dashboard, metrics and notifications, so your decks and review history stay at home.

## Features

- Sync for Anki desktop, AnkiDroid and AnkiMobile
- Several users, each with their own collection
- Automatic backups with optional S3 upload
- Web dashboard with users, backups, logs and sync activity
- Prometheus metrics and notifications
- Built from the official Anki source

## How to use

1. Before you install, set SYNC_USER1 to a name and password like alice:MyLongPassword.
2. Install and open http://[ZIMAOS-IP-ADDRESS]:8619 to see the dashboard.
3. In Anki open Preferences, Syncing and set the self-hosted sync server to http://[ZIMAOS-IP-ADDRESS]:8620/ in place of AnkiWeb.
4. Sign in with the name and password from SYNC_USER1 and press Sync.

## Before you install

SYNC_USER1 must be filled in before you install, as name:password. Add more people with SYNC_USER2, SYNC_USER3 and so on. Set DASHBOARD_AUTH to a name:password so the dashboard asks for a sign-in. On AnkiDroid also set the media sync address to http://[ZIMAOS-IP-ADDRESS]:8620/msync/ in place of the default. More settings are in the Variables tab; add them in the app settings.
