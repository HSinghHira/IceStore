---
name: OpenCut
source: https://github.com/OpenCut-app/opencut-classic
site: https://opencut.app
keywords: [video editor, video editing, editing, CapCut]
services:
  - { name: Editor (https), path: /projects, icon: monitor }
  - { name: Plain http (for reverse proxies), path: /, icon: server, port: 7300 }
variables:
  - name: FREESOUND_CLIENT_ID
    group: Sound search
    default: ""
    description: >-
      The client ID of a Freesound API key, from freesound.org/apiv2/apply.
      Set it with FREESOUND_API_KEY to search sound effects in the editor.
  - name: FREESOUND_API_KEY
    group: Sound search
    default: ""
    description: >-
      The API key (client secret) of that Freesound key. Leave both out to
      keep sound search off.
  - name: HTTPS_PORT
    group: Server
    default: "7259"
    description: >-
      The port browsers are sent to when they open the plain http port. Change
      it only if you changed the https port in the app settings.
  - name: OPENCUT_HTTPS_REDIRECT
    group: Server
    default: "true"
    description: >-
      Set to false so the plain http port (7300) never sends browsers to
      https, for example behind a reverse proxy that doesn't send
      X-Forwarded-Proto.
---

# OpenCut

OpenCut is a free, open-source video editor, an alternative to CapCut. Editing happens in your browser: your videos and projects stay on your device and are never uploaded. This is OpenCut classic (the version upstream says to use today), built here from upstream's source with PostgreSQL, Redis and serverless-redis-http inside one container, and served over https so the editor works from any device on your network.

## Features

- Timeline with several video, audio and text tracks
- Cut, split, trim, speed changes and keyframes
- Text, stickers, effects and transitions
- Captions made in the browser (speech to text)
- Live preview and export to MP4 or WebM
- Projects and media kept in your browser, no account needed
- Optional sound effect search (Freesound)

## How to use

1. Open `https://[ZIMAOS-IP-ADDRESS]:7259` and accept the browser's certificate warning.
2. Click Projects, then New project.
3. Drop your videos, pictures and music into the media panel.
4. Drag them onto the timeline, edit, then click Export.

## Before you install

**Open OpenCut with https on port 7259, like `https://192.168.1.20:7259`.** Browsers only let the editor keep media and encode video on https pages (or on localhost), so the app makes its own self-signed certificate on first start. Your browser warns about it once: click Advanced, then Proceed. Opening the plain http port (7300) by your ZimaOS IP sends you to https. Behind a reverse proxy or tunnel with your own domain and a real certificate, point it at port 7300 and open your domain. To use your own certificate on 7259 instead, put `cert.pem` and `key.pem` in `/DATA/AppData/opencut/data/state/tls/` and restart.

Projects and media live in the browser you edited them in, not on the server, so another computer or browser starts empty, and clearing the browser's site data deletes them. Use a recent Chrome or Edge on a computer; other browsers may not export video. Nothing to sign in to: the logs show the address in the box marked CREDENTIALS on every start. The first start takes about a minute. Sound effect search needs a free Freesound API key; it and the other settings are in the Variables tab.

This is upstream's last commit that builds (d6622dc); the newer commits in the archived repo fail upstream's own build. The OpenCut rewrite at github.com/OpenCut-app/OpenCut is not ready to self-host yet.
