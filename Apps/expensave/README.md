---
site: https://github.com/algirdasc/expensave
source: https://github.com/algirdasc/expensave
screenshots: [Calendar, Add an expense, Reports, Light theme]
keywords: [expenses, budget, money, family, finance, calendar, spending]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: LOCALE
    group: Look
    default: "en"
    description: >-
      The language and number format, like en, lt or de.
  - name: MAILER_DSN
    group: Email
    default: "smtp://localhost"
    description: >-
      Your mail server for password resets, like
      smtp://user:pass@mail.example.com:587.
  - name: MAILER_FROM
    group: Email
    default: "no-reply@expensave.local"
    description: >-
      The address emails come from.
  - name: FRONTEND_URL
    group: Email
    default: "http://localhost:18002"
    description: >-
      The address in links inside emails. Use
      http://[ZIMAOS-IP-ADDRESS]:7405 and replace [ZIMAOS-IP-ADDRESS] with
      your ZimaOS IP address.
---

# Expensave

Expensave is a simple expense tracker for you and your family. Add spending and income on a calendar, share calendars with others, sort by category and see where the money goes in reports.

## Features

- Expenses and income on a calendar
- Shared calendars for the whole family
- Categories and monthly budgets
- Reports with charts
- Imports from bank statements
- Works well on phones

## How to use

1. Open Expensave and click Register to make your account.
2. Add your first expense on the calendar.
3. When everyone has an account, set REGISTRATION_DISABLED to yes.

## Before you install

Nothing needs to be set. This is an all-in-one build: Expensave and its MariaDB run in one container. Sign-up is open at first; register your accounts, then set `REGISTRATION_DISABLED=yes`.
