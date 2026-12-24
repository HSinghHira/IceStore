---
site: https://peergos.org
source: https://github.com/Peergos/Peergos
screenshots: [Drive]
keywords: [encrypted storage, file sharing, cloud storage, end-to-end encryption, ipfs, privacy, Dropbox, Google Drive, Nextcloud]
services:
  - { name: Web interface, path: /, icon: globe }
---

# Peergos

Peergos is a private place for your files, photos and social posts. Everything is encrypted in your browser or desktop app before it reaches the server, so the server, and anyone who gets into it, can't read your files, folder names or who you share with. It runs on IPFS, so you can log in to your account from any Peergos server.

## Features

- End-to-end encrypted files and folders, with sharing by link
- Photo gallery, PDF viewer, text editor, calendar and task lists
- Follow friends and share files or posts with them
- Log in to your account from any Peergos server or the desktop app
- Quotas and sign-up tokens for the people you invite
- Built on IPFS; works behind NAT

## How to use

1. Open the app's logs and find the sign-up link with a token (it starts with http://localhost:8000/?signup=true).
2. Open that link with your ZimaOS address and port 7566 instead of localhost:8000, and make your account.
3. Log in from the Peergos desktop app with the server address http://[ZIMAOS-IP-ADDRESS]:7566, or put Peergos behind HTTPS to use it in a browser from other devices.

## Before you install

**Sign-up needs a token.** On every start Peergos prints a sign-up link with a new token in the app's logs; it starts with `http://localhost:8000/?signup=true&token=`. Open it with your ZimaOS address instead, like `http://192.168.1.20:7566/?signup=true&token=...`, and make your account. The first start syncs with the Peergos network and can take several minutes. Browsers only run the full Peergos web app on HTTPS or localhost pages, so from other devices log in with the Peergos desktop app and the server address `http://[ZIMAOS-IP-ADDRESS]:7566`, or put it behind a reverse proxy with your domain and a wildcard HTTPS certificate (then add `-public-domain` and `-public-server true` to the config in the data folder). More users get tokens with `docker exec peergos /opt/peergos/docker-entrypoint.sh quota token create`.
