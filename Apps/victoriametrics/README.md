---
site: https://victoriametrics.com/
source: https://github.com/VictoriaMetrics/VictoriaMetrics
keywords: [victoriametrics, metrics, time series, monitoring, prometheus, database, grafana]
---

# VictoriaMetrics

VictoriaMetrics is a fast, cost-saving time-series database and monitoring solution. It accepts Prometheus remote write, InfluxDB line protocol, Graphite and OpenTSDB data, answers PromQL and MetricsQL queries and has its own query UI.

## Features

- Stores metrics in little disk space
- Accepts Prometheus InfluxDB Graphite and OpenTSDB data
- PromQL and MetricsQL queries
- Works as a Grafana data source
- Built-in vmui query page

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7897/vmui to see the query page.
2. Send metrics to http://[ZIMAOS-IP-ADDRESS]:7897/api/v1/write from Prometheus or another agent.
3. Add http://[ZIMAOS-IP-ADDRESS]:7897 as a Prometheus data source in Grafana.

## Before you install

Start the installation. It is ready in a few seconds. Open http://[ZIMAOS-IP-ADDRESS]:7897/vmui for the query page. The page has no login, so keep it on your home network.
