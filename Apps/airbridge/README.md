---
name: AirBridge
site: https://github.com/ursishant/airbridge
source: https://github.com/ursishant/airbridge
screenshots: [Shared files, Room chat, Room overview, Room PIN and settings]
keywords: [file transfer, file sharing, clipboard sync, local network, AirDrop, LocalSend, PairDrop, Snapdrop]
services:
  - { name: AirBridge, path: /, icon: globe }
variables:
  - name: DISABLE_HTTPS
    group: Network
    default: ""
    description: >-
      Set to 1 to turn off the self-signed HTTPS address on port 7449, for
      example when a reverse proxy adds HTTPS for you.
  - name: AIRBRIDGE_TRUST_PROXY
    group: Network
    default: ""
    description: >-
      Set to 1 when you open AirBridge through a reverse proxy (Nginx Proxy
      Manager, Caddy, Traefik), so it sees each device's real address.
  - name: PORT
    group: Network
    default: "7448"
    description: >-
      The http port. AirBridge uses your ZimaOS network directly, so this is
      the port you open. Change it only if 7448 is taken, and use the new
      number in the address.
  - name: HTTPS_PORT
    group: Network
    default: "7449"
    description: >-
      The https port (self-signed certificate). Change it only if 7449 is
      taken.
  - name: DISABLE_MDNS
    group: Network
    default: "1"
    description: >-
      AirBridge can announce itself on the network as <ZimaOS name>.local.
      It is off (1) because ZimaOS already answers for that name; set 0 to
      turn it on.
  - name: AIRBRIDGE_MAX_BATCH_ZIP_PATHS
    group: Files
    default: ""
    description: >-
      The most files one "download as ZIP" can hold. Blank uses AirBridge's
      own limit.
---

# AirBridge

An open-source AirDrop alternative for every device on your network. AirBridge runs on your ZimaOS box, and phones, tablets and computers open it in the browser to send files and whole folders, share the clipboard and chat. Nothing is installed on the other devices and nothing leaves your network.

## Features

- Send files and whole folders, 10 GB and more, between Windows, macOS, Linux, Android and iPhone at your network's full speed
- Shared clipboard for text, links and images, with history and search
- Room chat and private messages between devices
- Optional 4-digit room PIN, host approval list and expiring, PIN-protected share links
- Optional end-to-end encryption in the browser (AES-256-GCM, over HTTPS)
- Previews for pictures, video, audio, PDFs and code
- Light and dark mode, 8 languages including Arabic

## How to use

1. Open AirBridge from your dashboard, or go to `http://[ZIMAOS-IP-ADDRESS]:7448` on any device on the same network.
2. On a phone, scan the QR code on the page, or type the same address.
3. Drop files or folders on the page. Every device in the room sees them, and they are saved in `/DATA/AppData/airbridge/data/uploads`.
4. Paste text or a picture in the clipboard box to send it to every device.
5. For the phone clipboard, end-to-end encryption and installing AirBridge as an app, open `https://[ZIMAOS-IP-ADDRESS]:7449` and accept the certificate warning once.

## Before you install

There is nothing to set first. AirBridge has no login: anyone on your network can open it, so set a room PIN in the page if other people share your Wi-Fi, and don't open its ports to the internet. It uses your ZimaOS network directly (host network) on ports 7448 (http) and 7449 (https with a self-signed certificate), because it only accepts browsers that use one of the machine's own addresses. The room admin controls (renaming the room, kicking devices) are meant for the computer AirBridge runs on, so on ZimaOS most people just use the room as it is. More settings are in the Variables tab and are added in the app settings.
