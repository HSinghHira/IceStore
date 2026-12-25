---
site: https://tinode.co
source: https://github.com/tinode/chat
screenshots: [Web app, Web app on a phone, Android app]
keywords: [chat, messenger, instant messaging, group chat, video calls, WhatsApp, Telegram]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: SMTP_SERVER
    group: Email
    default: ""
    description: >-
      SMTP server for email verification. When set
  - name: SMTP_PORT
    group: Email
    default: ""
    description: >-
      SMTP port.
  - name: SMTP_SENDER
    group: Email
    default: ""
    description: >-
      Address emails come from, like "Tinode" <noreply@example.com>.
  - name: SMTP_LOGIN
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: SMTP_HOST_URL
    group: Email
    default: ""
    description: >-
      Your Tinode address for links in emails.
  - name: SMTP_DOMAINS
    group: Email
    default: ""
    description: >-
      Only allow sign-ups from these email domains (comma separated).
  - name: DEFAULT_COUNTRY_CODE
    group: Server
    default: "US"
    description: >-
      Two-letter country code used for phone numbers.
  - name: ICE_SERVERS_FILE
    group: Calls
    default: ""
    description: >-
      Path to a JSON file with STUN and TURN servers to turn on video calls.
---

# Tinode

Tinode is an instant messaging server you run yourself. Chat one to one or in groups, send pictures and files, and use the web app or the Tinode apps for Android and iOS. Everyone in your home makes an account on your own server. PostgreSQL runs inside the app.

## Features

- One to one and group chats, and channels
- Pictures, files and voice messages
- Read receipts and typing notices
- Web app included, with Android and iOS apps
- Search for people and chats

## How to use

1. Open Tinode and press Sign up to make your account.
2. Find other people by their user name or email and start a chat.
3. In the phone app, set the server to your ZimaOS address with port 7804.

## Before you install

Make your account on the first visit. The Tinode phone apps need your ZimaOS address with port 7804 as the server (with the secure connection switch off).
