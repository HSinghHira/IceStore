---
site: https://otterwiki.com
source: https://github.com/redimp/otterwiki
screenshots: [Page]
keywords: [wiki, markdown, git, knowledge base, documentation, notes, Confluence, DokuWiki]
variables:
  - name: ADMIN_USER_EMAIL
    group: Sign-up and accounts
    default: ""
    description: >-
      Only the account with this email becomes the admin. Leave it out and
      the first account made is the admin.
  - name: READ_ACCESS
    group: Sign-up and accounts
    default: "ANONYMOUS"
    description: >-
      Who may read: ANONYMOUS, REGISTERED or APPROVED.
  - name: WRITE_ACCESS
    group: Sign-up and accounts
    default: "ANONYMOUS"
    description: >-
      Who may edit: ANONYMOUS, REGISTERED or APPROVED.
  - name: ATTACHMENT_ACCESS
    group: Sign-up and accounts
    default: "ANONYMOUS"
    description: >-
      Who may upload attachments: ANONYMOUS, REGISTERED or APPROVED.
  - name: DISABLE_REGISTRATION
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true so nobody can make a new account.
  - name: AUTO_APPROVAL
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false so an admin must approve new accounts.
  - name: EMAIL_NEEDS_CONFIRMATION
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false so new accounts don't have to confirm their email.
  - name: MAIL_SERVER
    group: Email (SMTP)
    default: ""
    description: >-
      Your email server, like smtp.gmail.com. Needed for confirmations and
      password resets.
  - name: MAIL_PORT
    group: Email (SMTP)
    default: ""
    description: >-
      Your email server port, usually 587 or 465.
  - name: MAIL_USERNAME
    group: Email (SMTP)
    default: ""
    description: >-
      The user name for your email server.
  - name: MAIL_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      The password for your email server.
  - name: MAIL_USE_TLS
    group: Email (SMTP)
    default: "false"
    description: >-
      Set to true for STARTTLS, usually port 587.
  - name: MAIL_USE_SSL
    group: Email (SMTP)
    default: "false"
    description: >-
      Set to true for SSL, usually port 465.
  - name: MAIL_DEFAULT_SENDER
    group: Email (SMTP)
    default: "otterwiki@YOUR.ORGANIZATION.TLD"
    description: >-
      The address emails come from.
  - name: GIT_WEB_SERVER
    group: Features
    default: "false"
    description: >-
      Set to true to clone and push the wiki with Git over HTTP.
  - name: COMMIT_MESSAGE
    group: Features
    default: "REQUIRED"
    description: >-
      Whether a change needs a message: REQUIRED, OPTIONAL or DISABLED.
---

# An Otter Wiki

An Otter Wiki is a small, easy wiki. You write pages in Markdown in the browser, and every change is saved in a Git repository, so you get a full history and can clone or edit the wiki with Git too.

## Features

- Markdown editor with a toolbar, tables, code highlighting, formulas and emoji
- Every change saved in Git, with history, diffs and blame
- Page attachments and images
- Users with read, write and upload rights, and approval of new users
- Dark mode, search and a page tree in the sidebar
- Optional Git over HTTP to clone and push the wiki

## How to use

1. Open An Otter Wiki from the your dashboard.
2. Register right away. The first account becomes the admin.
3. Open Settings and choose who may read and edit, then make your first page.

## Before you install

There is no default login. Register as soon as the app starts: the first account becomes the admin (or set `ADMIN_USER_EMAIL` first so only your email can). Until you change it under Settings, anyone on your network can read and edit. Without email settings, new users other than the admin can't confirm their email; set the MAIL settings, or set `EMAIL_NEEDS_CONFIRMATION` to false. Every optional setting is listed in the Variables tab; add them in the app settings. The wiki makes its own secret key on first start in `settings.cfg`. It starts in a few seconds.
