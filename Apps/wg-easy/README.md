---
source: https://github.com/wg-easy/wg-easy
keywords: [vpn, wireguard, remote access, privacy]
screenshots: [Clients in light and dark mode]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: DISABLE_VERSION_CHECK
    group: General
    default: "false"
    description: >-
      Set true to stop checking for new releases.
  - name: TRUSTED_PROXIES
    group: General
    default: ""
    description: >-
      Your reverse proxy's IP, when you put wg-easy behind one.
  - name: INIT_ENABLED
    group: Unattended setup
    default: "false"
    description: >-
      Set true to skip the setup page and use the INIT_ settings
      below on the first start.
  - name: INIT_USERNAME
    group: Unattended setup
    default: ""
    description: >-
      Admin user name for the unattended setup.
  - name: INIT_PASSWORD
    group: Unattended setup
    default: ""
    description: >-
      Admin password for the unattended setup.
  - name: INIT_HOST
    group: Unattended setup
    default: ""
    description: >-
      Your public IP or domain.
  - name: INIT_PORT
    group: Unattended setup
    default: ""
    description: >-
      The VPN port. Use 7060.
  - name: INIT_DNS
    group: Unattended setup
    default: ""
    description: >-
      DNS servers for clients, like 1.1.1.1.
---

# wg-easy

wg-easy runs a WireGuard VPN server on your ZimaOS and gives you a web page to manage it. Add a client for each phone or laptop, scan its QR code with the WireGuard app, and reach your home network from anywhere. It shows who is connected and how much data they use.

## Features

- Add, rename, turn off and delete VPN clients
- QR codes and config files for the WireGuard apps
- Live list of connected clients and their traffic
- Expiry dates and one-time links for clients
- Sign-in with a password and optional two-factor codes

## How to use

1. Open wg-easy and make your admin account.
2. In the setup, enter your public IP or domain as the host and 7060 as the port.
3. Forward UDP port 7060 on your router to your ZimaOS.
4. Add a client and scan its QR code with the WireGuard app.

## Before you install

Make your admin account on the first visit, right after installing.

In the setup, use port 7060: the app publishes the VPN on UDP 7060, not WireGuard's usual 51820. Forward UDP 7060 on your router to your ZimaOS, and use your public IP or a domain (a dynamic DNS name works) as the host.

IPv6 is off because the default Docker network on ZimaOS has none.
