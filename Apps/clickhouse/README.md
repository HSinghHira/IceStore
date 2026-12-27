---
site: https://clickhouse.com/
source: https://github.com/ClickHouse/ClickHouse
keywords: [clickhouse, analytics, olap, database, sql, column store]
variables:
  - name: CLICKHOUSE_DB
    group: Database
    default: ""
    description: >-
      A database to make on the first start.
  - name: CLICKHOUSE_DEFAULT_ACCESS_MANAGEMENT
    group: Database
    default: "0"
    description: >-
      Set to 1 to let the user manage other users with SQL.
---

# ClickHouse

ClickHouse is an open-source column-oriented database for real-time analytics. It answers SQL over billions of rows in moments, takes in data fast, and reads files, S3 and other databases. The built-in /play page runs queries in your browser.

## Features

- Very fast SQL analytics
- Column storage with compression
- HTTP and native protocols
- Reads S3, files, Kafka and more
- Built-in /play query page

## How to use

1. Open the app's logs and find the CREDENTIALS box.
2. Open http://[ZIMAOS-IP-ADDRESS]:8351/play.
3. Enter the user and password at the top right and run a query.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the password. Then open http://[ZIMAOS-IP-ADDRESS]:8351/play and enter it at the top right.
