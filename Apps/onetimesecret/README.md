---
site: https://onetimesecret.com/
source: https://github.com/onetimesecret/onetimesecret
screenshots: [Home, Custom branding]
keywords: [secrets, password sharing, one-time link, self-destructing message, privacy, PrivateBin, Yopass]
variables:
  - name: SECRET
    group: Server
    default: ""
    description: >-
      Your own secret key. Leave it out to use the one made on first
      start. Changing it makes stored secrets unreadable.
  - name: SSL
    group: Server
    default: "false"
    description: >-
      Set to true when Onetime Secret is reached only over https, behind
      your reverse proxy.
  - name: SESSION_COOKIE_SECURE
    group: Server
    default: "false"
    description: >-
      Set to true over https, so the session cookie is only sent over
      https.
  - name: PUMA_WORKERS
    group: Server
    default: "2"
    description: >-
      Web server worker processes.
---

# Onetime Secret

Onetime Secret keeps passwords and private messages out of your chats and email. Paste a secret, get a link, send it; the link shows the secret once and then it is gone for good, with an optional passphrase and expiry.

## Features

- Links that show a secret once, then delete it
- Optional passphrase and expiry time for each secret
- Receipt page to see whether the secret was read, and burn it early
- No sign-in needed to share a secret
- Optional accounts, with an admin (colonel) area
- API for scripts and tools

## How to use

1. Set HOST to [ZIMAOS-IP-ADDRESS]:7591 and install.
2. Open Onetime Secret from the your dashboard.
3. Paste your secret, add a passphrase if you like, and click Create link.
4. Send the link. It works once.

## Before you install

Set `HOST` to `[ZIMAOS-IP-ADDRESS]:7591` (no http://) so secret links point at your ZimaOS. Anyone who can reach the page can share a secret without an account. The app's own key is made on first start in `/DATA/AppData/onetimesecret/data/secrets.env`; back it up, since stored secrets can't be read without it. The first start takes about a minute.
