---
source: https://github.com/johnrbrady/byb-budget
keywords: [budget, envelope budgeting, personal finance, household, YNAB, Goodbudget, expenses]
variables:
  - name: BYB_SESSION_TTL_HOURS
    group: Sign-in
    default: "720"
    description: >-
      How many hours a sign-in lasts.
  - name: BYB_API_KEY
    group: Integrations
    default: ""
    description: >-
      A key that lets n8n or other tools use the BYB! API.
  - name: BYB_WEBHOOK_URL
    group: Integrations
    default: ""
    description: >-
      An address BYB! calls after each reconcile.
---

# BYB! Budget

BYB! (Ban' Yuh Belly) Budget is a private envelope budget for a household. Every expense category is an envelope with a monthly fill. Add income in one step, reconcile at the end of the month, set up recurring bills and see net worth and spending reports. Money is kept in whole cents, so totals always add up.

## Features

- Envelopes with monthly fills for every spending category
- One flow for all income, and a month-end reconcile
- Weekly, fortnightly and monthly recurring rules
- Net worth, summary and spending reports, with XLSX export
- Several users with their own sign-in and roles
- Webhook and API key for n8n and other automation

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8454 in your browser.
2. On the first-run screen, pick the owner name, a password, your currency and time zone.
3. Add your envelopes, then add your first income.

## Before you install

The first person to open the page sets up the owner account. Do it right after you install. More settings are in the Variables tab; add them in the app settings.
