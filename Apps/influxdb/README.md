---
site: https://www.influxdata.com/
source: https://github.com/influxdata/influxdb
screenshots: [Overview]
keywords: [influxdb, time series, database, metrics, telegraf, grafana, home assistant, iot]
variables:
  - name: INFLUXD_REPORTING_DISABLED
    group: Server
    default: "false"
    description: >-
      true stops sending usage data to InfluxData.
  - name: INFLUXD_LOG_LEVEL
    group: Server
    default: "info"
    description: >-
      How much it logs: debug, info or error.
  - name: INFLUXD_STORAGE_CACHE_MAX_MEMORY_SIZE
    group: Server
    default: "1073741824"
    description: >-
      Most memory, in bytes, the write cache may use.
  - name: INFLUXD_QUERY_MEMORY_BYTES
    group: Server
    default: ""
    description: >-
      Most memory, in bytes, one query may use. Blank means no limit.
---

# InfluxDB

InfluxDB is a time series database for metrics, sensor readings and events. Send it data from Telegraf, Home Assistant, Glances, Proxmox or your own scripts, then query, graph and alert on it in its web page or in Grafana. This is InfluxDB 2 with its built-in web page.

## Features

- Time series database with a web page
- Flux and InfluxQL queries
- Dashboards, tasks and alerts
- Buckets with retention times
- API tokens for each app that writes

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8231.
2. Make the first user, an organization and a bucket.
3. Copy the API token it shows and use it in Telegraf, Home Assistant or Grafana.

## Before you install

Start the installation, then open http://[ZIMAOS-IP-ADDRESS]:8231 soon after. The first person to open the page makes the admin user, so do it right away. Keep the API token it shows you; apps need it to write data.
