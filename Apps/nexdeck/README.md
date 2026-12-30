---
site: https://github.com/DerKezorm/nexdeck
source: https://github.com/DerKezorm/nexdeck
screenshots: [Overview, Infrastructure, Kiosk]
keywords: [dashboard, homelab, Homepage, Homarr, Heimdall, monitoring, Docker, Proxmox]
variables:
  - name: NEXDECK_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nexdeck, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXDECK_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXDECK_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXDECK_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nexdeck

nexdeck is a live dashboard for the homelab. Its cards show what Proxmox, Docker, the media and download stack, DNS filters, backups and many more services are doing right now, with actions for administrators, kiosk displays and notifications. It runs in one container with one SQLite database.

## Features

- Live cards for Proxmox, Docker, media and downloads
- Actions for administrators right on the cards
- Users, roles and shared boards
- A history of every outage and restart
- Kiosk displays and notifications
- Import from Homepage or Homarr

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8641 in your browser.
2. Follow the setup and make your account. The first account runs the server.

## Before you install

Make your account right after the install. Until then anyone on your network who opens the page could make it. Back up the data folder. It holds the database and the key nexdeck made for itself on first start. nexdeck reads Docker through its socket to fill the Docker cards. Remove that folder in the app settings if you do not want them. More settings are in the Variables tab; add them in the app settings.
