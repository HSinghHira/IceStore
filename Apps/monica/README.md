---
site: https://www.monicahq.com/
source: https://github.com/monicahq/monica
keywords: [personal crm, contacts, relationships, friends, family, reminders]
screenshots: [Contact page]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: APP_DISABLE_SIGNUP
    group: Users
    default: "false"
    description: >-
      Set true after you registered, so nobody else can.
  - name: APP_TRUSTED_PROXIES
    group: Network
    default: ""
    description: >-
      Your reverse proxy's address, or * to trust all.
  - name: MAIL_MAILER
    group: Email
    default: "smtp"
    description: >-
      smtp or log.
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      Your mail server.
  - name: MAIL_PORT
    group: Email
    default: "587"
    description: >-
      The mail server port.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: MAIL_ENCRYPTION
    group: Email
    default: "tls"
    description: >-
      tls, ssl or empty.
  - name: MAIL_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      Who the emails come from.
  - name: MAIL_FROM_NAME
    group: Email
    default: "Monica"
    description: >-
      The sender name.
  - name: APP_KEY
    group: Advanced
    default: ""
    description: >-
      Empty uses the one made on first start. Never change it after
      setup.
---

# Monica

Monica is a personal relationship manager. Keep notes about the people you care about, remember birthdays, gifts, debts and conversations, log calls and activities, and get reminders so you stay in touch. MariaDB is built in, so it is one container with nothing else to set up.

## Features

- Contacts with relationships, notes and life events
- Birthday and custom reminders by email
- Activities, calls, conversations and gifts
- Debts, tasks and a journal
- Several users per account, and an API

## How to use

1. Replace [ZIMAOS-IP-ADDRESS] in APP_URL with your ZimaOS IP.
2. Open Monica right away and register your account.
3. Add your first contact.

## Before you install

Set APP_URL to the address you open Monica at before you install.

The first account you register owns the instance. Afterwards set APP_DISABLE_SIGNUP=true so nobody else can sign up.

Monica 4 is the stable version; Monica 5 is still being finished upstream.
