---
site: https://frappe.io/helpdesk
source: https://github.com/frappe/helpdesk
screenshots: [Ticket list, Ticket conversation, Ticket analytics, Knowledge base]
keywords: [helpdesk, support, tickets, customer service, SLA, knowledge base, Zendesk, Freshdesk]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: GUNICORN_WORKERS
    group: Server
    default: "2"
    description: >-
      How many web worker processes run.
  - name: GUNICORN_THREADS
    group: Server
    default: "4"
    description: >-
      Threads per web worker.
  - name: CLIENT_MAX_BODY_SIZE
    group: Server
    default: "50m"
    description: >-
      Largest upload nginx accepts, like 100m.
---

# Frappe Helpdesk

Frappe Helpdesk is a support desk for your team. Emails and the web form become tickets that agents assign, answer and close, with priorities, teams, service level agreements and canned responses. Customers follow their tickets in a portal and find answers in the knowledge base, and dashboards show response and resolution times. This app is Helpdesk on the Frappe framework with MariaDB, Redis, the workers and the scheduler inside.

## Features

- Tickets from email and a web form, with assignments and teams
- Service level agreements, priorities and escalations
- Canned responses, comments and saved views
- Knowledge base with categories and articles
- Customer portal to open and follow tickets
- Dashboards for response and resolution times

## How to use

1. Open the app and sign in as Administrator with the password from the CREDENTIALS box in the app's log.
2. Agents work at /helpdesk: add agents and teams under Admin settings.
3. Connect a support email account so incoming mail becomes tickets.

## Before you install

Helpdesk opens on your network right away; there is nothing to set first. The first start takes three to five minutes. Sign in as `Administrator` with the password from the CREDENTIALS box in the app's log, then go to `/helpdesk`. Connect an email account inside the app so mail becomes tickets. Back up the data and sites folders together.
