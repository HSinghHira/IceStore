---
site: https://www.bugzilla.org/
source: https://github.com/bugzilla/bugzilla
keywords: [bug tracker, issue tracker, bugs, QA, project, Jira, Mantis, Redmine]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ADMIN_NAME
    group: Accounts
    default: "Admin"
    description: >-
      Real name of the admin account. Used only on the very first start.
---

# Bugzilla

Bugzilla is the long-trusted bug tracker from Mozilla. File bugs against products and components, follow them through a workflow you can change, and find them again with powerful saved searches, reports and charts. Flags, keywords, dependencies and custom fields fit it to your project, groups keep private bugs private, and email tells people about changes. It runs on Apache with mod_perl, with MariaDB inside the app.

## Features

- Products, components, versions and milestones
- Custom workflows, fields, flags and keywords
- Powerful search, saved searches, reports and charts
- Bug dependencies and duplicates
- Groups and permissions for private bugs
- Email notices and a REST API

## How to use

1. Set PUBLIC_URL to the address you open Bugzilla at, like http://[ZIMAOS-IP-ADDRESS]:7534, before you install.
2. Open Bugzilla and log in with the admin email and the password from the CREDENTIALS box in the app's log.
3. Under Administration, set up email (Parameters, Email), then replace TestProduct with your own products.

## Before you install

Set `PUBLIC_URL` to the address you open Bugzilla at, like `http://[ZIMAOS-IP-ADDRESS]:7534`, with your ZimaOS address in it; you can change it later and restart. Log in with the admin email (`admin@example.com` unless you change `ADMIN_EMAIL`) and the password from the CREDENTIALS box in the app's log. Email is set inside Bugzilla under Administration, Parameters, Email. MariaDB runs inside the app.
