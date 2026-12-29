---
site: https://libredesk.io/
source: https://github.com/abhinavxd/libredesk
screenshots: [Inbox, Light mode]
keywords: [helpdesk, customer support, live chat, email, whatsapp, tickets, Zendesk, Intercom]
services:
  - { name: Web App, path: /, icon: monitor }
variables:
  - name: LIBREDESK_APP__LOG_LEVEL
    group: General
    default: "info"
    description: >-
      How much goes in the log: debug, info, warn, error or fatal.
  - name: LIBREDESK_APP__CHECK_UPDATES
    group: General
    default: "true"
    description: >-
      Set false to stop Libredesk checking for new versions (shown as a
      banner to admins).
  - name: LIBREDESK_APP__SERVER__CLIENT_IP_HEADER
    group: Server
    default: ""
    description: >-
      The header your reverse proxy puts the visitor's address in. Empty
      means X-Client-IP.
  - name: LIBREDESK_APP__SERVER__SESSION_LIFETIME
    group: Server
    default: "9h"
    description: >-
      How long a sign-in lasts, like 9h or 72h.
  - name: LIBREDESK_APP__SERVER__MAX_BODY_SIZE
    group: Server
    default: "104857600"
    description: >-
      The biggest upload or request in bytes (100 MB).
  - name: LIBREDESK_AUTH__LOCAL_LOGIN_ENABLED
    group: Sign-in
    default: "true"
    description: >-
      Set false to allow only OpenID Connect sign-in, once a provider is set
      up and turned on in Admin.
  - name: LIBREDESK_UPLOAD__PROVIDER
    group: Files
    default: "fs"
    description: >-
      Where uploads go: fs (the data folder) or s3.
  - name: LIBREDESK_UPLOAD__S3__URL
    group: Files
    default: ""
    description: >-
      The S3 address, for S3-compatible storage like MinIO. Empty means AWS.
  - name: LIBREDESK_UPLOAD__S3__ACCESS_KEY
    group: Files
    default: ""
    description: >-
      The S3 access key.
  - name: LIBREDESK_UPLOAD__S3__SECRET_KEY
    group: Files
    default: ""
    description: >-
      The S3 secret key.
  - name: LIBREDESK_UPLOAD__S3__REGION
    group: Files
    default: "ap-south-1"
    description: >-
      The S3 region.
  - name: LIBREDESK_UPLOAD__S3__BUCKET
    group: Files
    default: "bucket-name"
    description: >-
      The S3 bucket for uploads.
  - name: LIBREDESK_SSRF__ENABLED
    group: Security
    default: "false"
    description: >-
      Set true to stop webhooks, sign-in providers and AI calls reaching
      addresses on your own network.
  - name: LIBREDESK_RATE_LIMIT__WIDGET__REQUESTS_PER_MINUTE
    group: Security
    default: "100"
    description: >-
      Requests a minute one visitor's address may make to the chat widget.
  - name: LIBREDESK_RATE_LIMIT__AUTH__REQUESTS_PER_MINUTE
    group: Security
    default: "30"
    description: >-
      Sign-in and password reset requests a minute from one address.
  - name: LIBREDESK_AUTOASSIGNER__AUTOASSIGN_INTERVAL
    group: Workflow
    default: "5m"
    description: >-
      How often new conversations are assigned to agents automatically.
  - name: LIBREDESK_SLA__EVALUATION_INTERVAL
    group: Workflow
    default: "5m"
    description: >-
      How often SLA deadlines are checked.
  - name: LIBREDESK_WEBHOOK__MAX_RETRIES
    group: Workflow
    default: "3"
    description: >-
      How many times a failed webhook is sent again.
---

# Libredesk

Libredesk is a customer support desk you host yourself. Email, live chat on your website and WhatsApp come into one shared inbox, where your team answers, assigns and tracks every conversation. Automations, SLAs, canned replies, a help center and an optional AI assistant cut down repeat work. PostgreSQL and Redis are built in, so it is one container with nothing else to set up.

## Features

- One shared inbox for email, live chat and WhatsApp
- Teams, tags, custom statuses, snoozing and search
- Automation rules, auto-assign, SLAs and business hours
- Canned replies, macros, private notes and CSAT surveys
- Help center and an AI assistant that answers from it
- Roles and permissions, OpenID Connect sign-in, webhooks

## How to use

1. Set `PUBLIC_URL` to your ZimaOS IP before you install.
2. Open `http://[ZIMAOS-IP-ADDRESS]:7174` and sign in with the email `System` and the password from the app log (CREDENTIALS).
3. Add your own agent account under **Admin > Agents**.
4. Add an inbox (email, live chat or WhatsApp) under **Admin > Inboxes**.

## Before you install

**Set `PUBLIC_URL`.** Replace `[ZIMAOS-IP-ADDRESS]` with the IP address of this ZimaOS, like `http://192.168.1.20:7174`, or your https domain if Libredesk is behind a reverse proxy. Libredesk opens at any address, but links in emails and the website chat widget use this one. It is copied into Admin > Settings > Root URL on every start.

The first password of the **System** account is in the **CREDENTIALS** box in the app logs and in `.admin_password` in `/DATA/AppData/libredesk/data` (open it with the Files app). Sign in with the word `System` as the email. WhatsApp needs a public https address that Meta can reach. More optional settings are in the Variables tab; add them in the app settings.
