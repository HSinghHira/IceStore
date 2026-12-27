---
site: https://codidact.com/
source: https://github.com/codidact/qpixel
screenshots: [Question list, A question, Asking a question]
keywords: [Q&A, questions, answers, community, forum, Stack Exchange, Stack Overflow, knowledge base]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: SMTP_ADDRESS
    group: Email
    default: ""
    description: >-
      SMTP server. Without it no email is sent, so new people can't confirm their accounts.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      SMTP port.
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: SMTP_STARTTLS
    group: Email
    default: "true"
    description: >-
      true to use STARTTLS.
  - name: SMTP_FROM
    group: Email
    default: ""
    description: >-
      Sender of sign-up and password emails, like Q&A <noreply@example.com>. Set NoReplySenderEmail under Admin Tools, Site Settings for the other emails.
  - name: CONFIRMABLE_ALLOWED_ACCESS_DAYS
    group: Accounts
    default: "0"
    description: >-
      Days a new account can be used before its email is confirmed.
  - name: WEB_CONCURRENCY
    group: Advanced
    default: "2"
    description: >-
      Number of web server processes.
  - name: RAILS_MAX_THREADS
    group: Advanced
    default: "5"
    description: >-
      Threads per web server process.
  - name: LOG_LEVEL
    group: Advanced
    default: "info"
    description: >-
      Log detail: debug, info, warn or error.
---

# QPixel

QPixel is the open source Q&A engine behind the Codidact communities. People ask questions, write answers, vote, comment and suggest edits, and the best answers rise to the top. It has tags, reputation, moderation tools, flags, close reasons, a meta area for talking about the site itself, and Markdown with a live preview. MariaDB and Redis run inside the app.

## Features

- Questions and answers with voting and accepted answers
- Tags, categories and a meta area for site discussion
- Comments, suggested edits and full edit history
- Reputation, abilities and moderation tools
- Markdown editor with a live preview and image uploads
- Search with filters like tag, score and author

## How to use

1. Set PUBLIC_URL to the address you open QPixel at, like http://[ZIMAOS-IP-ADDRESS]:7536, before you install.
2. After the first start, open the app's log and find the CREDENTIALS box with the admin email and password.
3. Sign in, open Admin Tools to name your site and change its settings, then ask the first question.

## Before you install

Set `PUBLIC_URL` to the address you open QPixel at, like `http://[ZIMAOS-IP-ADDRESS]:7536`, with your ZimaOS address in it: QPixel picks the site by the address in the browser and only answers on that one. The admin email and a password made for your install are in the CREDENTIALS box in the app's log. New people confirm their accounts by email, so set the `SMTP_` variables if others will sign up. The page styles and scripts load from cdn.jsdelivr.net, as upstream ships them, so browsers need internet access.
