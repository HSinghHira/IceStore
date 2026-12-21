---
source: https://github.com/econumo/econumo
keywords: [budget, budgeting, family budget, personal finance, money, YNAB]
screenshots: [Family budget]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ECONUMO_URL
    group: Web
    default: ""
    description: >-
      The address people use, like http://[ZIMAOS-IP-
      ADDRESS]:7240. Needed for single sign-on and emails.
  - name: ECONUMO_CURRENCY_BASE
    group: Currencies
    default: "USD"
    description: >-
      Your main currency.
  - name: OPEN_EXCHANGE_RATES_TOKEN
    group: Currencies
    default: ""
    description: >-
      Open Exchange Rates token for exchange rates.
  - name: ECONUMO_CURRENCY_UPDATE_INTERVAL
    group: Currencies
    default: "1"
    description: >-
      Days between exchange rate updates (1 to 31).
  - name: MAILER_DSN
    group: Email
    default: ""
    description: >-
      Mail server, like smtp://user:pass@smtp.example.com:587?
      from=Econumo%20%3Cme@example.com%3E.
  - name: ECONUMO_IMPORT_SIMPLEFIN
    group: Import
    default: "true"
    description: >-
      Show bank sync through SimpleFIN Bridge.
  - name: ECONUMO_IMPORT_BRIDGES
    group: Import
    default: ""
    description: >-
      Your own bank bridges as Name=URL, comma separated.
  - name: ECONUMO_OIDC_ISSUER_URL
    group: Sign-in
    default: ""
    description: >-
      Address of your OIDC sign-in provider.
  - name: ECONUMO_OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Client ID from your sign-in provider.
  - name: ECONUMO_OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Client secret from your sign-in provider.
  - name: ECONUMO_OIDC_NAME
    group: Sign-in
    default: "SSO"
    description: >-
      Name on the sign-in button.
  - name: ECONUMO_PASSWORD_LOGIN
    group: Sign-in
    default: "true"
    description: >-
      Allow signing in with a password.
  - name: ECONUMO_CHECK_UPDATES
    group: Advanced
    default: "true"
    description: >-
      Daily check for new releases.
  - name: ECONUMO_LOG_LEVEL
    group: Advanced
    default: "info"
    description: >-
      How much the app writes to its log.
---

# Econumo

Econumo is a budgeting app built for sharing. Plan and track money together with your family or friends: share accounts and budgets, keep an envelope-style budget month by month, follow savings goals and use several currencies. It runs as one small program with a SQLite database.

## Features

- Shared accounts and budgets
- Monthly budget and plan views
- Savings funds and goals
- Many currencies with exchange rates
- Bank import through SimpleFIN or your own bridges
- Single sign-on with OIDC

## How to use

1. Open the app and sign up for an account.
2. Add your accounts and make a budget.
3. Invite family or friends to share accounts and budgets.

## Before you install


