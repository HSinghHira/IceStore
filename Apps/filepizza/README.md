---
site: https://file.pizza/
source: https://github.com/kern/filepizza
keywords: [file transfer, p2p, file sharing, send files, WeTransfer]
screenshots: [Home]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: RATE_LIMIT_PROXY_HOPS
    group: Security
    default: ""
    description: >-
      Behind a reverse proxy, the number of proxies that add to
      X-Forwarded-For (1 for one nginx). Without it every visitor
      shares one rate-limit count.
  - name: STUN_SERVER
    group: Connections
    default: "stun:stun.l.google.com:19302"
    description: >-
      The STUN server browsers use to find each other across the
      internet.
  - name: COTURN_ENABLED
    group: Connections
    default: "false"
    description: >-
      true hands out TURN relay credentials, for when you run your
      own coturn server. Needs TURN_HOST and TURN_SECRET too.
  - name: TURN_HOST
    group: Connections
    default: ""
    description: >-
      Address of your TURN server as browsers reach it. Empty uses
      the address FilePizza was opened at.
  - name: TURN_PORT
    group: Connections
    default: "3478"
    description: >-
      Port of your TURN server.
  - name: TURNS_PORT
    group: Connections
    default: "5349"
    description: >-
      Port of your TURN-over-TLS server.
  - name: TURN_TRANSPORT
    group: Connections
    default: ""
    description: >-
      udp or tcp to use only that transport for TURN. Empty offers
      both.
  - name: TURN_SECRET
    group: Connections
    default: ""
    description: >-
      The shared secret of your coturn (static-auth-secret). Without
      a Redis this is the way credentials work.
  - name: TURN_CREDENTIAL_TTL
    group: Connections
    default: "86400"
    description: >-
      How long TURN credentials last, in seconds. A relayed transfer
      still running when they expire is cut off.
  - name: TURN_REALM
    group: Connections
    default: "file.pizza"
    description: >-
      Realm used for TURN credentials.
  - name: REDIS_URL
    group: Storage
    default: ""
    description: >-
      A Redis server for channel data, like redis://192.168.1.20:6379.
      Empty keeps it in memory, which is fine for one install.
---

# FilePizza

FilePizza sends files from one browser straight to another with WebRTC. Your ZimaOS only introduces the two browsers to each other; the files themselves never touch the server and are never stored anywhere.

## Features

- Peer-to-peer transfers in the browser, no size limit set by a server
- Several files at once, received as one zip
- Optional password on a share
- Short links and QR codes, works on phones too
- The sender sees the progress and can stop a transfer

## How to use

1. Open FilePizza and drop in the files you want to send.
2. Copy the link (or show the QR code) to the other person.
3. Keep the tab open until they have downloaded everything.

## Before you install

Nothing needs to be set. FilePizza is at http://[ZIMAOS-IP-ADDRESS]:7113. The sender has to keep the tab open: the files go straight from that browser to the other one, so the transfer stops when it is closed.

On your home network this just works. To share with people outside it, put FilePizza behind a reverse proxy or tunnel with your domain (over https, downloads also stream to disk instead of being held in memory first). This install has no TURN relay, so two people behind very strict networks may not connect; if you run your own coturn, set COTURN_ENABLED, TURN_HOST and TURN_SECRET (Variables tab).
