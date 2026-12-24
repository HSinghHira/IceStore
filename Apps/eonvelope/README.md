---
site: https://dacid99.gitlab.io/eonvelope
source: https://github.com/Dacid99/Eonvelope
screenshots: [Dashboard, An archived email, Email list with filter options]
keywords: [email, archive, backup, IMAP, POP3, Exchange, JMAP, MailStore, mail archiver]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: REGISTRATION_ENABLED
    group: General
    default: "false"
    description: >-
      true lets people make their own accounts.
  - name: SLIM
    group: General
    default: "false"
    description: >-
      true turns off the Flower task page and lowers memory use.
  - name: GUNICORN_WORKER_NUMBER
    group: General
    default: "1"
    description: >-
      Web workers.
  - name: CELERY_WORKER_NUMBER
    group: General
    default: ""
    description: >-
      Background fetch workers.
  - name: ALLOWED_HOSTS
    group: General
    default: "*"
    description: >-
      Host names Eonvelope answers to, separated by commas.
  - name: CSRF_TRUSTED_ORIGINS
    group: General
    default: ""
    description: >-
      Extra trusted origins behind a reverse proxy, such as
      https://mail.example.com.
  - name: STRICT_PASSWORDS
    group: General
    default: "true"
    description: >-
      false allows short, simple passwords.
  - name: OIDC_ONLY
    group: Sign-in
    default: "false"
    description: >-
      true allows only OpenID Connect sign-in.
  - name: OIDC_AUTO_SIGNUP
    group: Sign-in
    default: "true"
    description: >-
      Make accounts for new OpenID Connect users.
  - name: APP_LOG_LEVEL
    group: Logging
    default: "INFO"
    description: >-
      App log level.
  - name: DJANGO_LOG_LEVEL
    group: Logging
    default: "INFO"
    description: >-
      Django log level.
  - name: CELERY_LOG_LEVEL
    group: Logging
    default: "INFO"
    description: >-
      Task log level.
---

# Eonvelope

Eonvelope keeps a copy of your email for as long as you want. Add your mail accounts and it fetches new messages on a schedule over IMAP, POP, Exchange or JMAP, then lets you search and filter emails, attachments and correspondents, see related emails together, export them or put them back into a mail account. It can pass attachments to Paperless-ngx and has a full API. MariaDB and the task queue are built in, so it runs as one container.

## Features

- Automatic, continuous fetching over IMAP, POP, Exchange and JMAP
- Search and filters for emails, attachments and correspondents
- Related emails grouped together
- Import and export in several formats
- Restore emails to a mail account
- Integrations with Paperless-ngx, SearXNG and Grafana
- Full API, two-factor sign-in and PWA
- MariaDB built in

## How to use

1. Open Eonvelope at https://[ZIMAOS-IP-ADDRESS]:7961 and accept the browser warning.
2. Sign in as admin with the password from the app log.
3. Click Add account, then pick the mailboxes and how often to fetch them.

## Before you install

Eonvelope serves **https only, with its own certificate**: open `https://[ZIMAOS-IP-ADDRESS]:7961` and accept the browser warning. Sign in as `admin` with the **password from the CREDENTIALS box in the app log** (made on the first start; set `ADMIN_PASSWORD` before the first start to pick your own). MariaDB and RabbitMQ run inside the container. More settings: [docs](https://eonvelope.readthedocs.io).
