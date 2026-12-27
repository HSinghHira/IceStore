---
site: https://www.pgadmin.org/
source: https://github.com/pgadmin-org/pgadmin4
screenshots: [Query tool, Dashboard, ERD tool]
keywords: [pgadmin, postgres, postgresql, database, sql, admin, gui]
variables:
  - name: PGADMIN_DEFAULT_EMAIL
    group: Login
    default: "admin@example.com"
    description: >-
      The sign-in email on first start.
  - name: PGADMIN_DEFAULT_PASSWORD
    group: Login
    default: ""
    description: >-
      The password on first start. Leave it out to use the one
      made for you, shown in the CREDENTIALS box.
  - name: PGADMIN_CONFIG_SERVER_MODE
    group: Server
    default: "True"
    description: >-
      Set to False for single-user desktop mode with no sign-in.
  - name: PGADMIN_CONFIG_UPGRADE_CHECK_ENABLED
    group: Server
    default: "True"
    description: >-
      Set to False to stop checking for new versions.
---

# pgAdmin 4

pgAdmin 4 is the most popular open-source admin tool for PostgreSQL. Manage servers, databases, tables, roles and backups, write and explain queries, and see server activity in dashboards.

## Features

- Manage databases tables roles and more
- Query tool with explain plans
- ERD diagrams of your schema
- Backup restore and maintenance
- Server activity dashboards

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open http://[ZIMAOS-IP-ADDRESS]:7998 and sign in with that email and password.
3. Click Add New Server and type your database address, like 192.168.1.20.

## Before you install

The email is admin@example.com and the password is in the CREDENTIALS box in the app's logs. Type database addresses with your ZimaOS IP, not localhost.
