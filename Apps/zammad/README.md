---
site: https://zammad.org
source: https://github.com/zammad/zammad
screenshots: [Dashboard]
keywords: [helpdesk, support, tickets, customer service, email, knowledge base, Zendesk, Freshdesk]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ZAMMAD_WEB_CONCURRENCY
    group: Server
    default: "0"
    description: >-
      Extra web worker processes (0 uses threads only).
  - name: ZAMMAD_SESSION_JOBS_CONCURRENT
    group: Server
    default: ""
    description: >-
      How many session jobs run at once.
  - name: ZAMMAD_SAFE_MODE
    group: Server
    default: ""
    description: >-
      Set to 1 to start without add-ons and custom code if something broke.
  - name: ELASTICSEARCH_ENABLED
    group: Search
    default: "false"
    description: >-
      Set to true to use your own Elasticsearch for faster search (also set ELASTICSEARCH_HOST).
  - name: ELASTICSEARCH_HOST
    group: Search
    default: ""
    description: >-
      Address of your Elasticsearch server.
  - name: ELASTICSEARCH_PORT
    group: Search
    default: "9200"
    description: >-
      Port of your Elasticsearch server.
---

# Zammad

Zammad is an open source helpdesk. Emails, web forms, chat, social media and phone calls to your support address all become tickets that your team can assign, answer and track in one place. It has a knowledge base, reports, SLAs, macros and text modules. PostgreSQL, Redis, Memcached, the web server, the websocket server and the background worker all run inside this one app.

## Features

- Tickets from email, forms, chat, Telegram and more
- Shared inbox with groups, roles and overviews
- Knowledge base for customers
- SLAs, triggers, macros and text snippets
- Reports, time tracking and a customer portal
- Sign-in with LDAP, SAML, Microsoft and Google

## How to use

1. Open Zammad and follow the setup wizard.
2. Make your admin account and name your helpdesk.
3. Connect your support email address and invite your team.

## Before you install

Zammad needs about 4 GB of memory. The first start takes several minutes. Then open the app and make your admin account in the setup wizard. Search uses the database; you can point Zammad at your own Elasticsearch later.
