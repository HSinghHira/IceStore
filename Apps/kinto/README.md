---
site: https://kinto.readthedocs.io
source: https://github.com/Kinto/kinto
screenshots: [Admin page: add a record, Admin page: sign in]
keywords: [JSON, API, database, sync, backend, storage, Firebase, Mozilla]
services:
  - { name: Admin page, path: /v1/admin/, icon: grid }
  - { name: API, path: /v1/, icon: code }
---

# Kinto

Kinto is a small, generic JSON storage service from Mozilla. Apps store records in buckets and collections over a simple HTTP API, with sync for offline-first apps, sharing between users and permissions down to each record. It comes with a web admin page to browse and edit your data. Firefox uses Kinto to ship its remote settings.

## Features

- Store JSON records in buckets and collections over HTTP
- Sync for offline-first apps, with change history
- Permissions per bucket, collection and record
- User accounts built in
- Web admin page to browse and edit data

## How to use

1. Open the app logs and find the box marked CREDENTIALS.
2. Open the admin page at http://[ZIMAOS-IP-ADDRESS]:7936/v1/admin/, choose Basic Auth and sign in with that user and password.
3. Create buckets and collections, or point your apps at the API at http://[ZIMAOS-IP-ADDRESS]:7936/v1/.

## Before you install

Kinto is a storage API for apps and developers, with an admin page at `http://[ZIMAOS-IP-ADDRESS]:7936/v1/admin/`. The first start writes `/DATA/AppData/kinto/data/kinto.ini` with its own secrets and PostgreSQL inside the app, and creates the admin account; its password is shown in the app logs, in the box marked CREDENTIALS. As upstream ships it, anyone who can reach Kinto can create an account, but only admin can create buckets; change `kinto.account_create_principals` in `kinto.ini` to stop sign-ups. Every other setting (plugins, CORS, history, attachments) is in that file; see the [settings guide](https://kinto.readthedocs.io/en/latest/configuration/settings.html).
