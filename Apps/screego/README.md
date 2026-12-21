---
site: https://screego.net/
source: https://github.com/screego/server
keywords: [screen sharing, screen share, webrtc, remote]
services:
  - { name: Web App, path: /, icon: monitor }
variables:
  - name: SCREEGO_TRUST_PROXY_HEADERS
    group: Server
    default: "false"
    description: >-
      Set to true when Screego is behind a reverse proxy, so it sees each
      visitor's real address.
  - name: SCREEGO_CORS_ALLOWED_ORIGINS
    group: Server
    default: ""
    description: >-
      Other web addresses allowed to use Screego, comma separated. Leave it
      empty when people open Screego on its own address.
  - name: SCREEGO_SESSION_TIMEOUT_SECONDS
    group: Sign-in
    default: "0"
    description: >-
      Sign people out after this many seconds. 0 keeps them signed in until
      the browser closes.
  - name: SCREEGO_CLOSE_ROOM_WHEN_OWNER_LEAVES
    group: Rooms
    default: "true"
    description: >-
      Close a room when the person who made it leaves.
  - name: SCREEGO_TURN_DENY_PEERS
    group: Relay
    default: "0.0.0.0/8,127.0.0.1/8,::/128,::1/128,fe80::/10"
    description: >-
      Addresses the relay never connects to, comma separated, so it can't
      be used to reach this machine.
  - name: SCREEGO_PROMETHEUS
    group: Server
    default: "false"
    description: >-
      Set to true to show Prometheus metrics at /metrics (signed-in only).
  - name: SCREEGO_LOG_LEVEL
    group: Server
    default: "info"
    description: >-
      How much goes in the log: debug, info, warn or error.
---

# Screego

Screego shares your screen with others straight from the browser, in good quality and with little delay, so you can show code or a design to your team without a full video call app. Make a room, send the link, and everyone in it can share and watch. It uses WebRTC, so the picture goes straight between browsers, with a built-in TURN relay for networks that block that.

## Features

- Several people can share their screens in one room
- Peer to peer, with a built-in TURN relay when needed
- Sign-in for the relay or for everything, or none
- No app to install for viewers

## How to use

1. Set `SCREEGO_EXTERNAL_IP` to this ZimaOS IP before you install.
2. Point an https reverse proxy at `http://[ZIMAOS-IP-ADDRESS]:7162` and open its address.
3. Sign in as `admin` with the password from the app log (CREDENTIALS).
4. Make a room, press **Share** and send the room link to the others.

## Before you install

**Set `SCREEGO_EXTERNAL_IP` first.** Replace `[ZIMAOS-IP-ADDRESS]` with the IP address of this ZimaOS (like `192.168.1.20`), or your public IP for viewers outside your home. Until then the relay only works on this machine and the log says so.

**Screen sharing needs https.** Browsers only allow it over https or on localhost. Point a reverse proxy (such as Nginx Proxy Manager or a Cloudflare tunnel) with your own domain at `http://[ZIMAOS-IP-ADDRESS]:7162`, and set `SCREEGO_TRUST_PROXY_HEADERS=true`.

**Ports.** The TURN relay uses TCP and UDP `7163` and UDP `7164`-`7173`, published as the same numbers. Open them in your router for viewers outside your home.

The admin password is in the **CREDENTIALS** box in the app logs. Logins are in `users` in `/DATA/AppData/screego/data` (open it with the Files app); add a person with a line made by `screego hash --name NAME --pass PASSWORD`, run in the app's terminal. More optional settings are in the Variables tab; add them in the app settings.
