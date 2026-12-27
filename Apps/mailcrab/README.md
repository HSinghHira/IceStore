---
site: https://github.com/tweedegolf/mailcrab
source: https://github.com/tweedegolf/mailcrab
screenshots: [Inbox]
keywords: [mailcrab, smtp, email testing, fake smtp, mailhog, developer]
variables:
  - name: MAILCRAB_RETENTION_PERIOD
    group: Mail
    default: ""
    description: >-
      Seconds to keep emails before they are removed.
---

# MailCrab

MailCrab is a small email test server written in Rust. Your apps send email to its SMTP port, and the messages show up right away in its web page, with HTML, text, attachments and headers.

## Features

- Catches all emails sent to it
- Live web inbox
- HTML, text, attachments and headers
- Tiny and fast

## How to use

1. Set your app's SMTP server to [ZIMAOS-IP-ADDRESS], port 8211, with no login.
2. Send a test email from the app.
3. Open http://[ZIMAOS-IP-ADDRESS]:8210 to read it.

## Before you install

Start the installation. It is ready in a second. Use SMTP port 8211 in the apps you test, with no login. Emails are kept in memory and lost on restart.
