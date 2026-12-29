---
site: https://d8a.tech/
source: https://github.com/d8a-tech/d8a
screenshots: [Dashboard, Light mode, Locations]
keywords: [analytics, web analytics, GA4, Google Analytics, Matomo, clickstream, warehouse, ClickHouse, BigQuery]
variables:
  - name: SESSIONS_TIMEOUT
    group: Sessions
    default: "30m"
    description: >-
      How long without a hit before a session ends.
  - name: WAREHOUSE_FILES_MAX_SEGMENT_AGE
    group: Files
    default: "1h"
    description: >-
      How often files are closed and written.
  - name: WAREHOUSE_FILES_COMPRESSION
    group: Files
    default: ""
    description: >-
      Compression: gzip for csv; snappy, gzip or zstd for parquet.
  - name: WAREHOUSE_TABLE
    group: Warehouse
    default: "events"
    description: >-
      Name of the events table.
  - name: WAREHOUSE_CLICKHOUSE_HOST
    group: ClickHouse
    default: ""
    description: >-
      ClickHouse host (WAREHOUSE_DRIVER=clickhouse).
  - name: WAREHOUSE_CLICKHOUSE_PORT
    group: ClickHouse
    default: "9000"
    description: >-
      ClickHouse native port.
  - name: WAREHOUSE_CLICKHOUSE_DATABASE
    group: ClickHouse
    default: ""
    description: >-
      ClickHouse database.
  - name: WAREHOUSE_CLICKHOUSE_USERNAME
    group: ClickHouse
    default: ""
    description: >-
      ClickHouse user.
  - name: WAREHOUSE_CLICKHOUSE_PASSWORD
    group: ClickHouse
    default: ""
    description: >-
      ClickHouse password.
  - name: WAREHOUSE_BIGQUERY_PROJECT_ID
    group: BigQuery
    default: ""
    description: >-
      BigQuery project (WAREHOUSE_DRIVER=bigquery).
  - name: WAREHOUSE_BIGQUERY_DATASET_NAME
    group: BigQuery
    default: ""
    description: >-
      BigQuery dataset.
  - name: WAREHOUSE_BIGQUERY_CREDS_JSON
    group: BigQuery
    default: ""
    description: >-
      Service account JSON (raw or base64).
  - name: PROPERTY_ID
    group: Property
    default: ""
    description: >-
      Property ID written with every event.
  - name: PROPERTY_NAME
    group: Property
    default: ""
    description: >-
      Property name.
---

# d8a

d8a receives the same tracking requests that Google Analytics 4 (and Matomo) tags send, builds sessions and attribution on your server and writes clean, flat tables to files, ClickHouse or BigQuery. Keep your existing GA4 tags and point them at d8a, or send copies of the hits to both. This app writes CSV files into its data folder by default, ready for any BI tool.

## Features

- Speaks the GA4 gtag and Matomo tracking protocols
- Sessions, source, medium and attribution built on the server
- Flat, documented event schema with no nested arrays
- Writes CSV or Parquet files, ClickHouse or BigQuery
- Traffic filters and excluded URL parameters
- No cookies banner needed when used with the d8a tracker

## How to use

1. Add the d8a server to your GA4 tag, or send gtag hits to http://[ZIMAOS-IP-ADDRESS]:8391/g/collect.
2. Visit your site to send some page views.
3. Open the Files app and look in /DATA/AppData/d8a/data/warehouse for the CSV files (written once an hour).
4. Load them into your BI tool, or switch WAREHOUSE_DRIVER to clickhouse.

## Before you install

d8a has no dashboard. It collects tracking hits and writes them as files to /DATA/AppData/d8a/data/warehouse, or to ClickHouse or BigQuery. Websites must reach the app over https, so put a reverse proxy or tunnel with your domain in front of port 8391.
