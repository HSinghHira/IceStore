---
site: https://mautic.org
source: https://github.com/mautic/mautic
screenshots: [Drag and drop email builder]
keywords: [marketing automation, email marketing, newsletter, campaigns, CRM, leads, HubSpot, Mailchimp]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: PHP_INI_VALUE_MEMORY_LIMIT
    group: PHP
    default: "512M"
    description: >-
      Memory one PHP request may use.
  - name: PHP_INI_VALUE_UPLOAD_MAX_FILESIZE
    group: PHP
    default: "512M"
    description: >-
      Largest file you can upload.
  - name: PHP_INI_VALUE_POST_MAX_FILESIZE
    group: PHP
    default: "512M"
    description: >-
      Largest form post, keep it at least as big as the upload size.
  - name: PHP_INI_VALUE_MAX_EXECUTION_TIME
    group: PHP
    default: "300"
    description: >-
      Seconds one PHP request may run.
  - name: DOCKER_MAUTIC_WORKERS_CONSUME_EMAIL
    group: Workers
    default: "1"
    description: >-
      How many background workers send queued emails.
  - name: DOCKER_MAUTIC_WORKERS_CONSUME_HIT
    group: Workers
    default: "1"
    description: >-
      How many background workers record page hits.
  - name: DOCKER_MAUTIC_WORKERS_CONSUME_FAILED
    group: Workers
    default: "1"
    description: >-
      How many background workers retry failed jobs.
  - name: MAUTIC_MESSENGER_DSN_EMAIL
    group: Workers
    default: "doctrine://default"
    description: >-
      Queue for outgoing emails. The default keeps it in the database.
  - name: MAUTIC_MESSENGER_DSN_HIT
    group: Workers
    default: "doctrine://default"
    description: >-
      Queue for page hits. The default keeps it in the database.
---

# Mautic

Mautic is open source marketing automation, like HubSpot or Mailchimp. Keep your contacts in one place, build email campaigns and landing pages, add forms to your website and follow up automatically. MariaDB and the background workers run inside the app.

## Features

- Email campaigns with a drag and drop builder
- Contacts, companies, segments and lead scoring
- Forms and landing pages with tracking
- Campaign builder that reacts to what contacts do
- Reports, webhooks, a REST API and many plugins

## How to use

1. Set PUBLIC_URL to your ZimaOS address before you install.
2. Open Mautic and sign in as admin with the password from the app log.
3. Add your email sending settings under Settings, Configuration, Email Settings.

## Before you install

**Set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7790`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7790`. Mautic puts this address in emails, forms and tracking links, so for contacts outside your home network put Mautic behind a domain with HTTPS and set `PUBLIC_URL` to it. The first admin is made for you: the user name is `admin` and the password is in the CREDENTIALS box in the app log (or the one you set in `ADMIN_PASSWORD`). To send emails, add your email service in Mautic's settings.
