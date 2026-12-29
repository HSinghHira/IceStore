---
site: https://www.hyperdx.io/
source: https://github.com/hyperdxio/hyperdx
screenshots: [Service health, Log search, Traces, Sessions]
keywords: [hyperdx, clickstack, observability, logs, traces, opentelemetry, datadog]
---

# HyperDX

HyperDX (ClickStack) collects logs, traces, metrics and session replays from your apps through OpenTelemetry, keeps them in ClickHouse and lets you search them all in one page. This all-in-one image has ClickHouse, the collector and the app inside.

## Features

- Logs, traces, metrics and session replays
- OpenTelemetry collector inside
- Fast search on ClickHouse
- Dashboards and alerts
- One container

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8276 and make your account.
2. Send OpenTelemetry data to http://[ZIMAOS-IP-ADDRESS]:8277 (HTTP) or port 8278 (gRPC).
3. Search your data in the page.

## Before you install

The first start takes a minute or two. Open http://[ZIMAOS-IP-ADDRESS]:8276 right after that and make your account, because the first person to open it does that.
