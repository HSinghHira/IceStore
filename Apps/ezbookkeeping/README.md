---
source: https://github.com/mayswind/ezbookkeeping
keywords: [personal finance, bookkeeping, budget, expenses, accounting, money]
screenshots: [Desktop pages, Phone pages]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: EBK_USER_ENABLE_REGISTER
    group: Sign-up
    default: "true"
    description: >-
      false turns off sign-up after your accounts exist.
  - name: EBK_SECURITY_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The signing key. Empty uses the one made on the first
      start.
  - name: EBK_SERVER_DOMAIN
    group: General
    default: "localhost"
    description: >-
      Your domain or ZimaOS IP, used in links in emails.
  - name: EBK_SERVER_ROOT_URL
    group: General
    default: ""
    description: >-
      The full address people open, like http://[ZIMAOS-IP-
      ADDRESS]:7197/ (for email links and OAuth).
  - name: EBK_SECURITY_TRUSTED_PROXIES
    group: Security
    default: ""
    description: >-
      Reverse proxy addresses (CIDR) to read real client IPs
      from.
  - name: EBK_MAIL_ENABLE_SMTP
    group: Email
    default: "false"
    description: >-
      true sends email (password resets).
  - name: EBK_MAIL_SMTP_HOST
    group: Email
    default: ""
    description: >-
      SMTP server and port, like smtp.example.com:587.
  - name: EBK_MAIL_SMTP_USER
    group: Email
    default: ""
    description: >-
      SMTP user.
  - name: EBK_MAIL_SMTP_PASSWD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: EBK_MAIL_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      Sender address.
  - name: EBK_AUTH_ENABLE_OAUTH2_AUTH
    group: Sign-in
    default: "false"
    description: >-
      true turns on sign-in with OAuth 2 / OIDC.
  - name: EBK_AUTH_ENABLE_TWO_FACTOR
    group: Sign-in
    default: "true"
    description: >-
      false turns off two-factor sign-in.
  - name: EBK_MCP_ENABLE_MCP
    group: AI
    default: "false"
    description: >-
      true turns on the MCP server so AI assistants can read
      your books.
  - name: EBK_LOG_LEVEL
    group: Advanced
    default: "info"
    description: >-
      Log level: debug, info, warn, error.
---

# ezBookkeeping

ezBookkeeping is a light, self-hosted app for your personal or family money. Record income, expenses and transfers across many accounts and currencies, sort them with categories and tags, and see where your money goes with charts, trends, a calendar heatmap and an insights explorer. It has a desktop page and a phone page you can add to your home screen.

## Features

- Accounts, categories, tags and many currencies
- Charts, trends, asset reports and an insights explorer
- Scheduled and template transactions
- Import from CSV, OFX, QIF, Firefly III and others; export to CSV
- Two-factor sign-in and optional OIDC
- Phone layout you can add to your home screen

## How to use

1. Open the app and create an account.
2. Add your accounts (bank, cash, cards).
3. Record transactions and watch the charts.

## Before you install

No default login: open the page and sign up, then turn sign-up off with EBK_USER_ENABLE_REGISTER=false.
