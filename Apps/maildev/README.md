---
site: https://github.com/maildev/maildev
source: https://github.com/maildev/maildev
screenshots: [Inbox]
keywords: [maildev, smtp, email testing, fake smtp, mailhog, developer]
variables:
  - name: MAILDEV_WEB_USER
    group: Login
    default: ""
    description: >-
      A username for the web inbox.
  - name: MAILDEV_WEB_PASS
    group: Login
    default: ""
    description: >-
      Its password.
  - name: MAILDEV_INCOMING_USER
    group: SMTP
    default: ""
    description: >-
      Ask for this SMTP username.
  - name: MAILDEV_INCOMING_PASS
    group: SMTP
    default: ""
    description: >-
      And this SMTP password.
---

# MailDev

MailDev is a fake mail server for testing. Point your apps at its SMTP port and every email they send lands in its web inbox instead of real mailboxes, where you can read the HTML, text and headers.

## Features

- Catches all emails sent to it
- Web inbox with HTML, text and headers
- Shows how emails look on phones
- Can relay chosen emails to a real server
- REST API

## How to use

1. Set your app's SMTP server to [ZIMAOS-IP-ADDRESS], port 8209, with no login.
2. Send a test email from the app.
3. Open http://[ZIMAOS-IP-ADDRESS]:8208 to read it.

## Before you install

Start the installation. It is ready in a second. Use SMTP port 8209 in the apps you test, with no login and no TLS. Emails are kept in memory and lost on restart.
