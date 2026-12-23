---
site: https://monetr.app
source: https://github.com/monetr/monetr
screenshots: [Transactions]
keywords: [budget, finance, money, bills, savings, YNAB, Actual]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: MONETR_ALLOW_SIGN_UP
    group: Accounts
    default: "true"
    description: >-
      false stops new sign-ups.
  - name: MONETR_SERVER_EXTERNAL_URL
    group: Web
    default: ""
    description: >-
      The public address of monetr, like https://money.example.com.
  - name: MONETR_PROOF_OF_WORK_ENABLED
    group: Security
    default: ""
    description: >-
      The sign-up and sign-in puzzle. Empty: on when
      MONETR_SERVER_EXTERNAL_URL is https, off otherwise, because it needs
      https.
  - name: MONETR_EMAIL_ENABLED
    group: Email
    default: "false"
    description: >-
      true turns on emails.
  - name: MONETR_EMAIL_DOMAIN
    group: Email
    default: ""
    description: >-
      The domain emails come from.
  - name: MONETR_EMAIL_SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server.
  - name: MONETR_EMAIL_SMTP_PORT
    group: Email
    default: ""
    description: >-
      The mail server port.
  - name: MONETR_EMAIL_SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      The mail server user name.
  - name: MONETR_EMAIL_SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      The mail server password.
  - name: MONETR_PLAID_CLIENT_ID
    group: Plaid
    default: ""
    description: >-
      Your Plaid client ID, for bank sync through Plaid.
  - name: MONETR_PLAID_CLIENT_SECRET
    group: Plaid
    default: ""
    description: >-
      Your Plaid secret.
  - name: MONETR_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug for more detail in the log.
---

# monetr

monetr is a budgeting app built around your pay cycle. Set money aside for recurring expenses and savings goals each payday, and always see what is really free to spend. Connect your bank through SimpleFIN, Lunch Flow or Plaid, or track by hand.

## Features

- Free-to-use balance after bills and goals
- Expenses and goals funded each payday
- Funding schedules that match your pay
- Bank sync with SimpleFIN, Lunch Flow or Plaid
- Manual accounts and file imports
- Recurring transaction detection

## How to use

1. Open monetr and click Sign Up.
2. Make your account.
3. Pick how to add your bank, or start with a manual budget.

## Before you install

Make your account right after the install, then turn off sign-ups with `MONETR_ALLOW_SIGN_UP=false`. monetr and PostgreSQL run in one container. Its sign-in puzzle needs https, so it is off while monetr runs on plain http.
