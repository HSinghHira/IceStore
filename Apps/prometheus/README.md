---
site: https://prometheus.io/
source: https://github.com/prometheus/prometheus
keywords: [prometheus, monitoring, metrics, time series, alerts, promql, grafana, exporters]
variables:
  - name: RETENTION
    group: Storage
    default: "15d"
    description: >-
      How long to keep metrics, like 30d or 1y.
---

# Prometheus

Prometheus is the open-source monitoring system and time-series database. It scrapes metrics from your servers, containers and apps, stores them, answers PromQL queries and fires alerts, and is the most common data source for Grafana.

## Features

- Scrapes metrics from exporters and apps
- PromQL queries and graphs
- Alert rules for Alertmanager
- Hundreds of exporters for hardware and software
- Works with Grafana

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7999 and run a query, like up.
2. Edit /DATA/AppData/prometheus/data/prometheus.yml in the Files app to add scrape targets, then restart the app.
3. Add http://[ZIMAOS-IP-ADDRESS]:7999 as a Prometheus data source in Grafana.

## Before you install

Start the installation. It is ready in a few seconds. Edit /DATA/AppData/prometheus/data/prometheus.yml to add targets, then restart the app. The page has no login, so keep it on your home network.
