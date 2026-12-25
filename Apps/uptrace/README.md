---
site: https://uptrace.dev/
source: https://github.com/uptrace/uptrace
screenshots: [Metrics dashboard, System overview, Alerts, Span filters]
keywords: [observability, tracing, apm, opentelemetry, logs, metrics, Datadog, Jaeger, Grafana]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ADMIN_EMAIL
    group: Admin
    default: "admin@uptrace.local"
    description: >-
      The email of the admin account.
  - name: UPTRACE_LOG_LEVEL
    group: Server
    default: "INFO"
    description: >-
      How much the log shows: DEBUG, INFO, WARN or ERROR.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your SMTP server
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Your SMTP port.
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      Your SMTP user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Your SMTP password.
  - name: SMTP_FROM
    group: Email
    default: "uptrace@example.com"
    description: >-
      The address alert email comes from.
  - name: TELEGRAM_BOT_TOKEN
    group: Alerts
    default: ""
    description: >-
      A Telegram bot token
  - name: UPTRACE_LICENSE_KEY
    group: Server
    default: ""
    description: >-
      An Uptrace license key
---

# Uptrace

Uptrace is an observability tool built on OpenTelemetry and ClickHouse. Point your apps' OpenTelemetry exporters at it and see distributed traces, logs, metrics and errors together, with service maps, dashboards, alerts and a query language for spans and logs. ClickHouse, PostgreSQL and Redis run inside this one app.

## Features

- Distributed tracing with a service graph
- Logs and events next to the traces they belong to
- Metrics with ready-made and custom dashboards
- Alerts by email, Slack, Telegram and webhooks
- OTLP over gRPC and HTTP, and Prometheus, Zipkin and Vector ingest
- Fast search over billions of spans with ClickHouse

## How to use

1. Set PUBLIC_URL to the address you open Uptrace on before you install.
2. Open the app log. The CREDENTIALS box shows the admin email, password and the first project's DSN.
3. Configure your app's OpenTelemetry exporter with that DSN, then open Uptrace to see its traces.

## Before you install

Uptrace puts PUBLIC_URL in the DSN your apps send data to, so set it to http://[ZIMAOS-IP-ADDRESS]:7835 with your ZimaOS IP address before you install. The admin password and the first project's token are made on the first start and shown in the CREDENTIALS box in the app log. Apps send OTLP over HTTP to port 7835 and over gRPC to port 7836.
