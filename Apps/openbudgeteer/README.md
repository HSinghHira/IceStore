---
site: https://theaxelander.github.io
source: https://github.com/TheAxelander/OpenBudgeteer
screenshots: [Buckets, Transactions, Reports, Accounts]
keywords: [budget, budgeting, envelope budgeting, personal finance, money, expenses, YNAB, Buckets]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: APPSETTINGS_AUTH_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The sign-in password. Leave it out to use the one made on the first start (shown in the CREDENTIALS box).
  - name: APPSETTINGS_AUTH_USERNAME
    group: Sign-in
    default: "admin"
    description: >-
      The sign-in user name.
  - name: APPSETTINGS_AUTH_ENABLED
    group: Sign-in
    default: "true"
    description: >-
      Set to false to turn the sign-in page off. Only do this if nobody else can reach the app.
  - name: APPSETTINGS_AUTH_SESSION_DAYS
    group: Sign-in
    default: "7"
    description: >-
      How many days you stay signed in.
  - name: APPSETTINGS_CULTURE
    group: Display
    default: "en-US"
    description: >-
      Language and number and date format, like en-GB, de-DE or fr-FR.
---

# OpenBudgeteer

OpenBudgeteer is a budgeting app built on the bucket principle, inspired by YNAB. You put your money into buckets for rent, food or savings, import your bank transactions and see how much is left in each bucket. PostgreSQL runs inside the app.

## Features

- Buckets for every expense and saving goal, grouped as you like
- Import bank transactions from CSV files
- Rules that sort transactions into buckets for you
- Monthly reports and charts
- Several bank accounts in one budget

## How to use

1. Open OpenBudgeteer from your dashboard.
2. Sign in as admin with the password from the app's logs.
3. Add your bank accounts, create buckets, then import your transactions.

## Before you install

Nothing needs to be set. On the first start the app makes a sign-in password and shows it in the app's logs, in the box marked CREDENTIALS (user name admin). PostgreSQL runs inside the app and keeps everything in the app's data folder. More settings are in the Variables tab; add them in the app settings.
