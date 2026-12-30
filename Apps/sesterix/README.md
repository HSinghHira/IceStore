---
source: https://github.com/Aschefr/Sesterix
screenshots: [Cockpit, History, Budgets]
keywords: [bookkeeping, accounting, association, club, treasurer, budget, finance, bank]
variables:
  - name: SESTERIX_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      A password that protects the whole app. Empty leaves it
      open.
---

# Sesterix

Sesterix keeps the accounts of a household, a club or an association. Record income and spending, import bank statements or fetch them from your bank, sort them into categories and budgets, attach receipts, and print reports for the general meeting. Each member picks their profile when they open it.

## Features

- Income and spending
- Bank statement import
- Categories and budgets
- Receipts attached to entries
- Reports
- Setup wizard

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8771.
2. Follow the setup wizard for your association.
3. Add your accounts and first entries.

## Before you install

Sesterix has no password by default. Set SESTERIX_PASSWORD in the app settings to protect it. More settings are in the Variables tab; add them in the app settings.
