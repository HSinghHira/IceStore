---
site: https://featherboard.net/
source: https://github.com/FeatherboardHQ/Featherboard
screenshots: [Ideas board, Roadmap, Changelog]
keywords: [feedback, feature requests, roadmap, changelog, voting, Canny, UserVoice]
variables:
  - name: PUBLIC_URL
    group: Server
    default: ""
    description: >-
      The public address of the board, like https://feedback.example.com. Needed
      for links in emails.
  - name: ALLOW_ORG_CREATION
    group: Server
    default: "false"
    description: >-
      Set true to let the setup page make more organizations after the first
      admin.
  - name: SMTP_ADDRESS
    group: Email
    default: ""
    description: >-
      Your mail server. Email works when all four SMTP settings are set.
  - name: SMTP_PORT
    group: Email
    default: ""
    description: >-
      Mail server port.
  - name: SMTP_USER
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: STRIPE_SECRET_KEY
    group: Billing
    default: ""
    description: >-
      Stripe secret key
  - name: STRIPE_PRICE_ID
    group: Billing
    default: ""
    description: >-
      Stripe price ID.
  - name: STRIPE_WEBHOOK_SECRET
    group: Billing
    default: ""
    description: >-
      Stripe webhook secret.
---

# Featherboard

Featherboard is a small feedback board for your product or project. People post ideas and bugs, vote and comment, and you move the best ones onto a public roadmap and announce them in a changelog. It is one small Rust program with a SQLite database.

## Features

- Idea and bug posts with voting and comments
- Public roadmap
- Changelog
- Email notifications to admins and voters
- GitHub sign-in per organization

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8382 and run the setup to make the admin account.
2. Add boards and categories.
3. Share the board link with your users.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8382 right after installing. The first person to finish the setup becomes the admin.
