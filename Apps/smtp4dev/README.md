---
site: https://github.com/rnwood/smtp4dev
source: https://github.com/rnwood/smtp4dev
screenshots: [Reading an email, Inbox, Dark mode, Settings]
keywords: [smtp4dev, smtp, email testing, fake smtp, mail catcher, developer, mailpit]
variables:
  - name: ServerOptions__Users__0__Username
    group: Login
    default: ""
    description: >-
      A username for the web page, SMTP and IMAP; set
      ServerOptions__Users__0__Password and
      ServerOptions__WebAuthenticationRequired=true too.
  - name: ServerOptions__NumberOfMessagesToKeep
    group: Server
    default: "100"
    description: >-
      How many emails to keep.
  - name: RelayOptions__SmtpServer
    group: Relay
    default: ""
    description: >-
      A real SMTP server to relay chosen emails to.
---

# smtp4dev

smtp4dev is a fake SMTP email server for development and testing. Point your apps at it and it keeps every email they send instead of delivering it, so you can read them, check the HTML and headers, and test relays.

## Features

- Catches every email your apps send
- Web page to read HTML text and headers
- IMAP so mail apps can read them
- Rules to relay some emails for real
- Several mailboxes

## How to use

1. Set your app's SMTP server to [ZIMAOS-IP-ADDRESS] port 8115, with no TLS or login.
2. Send a test email.
3. Open http://[ZIMAOS-IP-ADDRESS]:8114 to read it.

## Before you install

Start the installation. It is ready in a few seconds. Apps send mail to your ZimaOS IP on port 8115. The page has no login, so keep it on your home network.
