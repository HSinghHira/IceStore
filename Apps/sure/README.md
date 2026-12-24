---
site: https://github.com/we-promise/sure
source: https://github.com/we-promise/sure
screenshots: [Dashboard]
keywords: [personal finance, net worth, budget, investments, money, Maybe, Actual Budget, Firefly III]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: OPENAI_ACCESS_TOKEN
    group: AI assistant
    default: ""
    description: >-
      OpenAI API key for the assistant.
  - name: OPENAI_URI_BASE
    group: AI assistant
    default: ""
    description: >-
      Address of an OpenAI compatible server.
  - name: OPENAI_MODEL
    group: AI assistant
    default: ""
    description: >-
      Model name for the assistant.
  - name: SECRET_KEY_BASE
    group: Secrets
    default: ""
    description: >-
      Made on the first start. Keep it with your backups.
---

# Sure

Sure is a community fork of the Maybe personal finance app. Track all your accounts, investments and property in one place, categorise transactions, set budgets and watch your net worth over time. PostgreSQL and Redis run inside the app.

## Features

- Accounts, investments, loans and property
- Net worth over time
- Budgets and categories with rules
- CSV imports
- Optional AI assistant for your finances

## How to use

1. Open Sure from the your dashboard.
2. Create your account on the first page.
3. Add your accounts, then import or enter transactions.

## Before you install

Create your account right after the install. The database, uploads and Sure's secret key are kept in the app's data folder. The AI assistant is optional and needs `OPENAI_ACCESS_TOKEN`.
