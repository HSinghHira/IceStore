---
site: https://quickwit.io/
source: https://github.com/quickwit-oss/quickwit
keywords: [quickwit, search engine, logs, traces, observability, elasticsearch, opentelemetry]
---

# Quickwit

Quickwit is a search engine built for logs and traces. It indexes huge amounts of data on cheap storage, answers Elasticsearch-style queries in under a second, takes OpenTelemetry data and works with Grafana and Jaeger.

## Features

- Fast full-text search on logs
- OpenTelemetry logs and traces
- Elasticsearch-compatible API
- Grafana and Jaeger support
- Web UI to search and see indexes

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7986/ui.
2. Make an index and send data to http://[ZIMAOS-IP-ADDRESS]:7986/api/v1.
3. Search it in the UI, or add Quickwit as a Grafana data source.

## Before you install

Start the installation. It is ready in a few seconds. The page and API have no login, so keep them on your home network.
