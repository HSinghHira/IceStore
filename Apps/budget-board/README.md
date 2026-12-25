---
site: https://budgetboard.net/
source: https://github.com/teelur/budget-board
keywords: [budget, personal finance, spending, money, transactions, Mint, YNAB, Actual Budget]
screenshots: [Dashboard, Budgets, Trends]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: DISABLE_NEW_USERS
    group: Accounts
    default: "false"
    description: >-
      Set to true to stop new sign-ups.
  - name: SYNC_INTERVAL_HOURS
    group: Sync
    default: "8"
    description: >-
      How often bank sync runs, in hours.
  - name: DISABLE_AUTO_SYNC
    group: Sync
    default: "false"
    description: >-
      Set to true to only sync when you press the button.
  - name: EMAIL_SMTP_HOST
    group: Email
    default: ""
    description: >-
      SMTP server for password reset emails.
  - name: EMAIL_SMTP_PORT
    group: Email
    default: "587"
    description: >-
      SMTP port.
  - name: EMAIL_SENDER
    group: Email
    default: ""
    description: >-
      Address emails come from.
  - name: EMAIL_SENDER_USERNAME
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: EMAIL_SENDER_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: LOG_LEVEL
    group: Server
    default: "Information"
    description: >-
      How much the server writes to the log.
---

# Budget Board

Budget Board is a simple app for tracking monthly spending and working towards money goals, made as a home for people who used Mint. Add your accounts, import or sync transactions, set budgets and watch your trends. PostgreSQL runs inside the app.

## Features

- Accounts, assets and transactions in one place
- Monthly budgets by category
- CSV import and bank sync with SimpleFIN or LunchFlow
- Rules and automatic categories
- Goals and trend charts, two-step sign-in

## How to use

1. Open Budget Board and make your account.
2. Add your accounts, then import a CSV or connect SimpleFIN.
3. Set up your budgets and goals.

## Before you install

Make your account on the first visit. When everyone has an account, set `DISABLE_NEW_USERS` to `true`. Bank sync uses SimpleFIN or LunchFlow, which you sign up for separately.
