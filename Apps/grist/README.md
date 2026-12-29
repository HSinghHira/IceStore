---
source: https://github.com/gristlabs/grist-core
screenshots: [Spreadsheet, Sharing]
keywords: [spreadsheet, database, tables, data, no-code, Airtable, Excel, Google Sheets]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: APP_HOME_URL
    group: General
    default: ""
    description: >-
      The address people open, like http://[ZIMAOS-IP-
      ADDRESS]:7205 (needed behind a reverse proxy).
  - name: GRIST_FORCE_LOGIN
    group: Sign-in
    default: "false"
    description: >-
      true blocks anyone who is not signed in (needs a sign-in
      system).
  - name: GRIST_OIDC_IDP_ISSUER
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect issuer URL to sign people in.
  - name: GRIST_OIDC_IDP_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect client ID.
  - name: GRIST_OIDC_IDP_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect client secret.
  - name: GRIST_SANDBOX_FLAVOR
    group: Advanced
    default: ""
    description: >-
      How formulas are sandboxed: gvisor, pyodide or
      unsandboxed.
  - name: GRIST_HIDE_UI_ELEMENTS
    group: Look
    default: ""
    description: >-
      Parts of the page to hide, like helpCenter,templates.
  - name: GRIST_TELEMETRY_LEVEL
    group: Privacy
    default: "off"
    description: >-
      off, limited or full.
  - name: GRIST_ALLOW_AUTOMATIC_VERSION_CHECKING
    group: Privacy
    default: ""
    description: >-
      true lets Grist check for new versions.
  - name: GRIST_SESSION_SECRET
    group: Security
    default: ""
    description: >-
      The session secret. Empty uses the one made on the first
      start.
  - name: GRIST_BOOT_KEY
    group: Security
    default: ""
    description: >-
      Key for the admin panel. Empty uses the one made on the
      first start.
---

# Grist

Grist is a modern spreadsheet that is also a relational database. Keep tables of anything (inventory, contacts, projects, budgets) with typed columns, references between tables and Python formulas, then build custom views: cards, charts, forms, calendars and linked widgets. Documents are SQLite files you own, kept on your server.

## Features

- Spreadsheet feel with database columns and references
- Python formulas and the full Python standard library
- Cards, charts, forms, calendars and custom widgets
- Access rules down to rows and columns
- Import from Excel, CSV and Google Sheets
- Each document is a plain SQLite file

## How to use

1. Open the app and click Add New to make a document.
2. Import a spreadsheet or start from a template.
3. Open the admin panel with the link in the CREDENTIALS box when you need it.

## Before you install

There is no sign-in by default: everyone who can open the page works as GRIST_DEFAULT_EMAIL. Add an OpenID Connect provider in the variables for real accounts.
