---
site: https://www.inbucket.org/
source: https://github.com/inbucket/inbucket
screenshots: [Mailbox]
keywords: [inbucket, smtp, email testing, mail catcher, mailhog, developer]
variables:
  - name: INBUCKET_STORAGE_RETENTIONPERIOD
    group: Storage
    default: "24h"
    description: >-
      How long to keep messages.
  - name: INBUCKET_STORAGE_MAILBOXMSGCAP
    group: Storage
    default: "500"
    description: >-
      The most messages kept per mailbox.
---

# Inbucket

Inbucket is an email testing server. Point your apps' SMTP settings at it, and it accepts every message for any address and shows it in a web inbox, without sending anything out. It also has POP3 and a REST API.

## Features

- Accepts mail for any address
- Web inbox for every mailbox
- POP3 and REST API
- Shows HTML, text and source
- Nothing is sent out

## How to use

1. Set your app's SMTP server to [ZIMAOS-IP-ADDRESS], port 8259, with no login.
2. Open http://[ZIMAOS-IP-ADDRESS]:8258.
3. Type the mailbox name to see its mail.

## Before you install

Send test mail to [ZIMAOS-IP-ADDRESS] on SMTP port 8259. Open http://[ZIMAOS-IP-ADDRESS]:8258 and type a mailbox name to read it.
