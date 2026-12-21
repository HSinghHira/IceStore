---
site: https://www.keepitkept.xyz/
source: https://github.com/ericerkz/kept
keywords: [notes, checklists, drawings, note taking, Google Keep]
screenshots: [All notes, Drawing in a note, Nested checklist]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: BASE_URL
    group: Address
    default: ""
    description: >-
      Kept's public address, like https://kept.example.com.
      Needed for single sign-on (OIDC) and remote MCP;
      otherwise leave it empty.
  - name: KEPT_CORS_ORIGINS
    group: Address
    default: ""
    description: >-
      Allowed browser origins, comma separated, if you want to
      limit them instead of KEPT_CORS_ALLOW_ALL.
  - name: KEPT_SESSION_TTL_DAYS
    group: Sign-in
    default: "30"
    description: >-
      How many days a sign-in lasts.
  - name: KEPT_OIDC_ISSUER
    group: Sign-in
    default: ""
    description: >-
      Your single sign-on provider's address (OpenID Connect).
  - name: KEPT_OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The client ID from your sign-on provider.
  - name: KEPT_OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      The client secret from your sign-on provider.
  - name: KEPT_OIDC_NAME
    group: Sign-in
    default: "Single sign-on"
    description: >-
      The button text for single sign-on.
  - name: KEPT_DISABLE_PASSWORD_LOGIN
    group: Sign-in
    default: ""
    description: >-
      1 allows only single sign-on. Link and test an admin
      first.
  - name: KEPT_ALLOW_RESTORE
    group: Backups
    default: ""
    description: >-
      1 allows restoring a backup from the setup screen. Turn
      it on only while you restore, then remove it.
  - name: KEPT_TAKEOUT_UPLOAD_MAX
    group: Backups
    default: "5GB"
    description: >-
      Largest Google Keep Takeout ZIP you can import.
  - name: KEPT_SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server for inviting users by email. Empty hides
      email invites.
  - name: KEPT_SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Mail server port.
  - name: KEPT_SMTP_SECURE
    group: Email
    default: "0"
    description: >-
      1 for SSL/TLS from the start (port 465).
  - name: KEPT_SMTP_USER
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: KEPT_SMTP_PASS
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: KEPT_SMTP_FROM
    group: Email
    default: ""
    description: >-
      Sender, like Kept <no-reply@example.com>.
  - name: VAPID_SUBJECT
    group: Notifications
    default: ""
    description: >-
      Contact for web push, like mailto:you@example.com. Push
      keys are made for you on the first start.
---

# Kept

Kept is a notes app in the style of Google Keep, for the web, iOS and Android. Write notes and checklists, draw, add images and files, set reminders, and sort everything with labels and binders. It works offline and syncs to this server, and it can import your notes from Google Keep.

## Features

- Notes, nested checklists, drawings, images and attachments
- Labels, binders, colours, pins and archive
- Reminders with web push notifications
- Share notes and binders with other users
- Offline-first web app plus iOS and Android apps
- Google Keep import, backups and optional single sign-on

## How to use

1. Open the app and create the first account: it becomes the admin.
2. Write a note or a checklist.
3. Add more people under Users/Admin settings, or connect the phone apps to this server's address.

## Before you install

The first account you create becomes the admin. Open the app and create it right after installing.

The phone apps connect to http://[ZIMAOS-IP-ADDRESS]:7186, or to your https address if you put Kept behind a reverse proxy.
