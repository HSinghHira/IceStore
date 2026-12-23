---
site: https://github.com/DerKezorm/nexmail
source: https://github.com/DerKezorm/nexmail
screenshots: [Inbox, Compose, Search]
keywords: [email, mail client, IMAP, webmail, SMTP, inbox, Roundcube]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: NEXMAIL_SETUP_TOKEN
    group: Setup
    default: ""
    description: >-
      Your own setup code for the first account, at least 16 characters.
      Empty: a code is written to the log.
  - name: NEXMAIL_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that encrypts mailbox passwords. Empty: made on first start
      in /data/secret.key.
  - name: NEXMAIL_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      on when you reach nexmail through an HTTPS proxy.
  - name: NEXMAIL_SECOND_FACTOR_OFF
    group: Security
    default: ""
    description: >-
      1 turns off the second factor for one sign-in, when you lost your
      phone and codes.
---

# nexmail

nexmail is a web email client for several IMAP mailboxes at once. Read, search, write and sort mail from all your accounts in one place, with your mailbox passwords kept encrypted on your server.

## Features

- Many IMAP and SMTP accounts in one inbox
- Fast search across all mailboxes
- Write mail with signatures and attachments
- Passwords for your mailboxes are encrypted
- Two-factor sign-in and passkeys
- A phone app can pair with it by QR code

## How to use

1. Open nexmail from the your dashboard.
2. Type the setup code from the nexmail log and make your account.
3. Add your mailboxes with their IMAP and SMTP details.

## Before you install

Nothing needs to be set. The first page asks for a setup code, which is in the nexmail log (ZimaOS app settings). The data folder holds the key that encrypts your mailbox passwords, so back it up and keep it on a local disk, not a network share.
