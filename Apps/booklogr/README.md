---
site: https://booklogr.app
source: https://github.com/Mozzo1000/booklogr
screenshots: [Library]
keywords: [books, reading list, library, reading tracker, Goodreads, StoryGraph]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: AUTH_ALLOW_REGISTRATION
    group: Accounts
    default: "True"
    description: >-
      Set to False to stop new sign-ups.
  - name: SINGLE_USER_MODE
    group: Accounts
    default: "False"
    description: >-
      Set to True to use BookLogr without signing in (only for a private network).
  - name: AUTH_REQUIRE_VERIFICATION
    group: Accounts
    default: "False"
    description: >-
      Set to True to ask new users to confirm their email (needs the mail settings).
  - name: MAIL_SERVER
    group: Email
    default: ""
    description: >-
      SMTP server.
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
  - name: MAIL_SENDER
    group: Email
    default: ""
    description: >-
      Address emails come from.
  - name: GOOGLE_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Google client ID for signing in with Google.
  - name: GOOGLE_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Google client secret.
  - name: OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect client ID.
  - name: OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect client secret.
  - name: OIDC_DISCOVERY_URL
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect discovery address.
  - name: OIDC_REDIRECT_URI
    group: Sign-in
    default: ""
    description: >-
      Callback address, your BookLogr address plus /callback.
---

# BookLogr

BookLogr is a simple way to keep track of your reading, like Goodreads without the ads. Search for a book, put it on a shelf (reading, read, to read), rate it, write notes and see how many pages you read this year. You can share a public profile with friends.

## Features

- Shelves for reading, read and want to read
- Book search with covers from Open Library
- Ratings, notes and quotes
- Reading goals and stats
- Public profile page you can share
- Export to CSV, JSON or HTML

## How to use

1. Open BookLogr and make your account.
2. Search for a book and add it to a shelf.
3. Turn on your public profile in Settings if you want to share it.

## Before you install

Make your account on the first visit. When everyone has an account, set `AUTH_ALLOW_REGISTRATION` to `False`.
