---
site: https://scoold.com/
source: https://github.com/Erudika/scoold
screenshots: [Questions, Dark theme]
keywords: [Q&A, questions and answers, knowledge base, forum, Stack Overflow, community, help desk]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: SCOOLD_APP_NAME
    group: Site
    default: "Scoold"
    description: >-
      The name of your site (no spaces).
  - name: SCOOLD_ALLOW_UNVERIFIED_EMAILS
    group: Sign-in
    default: "true"
    description: >-
      Set to false to make new users confirm their email first (needs a mail server).
  - name: SCOOLD_PASSWORD_AUTH_ENABLED
    group: Sign-in
    default: "true"
    description: >-
      Set to false to turn off email and password sign-in.
  - name: SCOOLD_IS_DEFAULT_SPACE_PUBLIC
    group: Site
    default: "true"
    description: >-
      Set to false so only signed-in people can read questions.
  - name: SCOOLD_MAIL_HOST
    group: Email
    default: ""
    description: >-
      Your mail server
  - name: SCOOLD_MAIL_PORT
    group: Email
    default: "587"
    description: >-
      The mail server port.
  - name: SCOOLD_MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      The user name for your mail server.
  - name: SCOOLD_MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      The password for your mail server.
  - name: SCOOLD_MAIL_TLS
    group: Email
    default: "true"
    description: >-
      Set to false if your mail server does not use TLS.
  - name: SCOOLD_SUPPORT_EMAIL
    group: Email
    default: ""
    description: >-
      The sender and contact address for Scoold emails.
---

# Scoold

Scoold is a Q&A platform for teams and communities. People ask questions, answer them, vote, comment and earn reputation and badges, so knowledge is easy to find later. It has full-text search, tags, spaces for teams, Markdown with code highlighting and webhooks. Its Para backend with an embedded database runs inside this one app.

## Features

- Questions, answers, comments and votes
- Reputation, badges and moderation tools
- Full-text search and similar-question hints
- Spaces to keep teams apart
- Markdown with code highlighting
- Webhooks, REST API and sign-in with LDAP or social accounts

## How to use

1. Open the app and sign up with the ADMIN_EMAIL address. That account is the admin.
2. Ask your first question.
3. Invite your team to sign up.

## Before you install

Set PUBLIC_URL to http://[ZIMAOS-IP-ADDRESS]:7829 with your ZimaOS IP and ADMIN_EMAIL to your email before you install.
