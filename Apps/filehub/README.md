---
source: https://github.com/ericleung001/nas-filehub
screenshots: [File manager, Sign in]
keywords: [file manager, NAS, file sharing, share links, web file browser, Nextcloud, File Browser]
variables:
  - name: ADMIN_USER
    group: Sign-in
    default: "admin"
    description: >-
      The first admin user name, used only on the first start.
  - name: ADMIN_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The first admin password, used only on the first start.
      Leave empty for a random one.
  - name: PUBLIC_BASE_URL
    group: Sign-in
    default: ""
    description: >-
      Your public https address, needed for single sign-on.
  - name: SECURE_COOKIES
    group: Sign-in
    default: "false"
    description: >-
      Set to true when Filehub is behind HTTPS.
---

# Filehub

Filehub is a lightweight file manager for sharing folders on your server. Browse, upload and preview files in the browser, give folders to other users, make public share links with a password and expiry, and turn on two-factor sign-in, OpenID Connect or an ONLYOFFICE editor when you need them.

## Features

- Browse, upload, move and preview files and photos in the browser
- Users with their own folders and storage quotas
- Public share links with password and expiry
- Two-factor sign-in and optional OpenID Connect
- Optional ONLYOFFICE editing for Word, Excel and PowerPoint files

## How to use

1. Open the Files app and read AppData/filehub/data/admin-credentials.txt for the first password.
2. Open http://[ZIMAOS-IP-ADDRESS]:8667 in your browser.
3. Sign in as admin with that password and change it in Settings.

## Before you install

Filehub makes the first admin password on its first start. It is in the file AppData/filehub/data/admin-credentials.txt, which you can open in the Files app. The user name is admin. More settings are in the Variables tab; add them in the app settings.
