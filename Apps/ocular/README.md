---
site: https://ocularbudget.org
source: https://github.com/simonwep/ocular
screenshots: [Dashboard, Expenses]
keywords: [budget, budgeting, personal finance, expenses, income, money planner, YNAB, spreadsheet]
variables:
  - name: GENESIS_JWT_SECRET
    group: Sign-in
    default: ""
    description: >-
      The secret that signs sign-ins. It is made on first start and kept in
      the data folder (icestore/jwt_secret). Set your own only if you need
      to; changing it signs everyone out.
  - name: GENESIS_JWT_TOKEN_EXPIRATION
    group: Sign-in
    default: "60"
    description: >-
      How long a sign-in lasts, in minutes.
  - name: GENESIS_JWT_COOKIE_ALLOW_HTTP
    group: Sign-in
    default: "true"
    description: >-
      Set to false once Ocular is only used over https (behind a reverse
      proxy). With false, sign-in over plain http stops working.
  - name: GENESIS_LOGIN_MAX_ATTEMPTS
    group: Sign-in
    default: "5"
    description: >-
      Wrong passwords allowed before an account is locked for a while.
  - name: GENESIS_LOGIN_LOCKOUT_DURATIONS
    group: Sign-in
    default: 1m,5m,15m,30m,1h
    description: >-
      How long each lock lasts, one after the other.
  - name: GENESIS_CREATE_USERS
    group: Accounts
    default: ""
    description: >-
      More accounts to make on start, like admin!:password1,anna:password2
      (a ! after the name makes an admin). When set, ADMIN_USERNAME and
      ADMIN_PASSWORD are not used. Users that already exist are left alone.
  - name: GENESIS_USERNAME_PATTERN
    group: Accounts
    default: ^[\w]{0,32}$
    description: >-
      The rule user names must match, as a regular expression.
  - name: GENESIS_DATA_MAX_SIZE
    group: Storage
    default: "512"
    description: >-
      The most data each user can save, in KB.
  - name: GENESIS_KEYS_PER_USER
    group: Storage
    default: "2"
    description: >-
      How many separate data stores each user may have.
---

# Ocular

Ocular is a budget planner. Lay out your income and expenses month by month for the year, in groups you make yourself, and see at a glance where your money goes and how much is left.

## Features

- Plan every month of the year in one table
- Your own groups and categories of income and expenses
- Charts and a yearly summary
- Several years side by side
- Accounts for each person in your home, made by the admin
- Import and export your data; works offline as an app

## How to use

1. Find the admin password in the app's logs, in the box marked CREDENTIALS.
2. Open Ocular from your dashboard and sign in as `admin`.
3. Add your income and expenses for each month.

## Before you install

Leave `ADMIN_PASSWORD` empty to get a random password, shown in the app's logs in the box marked CREDENTIALS and saved in `/DATA/AppData/ocular/data/icestore/admin_password`, or type your own. It only sets up the first account; change it later in Ocular's tools menu. The sign-in secret is made for this install on first start. Upstream sets the sign-in cookie to https only; this version allows plain http so it works on your home network at `http://[ZIMAOS-IP-ADDRESS]:7344`. If you put Ocular behind an https reverse proxy, add `GENESIS_JWT_COOKIE_ALLOW_HTTP=false`. Every other setting is optional and listed in the Variables tab; add one in the app settings to change it. The first start takes a few seconds.
