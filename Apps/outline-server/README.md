---
site: https://getoutline.org
source: https://github.com/OutlineFoundation/outline-server
keywords: [VPN, Shadowsocks, proxy, censorship, privacy, Jigsaw, WireGuard]
variables:
  - name: SB_DEFAULT_SERVER_NAME
    group: Server
    default: ""
    description: >-
      Server name shown in Outline Manager.
  - name: SB_METRICS_URL
    group: Privacy
    default: ""
    description: >-
      Where opt-in usage metrics go. Blank uses Outline's default; metrics stay
      off unless you turn them on in Outline Manager.
---

# Outline Server

Outline Server is the server half of Outline, the VPN made by Jigsaw to give people safe access to the open internet. It runs Shadowsocks, which is hard to detect and block, and you manage it from the Outline Manager desktop app. Create an access key for each person, share it as a link, set data limits, and they connect with the free Outline Client on Windows, macOS, Linux, Android or iOS.

## Features

- Shadowsocks proxy that is hard to detect and block
- One access key per person, shared as a link
- Data limits per key or for everyone
- Managed from the Outline Manager desktop app
- Free clients for every major platform
- Optional anonymous usage metrics, off by default

## How to use

1. Forward TCP port 8467 and TCP and UDP port 8468 on your router to your ZimaOS.
2. Copy the apiUrl line from the app's log.
3. In Outline Manager choose Set up Outline anywhere, paste the line and create access keys.

## Before you install

Outline needs ports 8467 (TCP) and 8468 (TCP and UDP) forwarded from your router to ZimaOS, so people outside your home can connect. The line to paste into Outline Manager is printed in the app's log on every start. It starts with apiUrl. SB_PUBLIC_IP blank looks up your public IP address. Set it to your domain if your IP address changes.
