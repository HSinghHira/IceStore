---
site: https://sosedoff.github.io/pgweb/
source: https://github.com/sosedoff/pgweb
screenshots: [Table rows, SQL query, Connect]
keywords: [pgweb, postgres, postgresql, database, sql, client, pgadmin]
variables:
  - name: PGWEB_DATABASE_URL
    group: Database
    default: ""
    description: >-
      A database to open on start, like
      postgres://user:pass@192.168.1.20:5432/db?sslmode=disable.
---

# pgweb

pgweb is a simple, fast web client for PostgreSQL. Connect to a database, browse tables and their structure, run SQL queries and export results.

## Features

- Browse tables views and structure
- Run SQL and see results
- Export to CSV JSON and XML
- Query history
- Connect over an SSH tunnel

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7978.
2. Type your database address, like 192.168.1.20, with the user, password and database name.
3. Browse tables or run a query.

## Before you install

Start the installation. It is ready in a second. Type database addresses with your ZimaOS IP, not localhost. The page has no login, so keep it on your home network.
