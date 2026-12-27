---
site: https://www.parseable.com/
source: https://github.com/parseablehq/parseable
keywords: [parseable, logs, log management, observability, opentelemetry, search, sql, elasticsearch]
variables:
  - name: P_PASSWORD
    group: Login
    default: ""
    description: >-
      The admin password. Leave it out to use the one made on
      first start.
  - name: P_USERNAME
    group: Login
    default: "admin"
    description: >-
      The admin username.
  - name: P_SEND_ANONYMOUS_USAGE_DATA
    group: Server
    default: "true"
    description: >-
      Set to false to stop the anonymous usage report.
---

# Parseable

Parseable is a fast observability platform for logs, metrics and traces. Send data over HTTP or OpenTelemetry, keep it in compact Parquet files and search it with SQL, with dashboards and alerts in its web page.

## Features

- Logs metrics and traces in one place
- OpenTelemetry and HTTP ingestion
- SQL queries and filters
- Dashboards and alerts
- Compact Parquet storage

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open http://[ZIMAOS-IP-ADDRESS]:8113 and sign in as admin.
3. Make a dataset and send logs to http://[ZIMAOS-IP-ADDRESS]:8113/api/v1/ingest.

## Before you install

The admin password is in the CREDENTIALS box in the app's logs. Logs are kept on the local disk in /DATA/AppData/parseable/data.
