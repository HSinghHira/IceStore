---
site: https://github.com/eitchtee/WYGIWYH
source: https://github.com/eitchtee/WYGIWYH
screenshots: [Monthly view, Net worth, Yearly overview, All transactions]
keywords: [personal finance, money tracker, budget, expenses, multi currency, Actual Budget, Firefly III, YNAB]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ADMIN_PASSWORD
    group: First account
    default: ""
    description: >-
      Password of the first account. Leave empty for a random one.
  - name: HTTPS_ENABLED
    group: General
    default: "false"
    description: >-
      Set true when you open it over https.
  - name: ENABLE_SOFT_DELETE
    group: General
    default: "false"
    description: >-
      Keep deleted transactions for a while.
  - name: KEEP_DELETED_ENTRIES_FOR
    group: General
    default: "365"
    description: >-
      Days to keep deleted transactions when soft delete is on.
  - name: CHECK_FOR_UPDATES
    group: General
    default: "true"
    description: >-
      Look for new versions.
  - name: WEB_THREADS
    group: Performance
    default: "4"
    description: >-
      Threads of the web server.
  - name: TASK_WORKERS
    group: Performance
    default: "1"
    description: >-
      Background task workers.
  - name: OIDC_CLIENT_NAME
    group: Single sign-on
    default: ""
    description: >-
      Name of the OpenID Connect provider on the sign-in page.
  - name: OIDC_CLIENT_ID
    group: Single sign-on
    default: ""
    description: >-
      OpenID Connect client id.
  - name: OIDC_CLIENT_SECRET
    group: Single sign-on
    default: ""
    description: >-
      OpenID Connect client secret.
  - name: OIDC_SERVER_URL
    group: Single sign-on
    default: ""
    description: >-
      OpenID Connect server address.
---

# WYGIWYH

WYGIWYH (What You Get Is What You Have) tracks your money month by month: what came in, what went out and what is left, with no budgets to fill in. It handles many currencies and accounts, recurring transactions, installments and imports. PostgreSQL runs inside the app.

## Features

- Monthly view of income, expenses and what is left
- Many accounts and currencies, with exchange rates
- Recurring transactions and installment plans
- Import from CSV, JSON and other apps
- Dollar cost averaging tracker and handy calculators

## How to use

1. Open WYGIWYH from the your dashboard.
2. Sign in with the email and password in the CREDENTIALS banner of the app's logs.
3. Add your accounts and currencies, then your first transactions.

## Before you install

The first account and its password are made on the first start and shown in the CREDENTIALS banner in the app's logs; set `ADMIN_EMAIL` to use your own email. `URL` must be the address you open WYGIWYH at, like `http://192.168.1.20:7736`, or forms are refused.
