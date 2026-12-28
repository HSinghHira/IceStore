---
site: https://foodcoops.net
source: https://github.com/foodcoops/foodsoft
keywords: [food cooperative, food coop, group orders, ordering, members, cooperative, shop]
variables:
  - name: SMTP_ADDRESS
    group: Email
    default: ""
    description: >-
      SMTP server for emails to members.
  - name: SMTP_PORT
    group: Email
    default: ""
    description: >-
      SMTP port, for example 587.
  - name: SMTP_USER_NAME
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: SMTP_DOMAIN
    group: Email
    default: ""
    description: >-
      Domain for the HELO greeting.
  - name: SMTP_AUTHENTICATION
    group: Email
    default: ""
    description: >-
      SMTP sign-in method (plain, login or cram_md5).
  - name: SMTP_ENABLE_STARTTLS_AUTO
    group: Email
    default: ""
    description: >-
      true uses STARTTLS when the server offers it.
  - name: RAILS_FORCE_SSL
    group: Network
    default: "false"
    description: >-
      true sends every visitor to https. Set it only when a reverse proxy with
      HTTPS is in front of Foodsoft.
  - name: SECRET_KEY_BASE
    group: Security
    default: ""
    description: >-
      Key that signs sessions. Blank uses the one made on the first start.
---

# Foodsoft

Foodsoft helps food cooperatives run their shop. Members order from suppliers' article lists in group orders, the cooperative balances what arrived, and each member's account is charged. Manage suppliers, articles and stock, plan tasks and shifts, send messages to members and keep the finances in order. It is used by food cooperatives in Germany, the Netherlands and beyond.

## Features

- Group orders from supplier article lists
- Balancing of deliveries and member accounts
- Stock articles and inventory
- Tasks, shifts and workgroups
- Messages and a wiki for members
- Finances, invoices and bank import

## How to use

1. Open Foodsoft and sign in as admin with the password from the app's log or the data folder.
2. Under Administration, set your cooperative's name and address, and add members.
3. Add suppliers and articles, then open an order for your members.

## Before you install

Sign in with the user name admin. The first password is made on the first start, shown in the app's log and saved in /DATA/AppData/foodsoft/data/secrets.env as ADMIN_PASSWORD. Emails are not sent until you set SMTP settings in the app settings.
