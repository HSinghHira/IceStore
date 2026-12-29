---
site: https://owncloud.com/
source: https://github.com/owncloud/core
screenshots: [Spaces]
keywords: [cloud storage, file sync, file sharing, files, Dropbox, Google Drive]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: OWNCLOUD_ADMIN_USERNAME
    group: First install
    default: "admin"
    description: >-
      The admin's user name.
  - name: OWNCLOUD_ADMIN_PASSWORD
    group: First install
    default: ""
    description: >-
      The admin's password. Empty makes one for you (shown in the
      logs).
  - name: OWNCLOUD_TRUSTED_DOMAINS
    group: Network
    default: ""
    description: >-
      Extra addresses ownCloud answers at, comma separated. Empty
      uses OWNCLOUD_DOMAIN.
  - name: OWNCLOUD_OVERWRITE_PROTOCOL
    group: Network
    default: ""
    description: >-
      Set https when ownCloud is behind an https reverse proxy.
  - name: OWNCLOUD_DB_TYPE
    group: Database
    default: "sqlite"
    description: >-
      sqlite, mysql or pgsql. Only before the first install.
  - name: OWNCLOUD_DB_HOST
    group: Database
    default: ""
    description: >-
      Database server for mysql or pgsql.
  - name: OWNCLOUD_DB_NAME
    group: Database
    default: "owncloud"
    description: >-
      Database name.
  - name: OWNCLOUD_DB_USERNAME
    group: Database
    default: ""
    description: >-
      Database user.
  - name: OWNCLOUD_DB_PASSWORD
    group: Database
    default: ""
    description: >-
      Database password.
  - name: OWNCLOUD_REDIS_ENABLED
    group: Performance
    default: "false"
    description: >-
      Set true with OWNCLOUD_REDIS_HOST to use Redis for locking and
      caching.
  - name: OWNCLOUD_REDIS_HOST
    group: Performance
    default: ""
    description: >-
      Your Redis server.
  - name: OWNCLOUD_DEFAULT_LANGUAGE
    group: General
    default: "en"
    description: >-
      Default language.
---

# ownCloud

ownCloud Server keeps your files on your own server and syncs them to your computers and phones with the ownCloud apps. Share files and folders with links or other users, see versions and deleted files, and add apps for more. It uses a built-in SQLite database, so there is nothing else to set up.

## Features

- File sync with desktop and mobile apps
- Share by link, with passwords and expiry dates
- File versions, trash bin and activity
- WebDAV access for any file manager
- Users, groups and quotas

## How to use

1. Replace [ZIMAOS-IP-ADDRESS] in OWNCLOUD_DOMAIN with your ZimaOS IP.
2. Open the app's logs and find the box marked CREDENTIALS.
3. Sign in and upload your first files, or connect the ownCloud apps.

## Before you install

Set OWNCLOUD_DOMAIN to your ZimaOS IP and port (or your domain) before installing; ownCloud only answers at trusted addresses.

The admin login is in the app's logs (the box marked CREDENTIALS); it is made once per install instead of upstream's admin/admin.

The built-in SQLite database is fine for a few users. For more, set the DB_ settings to MariaDB or PostgreSQL before the first start.
