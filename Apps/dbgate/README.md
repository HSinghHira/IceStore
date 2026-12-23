---
site: https://dbgate.org
source: https://github.com/dbgate/dbgate
screenshots: [Data grid, Table with details, SQL generator]
keywords: [database, sql, mysql, postgresql, mongodb, redis, DBeaver, admin]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: LOGIN
    group: Security
    default: ""
    description: >-
      A user name for a simple sign-in. Use it with PASSWORD.
  - name: PASSWORD
    group: Security
    default: ""
    description: >-
      The password for LOGIN.
  - name: CONNECTIONS
    group: Connections
    default: ""
    description: >-
      Names of ready-made connections, comma separated, like con1. Each
      one needs LABEL_con1, SERVER_con1, USER_con1, PASSWORD_con1,
      PORT_con1 and ENGINE_con1.
---

# DbGate

DbGate is a database manager that runs in the browser. It works with MySQL, PostgreSQL, SQL Server, SQLite, MongoDB, Redis and more, with a data grid, a query editor, diagrams and import and export.

## Features

- MySQL, MariaDB, PostgreSQL, SQL Server, SQLite, MongoDB, Redis and more
- Edit data in a grid like a spreadsheet
- SQL editor with completion
- ER diagrams and a query designer
- Import and export CSV, Excel, JSON and more
- Compare and sync database structures

## How to use

1. Open DbGate from the your dashboard.
2. Add a connection to your database.
3. Open tables, run queries or make a diagram.

## Before you install

Nothing needs to be set. DbGate has no sign-in unless you set `LOGIN` and `PASSWORD` (Variables tab); keep it on your home network.
