---
site: https://wekan.fi/
source: https://github.com/wekan/wekan
keywords: [kanban, boards, tasks, project management, to-do, Trello]
screenshots: [Board with swimlanes, Card details, Dark theme]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: MAIL_URL
    group: Email
    default: ""
    description: >-
      Your mail server, like smtp://user:password@mail.example.com:587/ .
  - name: MAIL_FROM
    group: Email
    default: ""
    description: >-
      The sender for WeKan emails, like WeKan <wekan@example.com>.
  - name: WITH_API
    group: Server
    default: "true"
    description: >-
      Set to false to turn off the REST API.
  - name: RICHER_CARD_COMMENT_EDITOR
    group: Boards
    default: "false"
    description: >-
      Set to true for a richer editor in card comments.
  - name: CARD_OPENED_WEBHOOK_ENABLED
    group: Boards
    default: "false"
    description: >-
      Set to true to send a webhook when someone opens a card.
  - name: ACCOUNTS_LOCKOUT_KNOWN_USERS_FAILURES_BEFORE
    group: Accounts
    default: "3"
    description: >-
      Failed sign-ins before a known user is locked out for a while.
  - name: ACCOUNTS_LOCKOUT_KNOWN_USERS_PERIOD
    group: Accounts
    default: "60"
    description: >-
      How many seconds a locked-out user waits.
  - name: OAUTH2_ENABLED
    group: Sign-in
    default: "false"
    description: >-
      Set to true to sign in with an OAuth2 or OpenID Connect provider.
  - name: OAUTH2_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The client ID from your provider.
  - name: OAUTH2_SECRET
    group: Sign-in
    default: ""
    description: >-
      The client secret from your provider.
  - name: OAUTH2_SERVER_URL
    group: Sign-in
    default: ""
    description: >-
      Your provider's address.
  - name: LDAP_ENABLE
    group: Sign-in
    default: "false"
    description: >-
      Set to true to sign in with LDAP.
  - name: LDAP_HOST
    group: Sign-in
    default: ""
    description: >-
      Your LDAP server.
  - name: LDAP_PORT
    group: Sign-in
    default: "389"
    description: >-
      Your LDAP server port.
  - name: LDAP_BASEDN
    group: Sign-in
    default: ""
    description: >-
      The LDAP base DN.
---

# WeKan

WeKan is an open source kanban board. Make boards with lists and cards, add labels, checklists, due dates and attachments, and work on them together in real time. It is used by schools, companies and families. MongoDB runs inside this one app.

## Features

- Boards, swimlanes, lists and cards
- Labels, checklists, due dates and attachments
- Real-time updates for everyone on a board
- Import from Trello, CSV and other WeKan servers
- Teams, organizations and an admin panel
- REST API and outgoing webhooks

## How to use

1. Open the app and choose Register to make your account. The first account is the admin.
2. Make a board and add lists and cards.
3. Invite others from the board menu.

## Before you install

MongoDB 7 needs a processor with AVX on Intel and AMD machines. Most processors from the last ten years have it, but some small Celeron, Pentium and Atom chips don't.
