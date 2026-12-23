---
site: https://libredb.org
source: https://github.com/libredb/libredb-studio
screenshots: [Query editor, Admin dashboard]
keywords: [database, SQL, client, PostgreSQL, MySQL, MongoDB, query editor, DBeaver, Adminer, phpMyAdmin]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ADMIN_EMAIL
    group: Accounts
    default: "admin@libredb.org"
    description: >-
      The admin sign-in email.
  - name: ADMIN_PASSWORD
    group: Accounts
    default: ""
    description: >-
      Your own admin password. Empty means the one made on the first
      start.
  - name: USER_EMAIL
    group: Accounts
    default: "user@libredb.org"
    description: >-
      The email of the second, non-admin account. Set USER_PASSWORD too.
  - name: ALLOW_CUSTOM_CONNECTIONS
    group: Connections
    default: "true"
    description: >-
      false stops users adding their own connections.
  - name: DB_HTTP_BLOCK_PRIVATE_HOSTS
    group: Connections
    default: "false"
    description: >-
      true blocks connections to private network addresses.
  - name: LLM_PROVIDER
    group: AI
    default: ""
    description: >-
      The AI provider for query help, like gemini or openai. Set
      LLM_API_KEY and LLM_MODEL too.
---

# LibreDB Studio

LibreDB Studio is a database client that runs in your browser. Connect to PostgreSQL, MySQL, SQLite, MongoDB, Redis, ClickHouse and many more, write and run queries, browse tables, make charts and share saved queries with your team.

## Features

- Dozens of engines: PostgreSQL, MySQL, SQLite, MongoDB, Redis, ClickHouse and more
- Query editor with results, explain, history and saved queries
- Charts, pivot tables and dashboards
- Schema browser for tables, views, indexes and triggers
- Admin dashboard with monitoring and an audit log
- Users with roles, TOTP and OIDC sign-in
- Optional AI help for writing queries
- Sample databases to try it out

## How to use

1. Open the app log and find the generated admin credentials.
2. Sign in as admin@libredb.org with that password.
3. Open a sample connection, or add your own database with the plus button.

## Before you install

The first start makes the admin password and prints it in the app log, next to admin@libredb.org. It is also kept in `auth-bootstrap.json` in the data folder.
