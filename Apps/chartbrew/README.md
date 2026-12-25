---
site: https://chartbrew.com/
source: https://github.com/chartbrew/chartbrew
keywords: [dashboards, charts, reporting, analytics, business intelligence, Metabase, Grafana, Looker]
screenshots: [Chart Studio, Report themes, Map charts]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: CB_RESTRICT_SIGNUP
    group: Accounts
    default: ""
    description: >-
      Set to true to stop new people from making accounts after yours.
  - name: CB_RESTRICT_TEAMS
    group: Accounts
    default: ""
    description: >-
      Set to true so only the owner can make new teams.
  - name: CB_ADMIN_MAIL
    group: Email
    default: ""
    description: >-
      The email address that gets admin notices.
  - name: CB_MAIL_HOST
    group: Email
    default: ""
    description: >-
      Your mail server
  - name: CB_MAIL_PORT
    group: Email
    default: "465"
    description: >-
      The mail server port.
  - name: CB_MAIL_SECURE
    group: Email
    default: "true"
    description: >-
      Set to false if your mail server does not use SSL on that port.
  - name: CB_MAIL_USER
    group: Email
    default: ""
    description: >-
      The user name for your mail server.
  - name: CB_MAIL_PASS
    group: Email
    default: ""
    description: >-
      The password for your mail server.
  - name: CB_GOOGLE_CLIENT_ID
    group: Integrations
    default: ""
    description: >-
      Google OAuth client ID
  - name: CB_GOOGLE_CLIENT_SECRET
    group: Integrations
    default: ""
    description: >-
      Google OAuth client secret.
  - name: CB_OPENAI_API_KEY
    group: AI
    default: ""
    description: >-
      Your OpenAI API key
  - name: CB_OPENAI_MODEL
    group: AI
    default: ""
    description: >-
      The OpenAI model the assistant uses.
  - name: CB_ALLOW_PRIVATE_NETWORK_CALLS
    group: Connections
    default: "true"
    description: >-
      Set to false to block connections to addresses on your own network.
---

# Chartbrew

Chartbrew connects to your databases and APIs (PostgreSQL, MySQL, MongoDB, Firestore, REST APIs, Google Analytics, Stripe and more) and turns the data into live charts and dashboards. Share a dashboard with a link, embed charts in other sites, and get alerts when a number changes. PostgreSQL and Redis run inside this one app.

## Features

- Charts from SQL, MongoDB, REST APIs and many services
- Dashboards with filters and auto refresh
- Share dashboards with a link or embed charts
- Alerts when data goes above or below a limit
- Teams with roles and access control

## How to use

1. Open the app and make your account. The first account is the owner.
2. Add a data connection, like a database or an API.
3. Make a chart from it and put it on a dashboard.

## Before you install

Chartbrew can connect to databases and services on your own network. Set CB_ALLOW_PRIVATE_NETWORK_CALLS to false if you share the app with people you don't trust.
