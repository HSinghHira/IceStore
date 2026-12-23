---
site: https://taleshape.com
source: https://github.com/taleshape-com/shaper
screenshots: [SQL dashboard editor]
keywords: [dashboards, sql, duckdb, analytics, charts, reports, Metabase, Grafana]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SHAPER_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much Shaper writes to its log: debug, info, warn or error.
  - name: SHAPER_INIT_SQL
    group: Database
    default: ""
    description: >-
      SQL that runs when DuckDB starts, like ATTACH statements for other
      databases.
  - name: SHAPER_BASEPATH
    group: Web
    default: "/"
    description: >-
      The path Shaper runs under, when it sits behind a reverse proxy on a
      sub path.
---

# Shaper

Shaper turns SQL into dashboards. Write a query with DuckDB, and Shaper draws the charts, tables and filters for you. Share dashboards, embed them in other sites, or send them as PDF and CSV reports.

## Features

- Dashboards written in plain SQL
- Powered by DuckDB, so it reads CSV, Parquet, JSON and databases
- Charts, tables, filters and variables
- Scheduled reports and alerts
- Embed dashboards in your own site
- Users and API keys

## How to use

1. Open Shaper from the ZimaOS dashboard.
2. Open Admin and make your first user, so a sign-in is needed.
3. Click New and write SQL to build your first dashboard.

## Before you install

Nothing needs to be set. Shaper has no sign-in until the first user is made, so open Admin and make one right after the install.
