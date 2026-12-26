---
site: https://www.phplist.org/
source: https://github.com/phpList/phplist3
keywords: [newsletter, email marketing, mailing list, campaigns, subscribers, Mailchimp, Sendy, listmonk]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: MAILHOST
    group: Email
    default: ""
    description: >-
      SMTP server that sends the email.
  - name: MAILPORT
    group: Email
    default: ""
    description: >-
      SMTP port, like 587.
  - name: MAILUSER
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: MAILPASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: MAILSECURE
    group: Email
    default: ""
    description: >-
      tls or ssl, for an encrypted SMTP connection.
  - name: ADMIN_NAME
    group: Accounts
    default: "admin"
    description: >-
      Name of the first admin. Used only on the very first start.
  - name: ADMIN_EMAIL
    group: Accounts
    default: "admin@example.com"
    description: >-
      Email of the first admin. Used only on the very first start.
  - name: ORGANISATION_NAME
    group: Accounts
    default: "phpList"
    description: >-
      Your organization's name. Used only on the very first start.
---

# phpList

phpList sends newsletters and announcements to your own mailing lists. Subscribers join through sign-up forms on your site and confirm by email; you write campaigns with a rich editor or templates, send or schedule them, and see opens, clicks and bounces. Lists, attributes and segments target the right people, and the queue throttles sending so your mail server keeps up. MariaDB is inside the app; sending goes through your SMTP server.

## Features

- Mailing lists with sign-up forms and double opt-in
- Campaign editor, templates and scheduled sending
- Open, click and bounce statistics
- Subscriber attributes, import, export and segments
- Send throttling and a processing queue
- Plugins and a REST API

## How to use

1. Open phpList and sign in as admin with the password from the CREDENTIALS box in the app's log.
2. Set your SMTP server with the MAILHOST, MAILPORT, MAILUSER and MAILPASSWORD variables, then check Config, Settings.
3. Make a list under Subscribers, then write your first campaign under Campaigns.

## Before you install

phpList opens on your network right away. Sign in at `/lists/admin` as `admin` with the password from the CREDENTIALS box in the app's log. phpList sends through your SMTP server: set `MAILHOST` (and the other email variables) in the app settings. Any other phpList setting can go in `config-extra.php` in the data folder. MariaDB runs inside the app.
