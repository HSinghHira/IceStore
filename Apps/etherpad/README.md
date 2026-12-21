---
source: https://github.com/ether/etherpad-lite
keywords: [collaborative editing, text editor, docs, real-time, notes, Google Docs]
screenshots: [Pad with plugins]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: TITLE
    group: General
    default: "Etherpad"
    description: >-
      Name shown in the browser tab.
  - name: DEFAULT_PAD_TEXT
    group: General
    default: ""
    description: >-
      Text new pads start with.
  - name: REQUIRE_AUTHENTICATION
    group: Access
    default: "false"
    description: >-
      true makes everyone sign in before opening pads.
  - name: USER_PASSWORD
    group: Access
    default: ""
    description: >-
      Password of the plain user account (for
      REQUIRE_AUTHENTICATION).
  - name: EDIT_ONLY
    group: Access
    default: "false"
    description: >-
      true stops people from making new pads.
  - name: SKIN_VARIANTS
    group: Look
    default: "super-light-toolbar super-light-editor light-background"
    description: >-
      Colours of the colibris skin.
  - name: ENABLE_DARK_MODE
    group: Look
    default: "true"
    description: >-
      false ignores the browser's dark mode.
  - name: SHOW_RECENT_PADS
    group: Look
    default: "true"
    description: >-
      false hides the recent pads list.
  - name: DB_TYPE
    group: Database
    default: "sqlite"
    description: >-
      Database type: sqlite (default here), mysql or postgres.
  - name: DB_HOST
    group: Database
    default: ""
    description: >-
      Database server for mysql or postgres.
  - name: DB_NAME
    group: Database
    default: ""
    description: >-
      Database name.
  - name: DB_USER
    group: Database
    default: ""
    description: >-
      Database user.
  - name: DB_PASS
    group: Database
    default: ""
    description: >-
      Database password.
  - name: PAD_RETENTION_ENABLED
    group: Housekeeping
    default: "false"
    description: >-
      true deletes pads nobody touched for a long time.
  - name: PAD_RETENTION_DELETE_AFTER_DAYS
    group: Housekeeping
    default: "365"
    description: >-
      Days before an unused pad is deleted.
  - name: UPDATES_TIER
    group: Privacy
    default: "notify"
    description: >-
      off stops checking GitHub for new versions.
  - name: LOGLEVEL
    group: Advanced
    default: "INFO"
    description: >-
      Log level: DEBUG, INFO, WARN, ERROR.
---

# Etherpad

Etherpad is a web editor where many people write in the same document at once, each in their own colour, with every keystroke saved. Make a pad, share the link and write together: notes for a meeting, a plan, a draft. It has chat, a timeline to replay a pad's history, import and export (Word, PDF, ODT, HTML, text) and hundreds of plugins.

## Features

- Many people editing one pad live, each in their own colour
- Chat beside every pad
- Timeslider to replay and restore history
- Import and export Word, PDF, ODT, HTML and text
- Admin page for plugins and settings
- Hundreds of plugins

## How to use

1. Open the app, type a pad name and press OK.
2. Share the pad's address with others to write together.
3. Open /admin and sign in as admin to manage plugins.

## Before you install

Anyone who can open the page can make and edit pads. Set REQUIRE_AUTHENTICATION=true to require a sign-in.

The admin page (/admin) only works once PUBLIC_URL has your ZimaOS IP.
