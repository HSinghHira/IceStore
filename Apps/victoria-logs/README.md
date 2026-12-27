---
site: https://victoriametrics.com/products/victorialogs/
source: https://github.com/VictoriaMetrics/VictoriaLogs
keywords: [victorialogs, logs, log management, loki, elasticsearch, observability]
---

# VictoriaLogs

VictoriaLogs stores logs and searches them fast with its LogsQL language, using little memory and disk. It takes logs from Fluent Bit, Vector, Promtail, OpenTelemetry, syslog and more, and has a built-in search page.

## Features

- Fast log search with LogsQL
- Small memory and disk use
- Many ingestion protocols
- Built-in web search page
- Grafana plugin

## How to use

1. Send logs to http://[ZIMAOS-IP-ADDRESS]:8335 from Fluent Bit, Vector or OpenTelemetry.
2. Open http://[ZIMAOS-IP-ADDRESS]:8335/select/vmui.
3. Search with LogsQL.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8335/select/vmui after installing. The page has no login, so keep it on your home network.
