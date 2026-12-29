---
site: https://audiosilo.app
source: https://github.com/linuxserver/docker-audiosilo
screenshots: [Home, Dark mode, Series]
keywords: [audiosilo, audiobooks, audiobook server, podcasts, audible, audiobookshelf]
---

# AudioSilo

AudioSilo is a self-hosted audiobook server. Point it at your audiobook folders and listen in the built-in web player or the AudioSilo apps for iOS and Android, with your progress kept in step.

## Features

- Web player for your audiobooks
- iOS and Android apps
- Listening progress kept across devices
- Chapters and playback speed
- Several users

## How to use

1. Open the app's logs right after the first start and copy the admin password and the pairing code.
2. Open https://[ZIMAOS-IP-ADDRESS]:7991/admin, accept the certificate warning and sign in as admin.
3. Add /audiobooks as a library. Your audiobooks go in /DATA/Media/Audiobooks.
4. The web player is at /web, and the phone apps pair on the / page.

## Before you install

The admin password is printed in the app's logs only once, on first start, so copy it straight away. Open https, not http, and accept the browser's warning about the self-signed certificate. Put your audiobooks in /DATA/Media/Audiobooks.
