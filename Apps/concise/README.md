---
source: https://github.com/Observe-1/concise
keywords: [net worth, finance, wealth, investments, budget, portfolio, Ghostfolio, money]
variables:
  - name: PRICE_PROVIDER
    group: Prices
    default: "real"
    description: >-
      real fetches live prices from Yahoo Finance. simulated works
      offline.
  - name: SESSION_TTL_HOURS
    group: Sign-in
    default: "336"
    description: >-
      How long a sign-in lasts, in hours.
  - name: LOGIN_RATE_LIMIT
    group: Sign-in
    default: "10"
    description: >-
      Sign-in tries per address per 15 minutes.
  - name: TRUSTED_ORIGINS
    group: Network
    default: ""
    description: >-
      Other addresses you open Concise at, like
      https://money.example.com.
  - name: TRUST_PROXY
    group: Network
    default: "0"
    description: >-
      Set 1 behind one reverse proxy.
  - name: LOG_LEVEL
    group: Other
    default: "info"
    description: >-
      error, warn, info or debug.
---

# Concise

Concise is a small personal finance tracker that shows what you own and owe in one place. Add bank accounts, investments, property and debts, record balances over time, get live share prices from Yahoo Finance, and follow your net worth on clean charts. It makes its own backups and keeps your data on your server.

## Features

- Net worth over time
- Accounts, investments, property and debts
- Live share prices
- Charts and history
- Automatic backups
- Accounts with sign-in

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8750 and make your account.
2. Add your accounts and their balances.
3. Check your net worth on the dashboard.

## Before you install

More settings are in the Variables tab; add them in the app settings.
