---
site: https://getsqlpad.com/
source: https://github.com/sqlpad/sqlpad
screenshots: [Query editor]
keywords: [sqlpad, sql, query editor, database, postgresql, mysql, charts]
variables:
  - name: SQLPAD_USERPASS_AUTH_DISABLED
    group: Login
    default: "false"
    description: >-
      Set to true to turn off email and password sign-in.
  - name: SQLPAD_ALLOW_CSV_DOWNLOAD
    group: Features
    default: "true"
    description: >-
      Allow downloading results as CSV.
  - name: SQLPAD_QUERY_RESULT_MAX_ROWS
    group: Features
    default: "50000"
    description: >-
      The most rows a query returns.
---

# SQLPad

SQLPad is a web app for writing and running SQL. Connect it to PostgreSQL, MySQL, SQL Server, SQLite, ClickHouse and many more, keep queries in one place, share them, and turn results into charts.

## Features

- Many databases, from PostgreSQL to ClickHouse
- Editor with autocomplete
- Saved and shared queries
- Charts from results
- Users and roles

## How to use

1. Open the app's logs and find the CREDENTIALS box.
2. Open http://[ZIMAOS-IP-ADDRESS]:8338 and sign in with that email and password.
3. Add a connection and run a query.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the admin email and password. Then open http://[ZIMAOS-IP-ADDRESS]:8338 and sign in.
