---
source: https://github.com/rleeon/hoard
keywords: [game saves, backup, sync, gaming, Ludusavi, save files, PC games, versioning]
variables:
  - name: HOARD__LOGGING__LEVEL
    group: Logs
    default: "info"
    description: >-
      error, warn, info, debug or trace.
---

# Hoard

Hoard backs up and syncs game saves between your gaming PCs. Its desktop app watches the save folders, sends each new save to this server and keeps every version, so you can go back to yesterday's run, and puts the newest save on whichever PC you play on next. The web panel shows your games, saves, devices and accounts.

## Features

- Backs up game saves from your PCs
- Keeps every version
- Syncs the newest save to your other PCs
- Web panel for games and devices
- Accounts and device tokens
- Works with the Hoard desktop app

## How to use

1. Open the app log and find the CREDENTIALS box.
2. Open http://[ZIMAOS-IP-ADDRESS]:8752/panel and sign in as admin.
3. Install the Hoard desktop app on your PC and connect it to this server.

## Before you install

The admin password is made on the first start. It is in the CREDENTIALS box in the app log. More settings are in the Variables tab; add them in the app settings.
