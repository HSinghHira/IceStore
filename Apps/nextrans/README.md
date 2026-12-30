---
site: https://github.com/DerKezorm/nextrans
source: https://github.com/DerKezorm/nextrans
screenshots: [Drawer, Photos, Phone]
keywords: [file sharing, file transfer, WeTransfer, send files, upload, share links, guests]
variables:
  - name: NEXTRANS_SETUP_TOKEN
    group: Setup
    default: ""
    description: >-
      Your own setup code for the first account, at least 16
      characters. Empty means a code is written to the log.
  - name: NEXTRANS_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nextrans, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXTRANS_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXTRANS_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXTRANS_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nextrans

nextrans lets you hand over files for a while on your own server. Put files in a drawer and share it with accounts or through a link for guests. Drawers expire by themselves, and a mailbox lets other people send files to you.

## Features

- Drawers of files that expire by themselves
- Share with accounts or a guest link
- A mailbox for files from others
- Photo galleries in a drawer
- Download everything as a ZIP
- Works well on phones

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8655 in your browser.
2. Open the nextrans log in the ZimaOS app settings and copy the setup code.
3. Type the setup code and make your account. The first account runs the server.

## Before you install

Nothing needs to be set before you install. The setup code for the first account is in the app log. Back up the data folder. It holds the database and the key nextrans made for itself on first start. More settings are in the Variables tab; add them in the app settings.
