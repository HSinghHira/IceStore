---
site: https://github.com/l4rm4nd/VoucherVault
source: https://github.com/l4rm4nd/VoucherVault
screenshots: [Inventory, Dashboard]
keywords: [vouchers, gift cards, coupons, loyalty cards, wallet, expiry reminders, Stocard]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: DOMAIN
    group: Web
    default: "*"
    description: >-
      The host names VoucherVault answers to, comma separated. The default
      allows any.
  - name: SECURE_COOKIES
    group: Web
    default: "False"
    description: >-
      True marks cookies secure. Only use it behind HTTPS.
  - name: SESSION_COOKIE_AGE
    group: Web
    default: "30"
    description: >-
      Minutes until you are signed out.
  - name: SESSION_EXPIRE_AT_BROWSER_CLOSE
    group: Web
    default: "True"
    description: >-
      False keeps you signed in after the browser closes.
  - name: EXPIRY_THRESHOLD_DAYS
    group: Reminders
    default: "30"
    description: >-
      Days before expiry when the first reminder is sent.
  - name: EXPIRY_LAST_NOTIFICATION_DAYS
    group: Reminders
    default: "7"
    description: >-
      Days before expiry when the last reminder is sent.
  - name: OIDC_ENABLED
    group: Sign-in
    default: "False"
    description: >-
      True turns on OIDC sign-in. Set OIDC_RP_CLIENT_ID,
      OIDC_RP_CLIENT_SECRET and the OIDC_OP_* endpoints too.
  - name: DB_ENGINE
    group: Database
    default: "sqlite3"
    description: >-
      postgres uses your own PostgreSQL. Set POSTGRES_HOST, POSTGRES_PORT,
      POSTGRES_USER, POSTGRES_PASSWORD and POSTGRES_DB too.
---

# VoucherVault

VoucherVault keeps track of your vouchers, gift cards, coupons and loyalty cards. Save their codes and QR codes, see what they are worth and when they expire, share them with family, and get a reminder before they run out.

## Features

- Vouchers, gift cards, coupons and loyalty cards
- Codes shown as QR codes or barcodes
- Value, balance and transaction history
- Expiry reminders through Apprise (email, Telegram and more)
- Share items with other users
- Works offline on your phone as a web app
- Several users and OIDC sign-in
- Redis inside for the reminders

## How to use

1. Open the app log and find the CREDENTIALS box.
2. Sign in as admin with that password.
3. Press New to add your first gift card or voucher.

## Before you install

VoucherVault makes the admin account with its own password on the first start. Find it in the CREDENTIALS box in the app log.
