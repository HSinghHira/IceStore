---
site: https://www.yaffa.cc
source: https://github.com/kantorge/yaffa
screenshots: [Dashboard]
keywords: [finance, budget, money, expenses, investments, planning, Firefly III]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: APP_URL
    group: Web
    default: "http://localhost"
    description: >-
      The address of YAFFA, used in emails.
  - name: APP_LOCALE
    group: Web
    default: "en"
    description: >-
      The default language.
  - name: REGISTERED_USER_LIMIT
    group: Accounts
    default: "1"
    description: >-
      How many accounts can be made.
  - name: EMAIL_VERIFICATION_REQUIRED
    group: Accounts
    default: "FALSE"
    description: >-
      TRUE makes new users confirm their email.
  - name: ADMIN_EMAIL
    group: Accounts
    default: ""
    description: >-
      The admin email, for notices.
  - name: MAIL_MAILER
    group: Email
    default: "log"
    description: >-
      smtp to send emails.
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      Your mail server.
  - name: MAIL_PORT
    group: Email
    default: ""
    description: >-
      The mail server port.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      The mail server user name.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      The mail server password.
  - name: MAIL_FROM_ADDRESS
    group: Email
    default: "info@yaffa.test"
    description: >-
      The address emails come from.
  - name: SANCTUM_STATEFUL_DOMAINS
    group: Web
    default: "*"
    description: >-
      Addresses whose pages may call the API with the sign-in cookie. *
      allows any.
  - name: LOG_LEVEL
    group: Logs
    default: "error"
    description: >-
      debug for more detail in the log.
---

# YAFFA

YAFFA (Yet Another Free Financial Application) tracks your accounts, spending and investments, and plans ahead. Schedule recurring transactions and budgets, and see where your money goes and where it is headed in reports.

## Features

- Accounts in many currencies
- Scheduled and recurring transactions
- Budgets and long-term plans
- Investments with prices
- Reports and a dashboard
- Receipts read from email or files, with optional AI

## How to use

1. Open YAFFA and click Register.
2. Make your account and pick your currency and starting data.
3. Add your accounts, then your transactions.

## Before you install

Make your account right after the install; by default only one account can be made. YAFFA, MariaDB, Redis and the scheduler run in one container.
