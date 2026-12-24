---
source: https://github.com/algolia/sup3rS3cretMes5age
keywords: [one-time secret, password sharing, self-destructing message, secure note, vault, Privnote, OneTimeSecret, Password Pusher]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: SUPERSECRETMESSAGE_MAX_FILE_BYTES
    group: Messages
    default: "786432"
    description: >-
      Largest file in bytes that can be shared (768 KiB). 0 turns the
      limit off, but Vault itself takes about 1 MiB at most.
  - name: SUPERSECRETMESSAGE_FRAGMENT_LINKS
    group: Messages
    default: "false"
    description: >-
      Set to true to put the secret part of new links after a #, so it
      never reaches server logs or proxies.
  - name: SUPERSECRETMESSAGE_ALLOWED_ORIGINS
    group: Server
    default: ""
    description: >-
      Other web addresses allowed to call the API from a browser,
      separated by commas.
  - name: SUPERSECRETMESSAGE_TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      IP addresses or networks of your reverse proxy, separated by
      commas, so the real visitor address is used for rate limits.
  - name: SUPERSECRETMESSAGE_HTTPS_REDIRECT_ENABLED
    group: Server
    default: "false"
    description: >-
      Set to true behind an https reverse proxy to send plain http
      visitors to https.
---

# sup3rS3cretMes5age

sup3rS3cretMes5age lets you share a password, a note or a small file with a link that works only once. The message is kept in HashiCorp Vault and is gone as soon as it is opened or when its time runs out. Vault runs inside the same container.

## Features

- One-time links for text and small files
- Messages expire after the time you pick (up to 7 days)
- Stored encrypted in HashiCorp Vault (built in)
- No accounts and no sign-in
- Eight languages
- Command line upload with curl

## How to use

1. Open sup3rS3cretMes5age.
2. Type your secret or pick a file, and choose how long it lives.
3. Copy the link and send it. It works once.

## Before you install

There is nothing to set. The first start sets up Vault (about half a minute), keeps its data in the app folder and gives the app its own Vault token with upstream's least-privilege policy. Keep `vault-init.json` from the app folder in your backups: it holds the unseal key, and without it the unread messages can't be read. There is no sign-in, so anyone who can reach the port can make links; don't open it to the internet without a sign-in in front. More settings are in the Variables tab and are added in the app settings.
