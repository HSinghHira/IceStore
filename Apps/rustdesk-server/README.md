---
site: https://rustdesk.com
source: https://github.com/rustdesk/rustdesk-server
keywords: [remote desktop, remote access, relay server, TeamViewer, AnyDesk]
services:
  - { name: ID server (type in the RustDesk app), path: /, icon: server }
variables:
  - name: KEY_PUB
    group: Keys
    default: ""
    description: >-
      Your own public key, to reuse the key of an older server. Only used
      when the data folder has no key yet; set KEY_PRIV with it.
  - name: KEY_PRIV
    group: Keys
    default: ""
    description: >-
      Your own private key, to go with KEY_PUB.
---

# RustDesk Server

RustDesk Server is the ID server (hbbs) and relay server (hbbr) for the RustDesk remote desktop apps. Point your RustDesk apps at your ZimaOS and your remote sessions go through your own server instead of the public ones. Both run in one container.

This app has no web page. You set it up in the RustDesk apps on your computers and phones.

## Features

- Your own ID server: devices find each other through your ZimaOS
- Your own relay for when two devices can't connect directly
- Only apps with your server's key can use it (`ENCRYPTED_ONLY`)
- Works with the RustDesk apps for Windows, macOS, Linux, Android and iOS

## How to use

1. Set `RELAY` to `[ZIMAOS-IP-ADDRESS]:7159` with your ZimaOS IP before you install.
2. Open the Files app and copy the text in `/DATA/AppData/rustdesk-server/data/id_ed25519.pub` (the key).
3. In each RustDesk app open **Settings → Network → ID/Relay server**, set **ID server** to `[ZIMAOS-IP-ADDRESS]:7158` and **Key** to that text.
4. Connect to another device by its RustDesk ID as usual.

## Before you install

**You must set `RELAY` first.** It starts as `[ZIMAOS-IP-ADDRESS]:7159`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `192.168.1.20:7159`. The ports are 7157 to 7161 in a row because RustDesk works out the other ports from the ID server port (7158): leave **Relay server** empty in the apps. For use outside your home, forward TCP 7157–7161 and UDP 7158 on your router and use your public address in `RELAY` and in the apps. The server's key is made on first start; back up the data folder, because a new key means setting up every app again.
