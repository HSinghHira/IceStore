---
source: https://github.com/fccview/jotty
keywords: [notes, checklists, markdown, to-do, lists, Google Keep]
screenshots: [Notes, Checklists, Markdown editor, Checklist]
services:
  - { name: Web App, path: /, icon: globe }
  - { name: Health, path: /api/health, icon: server }
variables:
  - name: APP_URL
    group: Address
    default: ""
    description: >-
      Your public address, like https://notes.example.com. Needed for
      HTTPS sessions and sign-in with OpenID Connect.
  - name: HTTPS
    group: Address
    default: ""
    description: >-
      true marks the login cookie as secure. Only when you open jotty
      over HTTPS.
  - name: AUTH_MODE
    group: Sign-in
    default: ""
    description: >-
      oidc turns on single sign-on with OpenID Connect (Authentik,
      Keycloak, Pocket ID and others).
  - name: OIDC_ISSUER
    group: Sign-in
    default: ""
    description: >-
      Your provider's issuer address.
  - name: OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The client ID from your provider.
  - name: OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      The client secret, when your provider gives one.
  - name: SSO_FALLBACK_LOCAL
    group: Sign-in
    default: ""
    description: >-
      yes keeps the username and password login next to single
      sign-on.
  - name: OIDC_ADMIN_GROUPS
    group: Sign-in
    default: ""
    description: >-
      Provider groups whose members become admins, separated by
      commas.
  - name: OIDC_USER_GROUPS
    group: Sign-in
    default: ""
    description: >-
      Provider groups allowed to log in, separated by commas. Empty
      lets everyone in.
  - name: DISABLE_BRUTEFORCE_PROTECTION
    group: Sign-in
    default: ""
    description: >-
      true stops locking an account for a while after 3 wrong
      passwords.
  - name: SERVE_PUBLIC_IMAGES
    group: Sharing
    default: ""
    description: >-
      yes lets anyone open uploaded images by their direct address,
      without logging in.
  - name: SERVE_PUBLIC_FILES
    group: Sharing
    default: ""
    description: >-
      yes does the same for uploaded files.
  - name: STOP_CHECK_UPDATES
    group: Other
    default: "no"
    description: >-
      yes stops asking GitHub for new versions.
  - name: UMASK
    group: Other
    default: "002"
    description: >-
      Permissions for new files and folders.
---

# jotty·page

jotty·page (formerly rwMarkable) is a light app for your checklists and notes. There is no database: everything is kept as Markdown and JSON files in one folder, so your notes are always readable outside the app.

## Features

- Checklists with drag and drop, progress bars and categories
- Task projects with Kanban boards and time tracking
- Rich text and Markdown notes with code highlighting
- Share with other users on your server, or with a public link
- PGP encryption for single notes
- Several users with an admin panel and session list
- 14 themes plus your own, custom emojis and icons
- REST API, sign-in with OpenID Connect, two-factor login
- Works offline for pages you visited, installable as an app

## How to use

1. Open jotty·page from the ZimaOS dashboard.
2. Make your admin account on the setup page. The first account is the admin.
3. Start a checklist or a note.

## Before you install

- **Make your admin account right away.** The first visitor to the setup page becomes the admin.
- **HTTPS** is needed to install it as an app on a phone. Behind a reverse proxy, set `APP_URL` to your address and `HTTPS` to `true`.
- The IceStore image is upstream's image plus a start script that gives the `data`, `config` and `cache` folders to your ZimaOS user, which upstream's own script skips for user 1000.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

jotty·page is at http://[ZIMAOS-IP-ADDRESS]:7123.
