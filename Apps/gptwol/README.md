---
source: https://github.com/Misterbabou/gptwol
screenshots: [Computers, Dark theme]
keywords: [Wake on LAN, WOL, sleep on LAN, network, power on, remote wake, UpSnap]
variables:
  - name: PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The sign-in password. Made on first start when empty.
  - name: PING_TIMEOUT
    group: Network
    default: "300"
    description: >-
      How long to wait for a ping, in milliseconds.
  - name: OIDC_ENABLED
    group: Single sign-on
    default: "false"
    description: >-
      Set to true to sign in with OpenID Connect.
  - name: OIDC_ISSUER
    group: Single sign-on
    default: ""
    description: >-
      Your OpenID Connect provider address.
  - name: OIDC_CLIENT_ID
    group: Single sign-on
    default: ""
    description: >-
      The client ID from your provider.
  - name: OIDC_CLIENT_SECRET
    group: Single sign-on
    default: ""
    description: >-
      The client secret from your provider.
  - name: OIDC_REDIRECT_URI
    group: Single sign-on
    default: ""
    description: >-
      The callback address registered at your provider.
---

# GPTWOL

GPTWOL is a simple Wake on LAN and Sleep on LAN web page. Add your computers by name, MAC and IP address, see which are online, wake them with one click, put them to sleep with the Sleep on LAN helper, and schedule wake-ups with cron.

## Features

- Wake on LAN with one click
- Sleep on LAN with the small helper on the computer
- Shows which computers are online
- Scheduled wake-ups
- Light and dark themes, works on phones
- Optional single sign-on with OpenID Connect

## How to use

1. Open the app log and find the CREDENTIALS box with the password.
2. Open http://[ZIMAOS-IP-ADDRESS]:8696 and sign in as admin.
3. Add a computer with its name, MAC address and IP address, then press Wake.

## Before you install

GPTWOL uses the host network so it can send wake-up packets to your computers. The password is made on the first start. It is in the CREDENTIALS box in the app log. More settings are in the Variables tab; add them in the app settings.
