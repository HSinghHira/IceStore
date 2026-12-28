---
site: https://pgdog.dev
source: https://github.com/pgdogdev/pgdog
keywords: [PostgreSQL, connection pooler, PgBouncer, load balancer, sharding, proxy, database]
variables:
  - name: PGDOG_ADMIN_PASSWORD
    group: Security
    default: ""
    description: >-
      Password of PgDog's admin database. Blank uses the one made on the first
      start.
  - name: RUST_LOG
    group: Logs
    default: "info"
    description: >-
      Log level (error, warn, info, debug).
---

# PgDog

PgDog sits between your apps and PostgreSQL. It pools connections like PgBouncer, spreads read queries over replicas, checks the health of each server and fails over, and can shard tables across several databases. Point your apps at PgDog instead of PostgreSQL; nothing else changes. It is written in Rust and has a PgBouncer-style admin database and Prometheus metrics.

## Features

- Transaction and session connection pooling
- Load balancing over replicas with health checks
- Sharding by column, with query routing
- PgBouncer-style admin database
- Prometheus (OpenMetrics) endpoint
- Written in Rust, multi-threaded

## How to use

1. Set PGDOG_SERVER_HOST, PGDOG_DATABASE, PGDOG_USER and PGDOG_PASSWORD in the app settings.
2. Point your apps at your ZimaOS IP on port 8480 instead of PostgreSQL's port.
3. Read pool stats with psql -U admin admin on port 8480, or Prometheus metrics on port 8479.

## Before you install

PgDog needs a PostgreSQL server you already run. Set PGDOG_SERVER_HOST, PGDOG_DATABASE, PGDOG_USER and PGDOG_PASSWORD in the app settings first. The settings are written to pgdog.toml and users.toml in the data folder on the first start. To change them later, edit those files and restart the app.
