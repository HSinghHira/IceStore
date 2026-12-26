---
site: https://github.com/michaelstaake/LibreKB
source: https://github.com/michaelstaake/LibreKB
keywords: [knowledge base, help center, documentation, FAQ, articles, wiki, Zendesk Guide, Helpjuice]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      SMTP server for password reset emails.
  - name: MAIL_PORT
    group: Email
    default: "587"
    description: >-
      SMTP port.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      SMTP user name. Sign-in to the server is on when this is set.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: MAIL_ENCRYPTION
    group: Email
    default: "tls"
    description: >-
      tls or ssl.
  - name: MAIL_FROM
    group: Email
    default: ""
    description: >-
      The sender address of emails.
---

# LibreKB

LibreKB is a small knowledge base. Write articles with a rich editor, sort them into nested categories, attach files, and let readers search and browse a clean public site, or keep it private for signed-in users. You can change the branding and colors, choose the editor buttons, add users in groups, and turn on a read-only JSON API. MariaDB is inside the app.

## Features

- Articles with a rich editor and code samples
- Nested categories, enabled or hidden
- File attachments for readers to download
- Search across titles and content
- Branding, custom CSS and editor toolbar settings
- Users in groups, password reset by email, a read-only API

## How to use

1. Open LibreKB from your dashboard and add /install to the address.
2. Enter the admin email and password and run the installer.
3. Sign in at /login, make a category, then click Create Article.

## Before you install

LibreKB needs your ZimaOS address: set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7493` with your IP, because links in emails use it. After installing, open the app with `/install` at the end of the address and make the admin account straight away. Password reset emails need the email variables. MariaDB runs inside the app and keeps everything in the data folder.
