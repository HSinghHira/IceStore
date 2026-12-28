---
site: https://usesecuro.com
source: https://github.com/securo-finance/securo
screenshots: [Dashboard, Dark theme]
keywords: [personal finance, budget, expenses, net worth, bank sync, Firefly III, Actual Budget, YNAB]
variables:
  - name: REGISTRATION_ENABLED
    group: Accounts
    default: ""
    description: >-
      false stops new sign-ups after your account exists.
  - name: SIMPLEFIN_ENABLED
    group: Bank sync
    default: "false"
    description: >-
      true turns on SimpleFIN bank connections.
  - name: PLUGGY_CLIENT_ID
    group: Bank sync
    default: ""
    description: >-
      Pluggy client ID for Brazilian bank connections.
  - name: PLUGGY_CLIENT_SECRET
    group: Bank sync
    default: ""
    description: >-
      Pluggy client secret.
  - name: ENABLE_BANKING_APP_ID
    group: Bank sync
    default: ""
    description: >-
      Enable Banking application ID for European bank connections.
  - name: OPENEXCHANGERATES_APP_ID
    group: Currencies
    default: ""
    description: >-
      Open Exchange Rates app ID for exchange rates.
  - name: AGENTS_ENABLED
    group: AI
    default: "false"
    description: >-
      true turns on the AI agents.
  - name: OIDC_ENABLED
    group: Sign-in
    default: "false"
    description: >-
      true turns on OpenID Connect sign-in.
  - name: OIDC_DISCOVERY_URL
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect discovery address.
  - name: OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect client ID.
  - name: OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect client secret.
  - name: OIDC_REDIRECT_URI
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect redirect address.
  - name: LOCAL_AUTH_ENABLED
    group: Sign-in
    default: "true"
    description: >-
      false hides email and password sign-in.
---

# Securo

Securo is a self-hosted personal finance app. Track bank accounts, credit cards and investments in one place, import statements or connect banks through Pluggy, SimpleFIN or Enable Banking, categorize transactions with rules, plan budgets and recurring bills, and follow your net worth and goals over time. It supports many currencies, family workspaces, attachments on transactions and optional AI agents that answer questions about your money.

## Features

- Accounts, cards, loans and investments in one place
- Bank sync via Pluggy, SimpleFIN or Enable Banking
- Rules, categories, tags and budgets
- Recurring bills, goals and net worth history
- Multi-currency with exchange rates
- Workspaces for families and optional AI agents

## How to use

1. Open the app and create your account.
2. Add your accounts, then import statements or connect a bank.
3. Set up categories, rules and budgets.

## Before you install

Replace [ZIMAOS-IP-ADDRESS] in FRONTEND_URL with your ZimaOS IP address before you install. Create your account right after installing. The first account is the admin.
