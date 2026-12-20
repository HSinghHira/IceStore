---
site: https://ihatemoney.org
source: https://github.com/spiral-project/ihatemoney
keywords: [expense sharing, split bills, shared expenses, roommates, trips, Splitwise]
screenshots: [Start page]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SECRET_KEY
    group: Security
    default: ""
    description: >-
      Key that signs sign-ins. Leave blank: one is made on first start and
      kept in the database folder.
  - name: ACTIVATE_ADMIN_DASHBOARD
    group: Admin
    default: "False"
    description: >-
      True turns on the admin dashboard at /dashboard, which lists every
      project. Needs ADMIN_PASSWORD.
  - name: ADMIN_PASSWORD
    group: Admin
    default: ""
    description: >-
      Hashed admin password. Make it with: docker exec -it ihatemoney
      ihatemoney generate_password_hash
  - name: SHOW_ADMIN_EMAIL
    group: Admin
    default: "True"
    description: >-
      Show the sender email address on the home page.
  - name: ENABLE_CAPTCHA
    group: Admin
    default: "False"
    description: >-
      Ask a simple question when someone makes a project, to stop bots.
  - name: LEGAL_LINK
    group: Admin
    default: ""
    description: >-
      A link to your terms or privacy page, shown in the footer.
  - name: MAIL_SERVER
    group: Email
    default: "localhost"
    description: >-
      SMTP server for invites and password reminders.
  - name: MAIL_PORT
    group: Email
    default: "25"
    description: >-
      SMTP port.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: MAIL_USE_TLS
    group: Email
    default: "False"
    description: >-
      True to use STARTTLS.
  - name: MAIL_USE_SSL
    group: Email
    default: "False"
    description: >-
      True to use SSL from the start.
  - name: MAIL_DEFAULT_SENDER
    group: Email
    default: "Budget manager <admin@example.com>"
    description: >-
      The From address on emails.
  - name: APPLICATION_ROOT
    group: Address
    default: "/"
    description: >-
      Set a sub path like /money when a reverse proxy serves the app there.
  - name: SQLALCHEMY_DATABASE_URI
    group: Database
    default: "sqlite:////database/ihatemoney.db"
    description: >-
      Database address. Leave it for the built-in SQLite file, or use a
      postgresql:// or mysql:// address.
---

# I Hate Money

I Hate Money keeps track of shared spending. Make a project for a trip, a flat or a group of friends, add who paid for what, and it tells everyone who owes whom, with the fewest payments to settle up.

## Features

- One project per group, opened with a shared password
- Add bills with who paid and who shares them, in any currency
- Balances and the simplest way to settle up
- Statistics, history and CSV or JSON export
- Invite people by link or email, and use the mobile apps

## How to use

1. Open the app and make a project with a name and a password.
2. Add the people in your group.
3. Add bills as they happen, then check Settle to pay back.

## Before you install

There are no user accounts: each project has its own password, and anyone who can open http://[ZIMAOS-IP-ADDRESS]:7016 can make a project. Set ALLOW_PUBLIC_PROJECT_CREATION to False to stop that; then projects are made from the admin dashboard (ACTIVATE_ADMIN_DASHBOARD and a hashed ADMIN_PASSWORD). This image makes its own secret key on first start, kept in the database folder, and turns off the Secure cookie flag so sign-in works over plain http; set SESSION_COOKIE_SECURE to True if you put it behind https. Email settings are only needed for invites and password reminders.
