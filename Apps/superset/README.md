---
site: https://superset.apache.org
source: https://github.com/apache/superset
screenshots: [Dashboard, Chart builder, SQL Lab]
keywords: [business intelligence, dashboards, charts, data visualization, sql, analytics, Tableau, Metabase, Power BI]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: SUPERSET_ADMIN_USERNAME
    group: Admin
    default: "admin"
    description: >-
      User name of the admin account, made on the first start.
  - name: SUPERSET_ADMIN_EMAIL
    group: Admin
    default: "admin@example.com"
    description: >-
      Email of the admin account.
  - name: SUPERSET_ADMIN_PASSWORD
    group: Admin
    default: ""
    description: >-
      Password of the admin account. Leave empty for a random one.
  - name: SUPERSET_SECRET_KEY
    group: Secrets
    default: ""
    description: >-
      Made on the first start. Keep it, it encrypts saved database
      passwords.
  - name: SERVER_WORKER_AMOUNT
    group: Performance
    default: "1"
    description: >-
      Web server workers.
  - name: SERVER_THREADS_AMOUNT
    group: Performance
    default: "20"
    description: >-
      Threads per worker.
---

# Apache Superset

Apache Superset is a data exploration and dashboard tool. Connect your databases, write SQL in SQL Lab or build charts without code, and put them together in interactive dashboards with filters. It works with PostgreSQL, MySQL, ClickHouse, BigQuery, Snowflake and many more.

## Features

- Dozens of chart types, from tables to maps
- Dashboards with cross filters and drill down
- SQL Lab editor with history and saved queries
- Connects to most SQL databases
- Roles and row-level security

## How to use

1. Open Apache Superset from the your dashboard.
2. Sign in with the user name and password in the CREDENTIALS banner of the app's logs.
3. Add a database under Settings, Database Connections, then build a chart.

## Before you install

The admin account and Superset's secret key are made on the first start; the password is shown in the CREDENTIALS banner in the app's logs. Superset keeps its own settings in a SQLite file in the app's data folder. Your data stays in your own databases, which you connect from Superset.
