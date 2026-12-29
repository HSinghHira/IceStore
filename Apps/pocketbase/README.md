---
site: https://pocketbase.io
source: https://github.com/pocketbase/pocketbase
screenshots: [Superuser login]
keywords: [backend, baas, database, sqlite, auth, rest api, realtime, Firebase, Supabase]
services:
  - { name: Admin dashboard, path: /_/, icon: server }
  - { name: API, path: /api/health, icon: code }
---

# PocketBase

PocketBase is a whole backend for your web or mobile app in one small program. It gives you an SQLite database with live updates, user sign-up and sign-in, file storage and a clean admin dashboard, all served from one port with a REST API and JavaScript and Dart SDKs.

## Features

- Embedded SQLite database with realtime subscriptions
- Users, email and password, OAuth2 and one-time password sign-in
- File storage, on disk or S3
- Admin dashboard to build collections and rules
- REST API, JavaScript hooks and SDKs for JavaScript and Dart

## How to use

1. Open the app's logs and copy the install link that starts with http://0.0.0.0:8090/_/#/pbinstal/.
2. Change 0.0.0.0:8090 in the link to [ZIMAOS-IP-ADDRESS]:8571 and open it in your browser.
3. Make your superuser account.
4. Create a collection, then use the API at http://[ZIMAOS-IP-ADDRESS]:8571/api/.

## Before you install

On the first start PocketBase prints a one-time install link in the app's logs. Open it, with 0.0.0.0:8090 changed to [ZIMAOS-IP-ADDRESS]:8571, to make your superuser account. You can also set PB_ADMIN_EMAIL and PB_ADMIN_PASSWORD before installing to make the superuser for you.
