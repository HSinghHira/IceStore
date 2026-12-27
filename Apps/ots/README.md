---
site: https://ots.fyi/
source: https://github.com/Luzifer/ots
keywords: [ots, one-time secret, password sharing, encryption, secrets, privatebin]
variables:
  - name: SECRET_EXPIRY
    group: Secrets
    default: "0"
    description: >-
      Longest time in seconds a secret is kept. 0 means no limit.
  - name: STORAGE_TYPE
    group: Secrets
    default: "mem"
    description: >-
      mem keeps secrets in memory; redis keeps them in Redis (set
      REDIS_URL too).
  - name: REDIS_URL
    group: Secrets
    default: ""
    description: >-
      A Redis address like redis://192.168.1.20:6379/0, used with
      STORAGE_TYPE=redis.
---

# OTS

OTS (One-Time Secrets) shares passwords and other secrets with a link that works only once. The secret is encrypted in your browser before it is sent, so the server never sees it, and it is deleted when it is read or when it expires.

## Features

- Encrypted in the browser before upload
- Each link opens only once
- Secrets expire after a set time
- Files can be attached
- Many languages

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8182.
2. Type the secret and create a link.
3. Send the link. It works once.

## Before you install

Start the installation. It is ready in a second. Secrets are kept in memory, so they are lost when the app restarts.
