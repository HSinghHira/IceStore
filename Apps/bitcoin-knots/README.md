---
site: https://bitcoinknots.org/
source: https://github.com/linuxserver/docker-bitcoin-knots
keywords: [bitcoin, bitcoin knots, full node, wallet, cryptocurrency, bitcoin core]
variables:
  - name: CUSTOM_USER
    group: Login
    default: "zima"
    description: >-
      The username for the web desktop.
  - name: PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first start,
      shown in the CREDENTIALS box.
  - name: LC_ALL
    group: Desktop
    default: ""
    description: >-
      The desktop language, like de_DE.UTF-8 or fr_FR.UTF-8.
---

# Bitcoin Knots

Bitcoin Knots is a full Bitcoin node and wallet, based on Bitcoin Core with extra features and policy options. This app runs its desktop wallet on your home server, shown in a browser tab. A full node downloads the whole block chain, which needs a lot of disk space, or you can turn on pruning.

## Features

- Full Bitcoin node
- Desktop wallet
- Pruning to save disk space
- Extra policy and spam-filter options
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8174 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Choose where to keep the block chain (the default is in /config) and let it sync.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8174` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
