---
site: https://teampass.net/
source: https://github.com/nilsteampassnet/TeamPass
screenshots: [Folders and items, Settings]
keywords: [password manager, team passwords, vault, secrets, LDAP, 2FA, KeePass, 1Password, Bitwarden]
services:
  - { name: Web UI, path: /, icon: globe }
variables:
  - name: DB_PREFIX
    group: Database
    default: "teampass_"
    description: >-
      The table name prefix. Type the same one in the installer. Don't
      change it after installing.
  - name: PHP_MEMORY_LIMIT
    group: Server
    default: "512M"
    description: >-
      How much memory PHP may use for one request.
  - name: PHP_UPLOAD_MAX_FILESIZE
    group: Server
    default: "100M"
    description: >-
      The biggest file people can attach.
  - name: PHP_POST_MAX_SIZE
    group: Server
    default: "100M"
    description: >-
      The biggest form PHP accepts. Keep it at least as big as the upload
      size.
  - name: PHP_MAX_EXECUTION_TIME
    group: Server
    default: "120"
    description: >-
      How many seconds one request may run.
---

# TeamPass

TeamPass is a password manager for teams. Passwords are kept in folders, and roles decide who can see, change or share each folder. Everything is encrypted, every change is logged, and people can sign in with local accounts, LDAP or two-factor codes. MariaDB is built in, so it is one container with nothing else to set up.

## Features

- Folders and sub-folders of passwords, notes and files
- Roles and per-folder rights for reading, writing and deleting
- Encrypted items, personal folders and one-time share links
- Two-factor sign-in with Google Authenticator, Duo or Yubico
- LDAP and Active Directory sign-in
- History and logs of who saw or changed what
- Import from KeePass and CSV, a browser extension and an API

## How to use

1. Install TeamPass and open the app's logs.
2. Find the box marked CREDENTIALS. It has the installer link and the database details.
3. Open the installer link and type the database details into it. Make the admin password there.
4. Restart the app once when the installer is done, then sign in as admin.

## Before you install

TeamPass finishes setting itself up in a web installer on first visit. **Open the app's logs first**: the box marked CREDENTIALS has the installer link and the database host (`127.0.0.1`), name, user and password made for this install. Type them into the installer, choose the admin password, then restart the app once so TeamPass removes the installer. Email, LDAP and two-factor sign-in are set in TeamPass's own settings after that. Back up all three folders; `secrets` holds the master key.
