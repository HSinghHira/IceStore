---
site: https://weblate.org
source: https://github.com/WeblateOrg/weblate
keywords: [translation, localization, i18n, gettext, Git, Crowdin, Transifex, Lokalise]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: WEBLATE_SITE_DOMAIN
    group: Server
    default: ""
    description: >-
      The address people use without http, like 192.168.1.20:7791. Weblate puts it in emails and links.
  - name: WEBLATE_SITE_TITLE
    group: Server
    default: "Weblate"
    description: >-
      The name shown at the top of every page.
  - name: WEBLATE_REGISTRATION_OPEN
    group: Accounts
    default: "1"
    description: >-
      Set to 0 to stop new people from signing up.
  - name: WEBLATE_REQUIRE_LOGIN
    group: Accounts
    default: "0"
    description: >-
      Set to 1 so people must sign in before they see anything.
  - name: WEBLATE_EMAIL_HOST
    group: Email
    default: ""
    description: >-
      SMTP server for emails.
  - name: WEBLATE_EMAIL_PORT
    group: Email
    default: "587"
    description: >-
      SMTP port.
  - name: WEBLATE_EMAIL_HOST_USER
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: WEBLATE_EMAIL_HOST_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: WEBLATE_SERVER_EMAIL
    group: Email
    default: ""
    description: >-
      Address Weblate sends error emails from.
  - name: WEBLATE_DEFAULT_FROM_EMAIL
    group: Email
    default: ""
    description: >-
      Address Weblate sends normal emails from.
  - name: WEBLATE_DEBUG
    group: Server
    default: "0"
    description: >-
      Set to 1 for detailed error pages while you fix a problem.
---

# Weblate

Weblate is a web tool for translating software. It connects to your Git repositories, shows translators each string with its context, checks their work and commits the translations back. PostgreSQL and Redis run inside the app.

## Features

- Works with Git and many file formats (gettext, JSON, Android, iOS, Office and more)
- Translation memory, glossaries and machine translation
- Quality checks for every string
- Reviews, suggestions and comments
- Commits and pushes translations back to your repository

## How to use

1. Install the app and wait about three minutes.
2. Open the app log and find the CREDENTIALS box with the admin password.
3. Sign in as admin and add your first project.

## Before you install

The admin account is made for you on the first start: the user name is `admin` and the password is in the CREDENTIALS box in the app log. PostgreSQL and Redis run inside the app. For emails, add the SMTP variables, and set `WEBLATE_SITE_DOMAIN` so links in emails point to your server.
