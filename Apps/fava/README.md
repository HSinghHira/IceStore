---
site: https://beancount.github.io/fava/
source: https://github.com/beancount/fava
keywords: [accounting, beancount, plain text accounting, budget, double entry, finance, ledger, GnuCash, YNAB]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: BEANCOUNT_FILE
    group: Ledger
    default: "/data/main.beancount"
    description: >-
      Path of the ledger to open, inside /data. Several files can be
      listed with spaces.
  - name: FAVA_READ_ONLY
    group: Features
    default: "false"
    description: >-
      Set to true to turn off the editor and every change from the web
      page.
---

# Fava

Fava is a web interface for Beancount, where your money is kept in a plain text file of double-entry transactions. Fava turns that file into balance sheets, income statements, charts, budgets and a built-in editor.

## Features

- Balance sheet, income statement and trial balance
- Charts of net worth, income and expenses over time
- Query editor and journal with filters
- Built-in editor for your ledger file
- Import bank statements with importers

## How to use

1. Open Fava from the your dashboard.
2. Open the Editor and add your accounts and transactions.
3. Look at the reports and charts as you go.

## Before you install

On the first start an example ledger is made at `/DATA/AppData/fava/data/main.beancount`; edit it in Fava's Editor or put your own ledger there. To use another file, set `BEANCOUNT_FILE` in the app settings (Variables tab). Fava has no sign-in, so everyone on your network can open it.
