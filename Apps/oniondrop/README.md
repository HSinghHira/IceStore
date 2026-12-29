---
site: https://github.com/dennysubke/oniondrop
source: https://github.com/dennysubke/oniondrop
keywords: [OnionShare, Tor, file drop, anonymous upload, whistleblowing, onion service, SecureDrop]
variables:
  - name: ONIONDROP_ADMIN_USERNAME
    group: Login
    default: "admin"
    description: >-
      First user name when ONIONDROP_AUTH_MODE is enabled.
  - name: ONIONDROP_ADMIN_PASSWORD
    group: Login
    default: ""
    description: >-
      First password when ONIONDROP_AUTH_MODE is enabled (10 to
      256 characters).
  - name: ONIONDROP_SESSION_HOURS
    group: Login
    default: "12"
    description: >-
      Hours a login lasts.
  - name: ONIONDROP_MAX_ACTIVE
    group: Inboxes
    default: "4"
    description: >-
      Most OnionShare inboxes running at the same time.
  - name: ONIONDROP_THREADS
    group: Server
    default: "8"
    description: >-
      Web server worker threads.
  - name: ONIONDROP_HTTPS
    group: Server
    default: "false"
    description: >-
      Set to true when the page is only served through HTTPS.
  - name: ONIONDROP_TRUST_PROXY
    group: Server
    default: "false"
    description: >-
      Set to true behind one reverse proxy.
---

# OnionDrop

OnionDrop makes lasting OnionShare inboxes on your server. Each inbox gets its own .onion address that people open in Tor Browser to send you files and anonymous messages, without an account and without learning where your server is. You manage the inboxes and read what arrived from a simple web page on your network.

## Features

- Several lasting OnionShare receive inboxes, each with its own onion address
- Private inboxes with Tor client keys, or public ones
- Files and anonymous text messages
- Previews for images, documents, spreadsheets, audio, video and archives
- SHA-256 checksums and ZIP download of several files
- QR codes, a first-run setup wizard and an optional login

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8581 in your browser.
2. Pick your language and turn on the built-in login.
3. Click New inbox and wait while Tor connects.
4. Share the onion address. People open it in Tor Browser to send you files.

## Before you install

Turn on the login in the setup screen. The admin page controls every inbox and the files people sent you. Keep the admin port on your home network. Senders reach you only through the onion address. More settings are in the Variables tab; add them in the app settings.
