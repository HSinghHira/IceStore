---
site: https://nextrmnl.nexapps.dev
source: https://github.com/DerKezorm/nextrmnl
screenshots: [Terminal, Files, Vault]
keywords: [SSH, SFTP, terminal, PuTTY, web terminal, homelab, remote access]
variables:
  - name: NEXTRMNL_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nextrmnl, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXTRMNL_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXTRMNL_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXTRMNL_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nextrmnl

nextrmnl brings SSH and SFTP to the browser for the machines in your own network. It has a terminal with tabs, jump hosts and copy and paste like PuTTY, file transfer next to it, and a vault for each account that keeps keys and passwords that only that account can open.

## Features

- SSH terminal with tabs in the browser
- SFTP file transfer next to the terminal
- Jump hosts and saved connections
- A vault per account for keys and passwords
- Host keys checked and remembered
- Accounts by invitation or OpenID Connect

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8657 in your browser.
2. Make the operator account, then add your first connection.

## Before you install

Make your account right after the install. Until then anyone on your network who opens the page could make it. Back up the data folder. It holds the database and the key nextrmnl made for itself on first start. More settings are in the Variables tab; add them in the app settings.
