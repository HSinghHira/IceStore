---
site: https://www.resilio.com/sync/
source: https://github.com/linuxserver/docker-resilio-sync
keywords: [sync, file sync, p2p, bittorrent sync, backup, syncthing, dropbox]
---

# Resilio Sync

Resilio Sync keeps folders the same on your computers, phones and your home server, sending files straight between your devices over the BitTorrent protocol. Share a folder with a key or link, choose read-only or full access, and sync only what you need.

## Features

- Syncs folders straight between your devices
- Apps for Windows, macOS, Linux, Android and iOS
- Share folders with keys or links, read-only or read and write
- Selective sync and encrypted folders
- Works across your home network and the internet

## How to use

1. Open Resilio Sync from the your dashboard and make your username and password.
2. Add a folder under /sync, which is your /DATA storage.
3. Share its key with the Resilio Sync app on your other devices.

## Before you install

Resilio Sync asks you to make a username and password on first visit. Folders under `/DATA` show up under `/sync` in the app. In Preferences, set the listening port to 7642, the port published for sync connections.
