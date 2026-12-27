---
site: https://questdb.com/
source: https://github.com/questdb/questdb
screenshots: [Web console]
keywords: [questdb, time series, database, sql, influxdb, timescale]
variables:
  - name: QDB_PG_USER
    group: PostgreSQL
    default: "admin"
    description: >-
      The user for PostgreSQL tools.
  - name: QDB_PG_PASSWORD
    group: PostgreSQL
    default: "quest"
    description: >-
      The password for PostgreSQL tools. Upstream's default is quest, so
      set your own.
---

# QuestDB

QuestDB is an open-source time-series database built for speed. It takes in millions of rows a second, answers SQL with time-series extras, and speaks the PostgreSQL wire protocol and InfluxDB line protocol. Its web console runs queries and draws charts.

## Features

- Very fast inserts and queries
- SQL with time-series extras
- PostgreSQL wire protocol
- InfluxDB line protocol
- Web console with charts

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8316 for the web console.
2. Import a CSV or write data with InfluxDB line protocol over HTTP.
3. Connect PostgreSQL tools to port 8317 (user admin, password quest).

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8316 after installing. The web console has no login. The PostgreSQL port uses upstream's admin and quest until you add QDB_PG_PASSWORD in the app settings.
