---
site: https://github.com/grafana/docker-otel-lgtm
source: https://github.com/grafana/docker-otel-lgtm
keywords: [observability, opentelemetry, OTLP, metrics, logs, traces, Grafana, Prometheus, Loki, Tempo, Datadog]
services:
  - { name: Grafana, path: /, icon: monitor }
variables:
  - name: GF_AUTH_ANONYMOUS_ENABLED
    group: Grafana sign-in
    default: "true"
    description: >-
      Set to false to ask for a sign-in (admin / admin on the first
      sign-in, then change it).
  - name: GF_AUTH_ANONYMOUS_ORG_ROLE
    group: Grafana sign-in
    default: "Admin"
    description: >-
      What visitors without a sign-in may do: Admin, Editor or Viewer.
  - name: GF_PLUGINS_PREINSTALL
    group: Grafana
    default: ""
    description: >-
      Grafana plugins to install on start, comma separated.
  - name: ENABLE_LOGS_ALL
    group: Logs
    default: "false"
    description: >-
      true prints the logs of every component, not just errors.
---

# OTEL LGTM

OTEL LGTM is Grafana's ready-made OpenTelemetry backend in a single container. Send metrics, logs, traces and profiles from your apps over OTLP, then look at them in Grafana. The OpenTelemetry Collector, Prometheus, Loki, Tempo, Pyroscope and Grafana are all inside and already wired together.

## Features

- One OTLP endpoint for metrics, logs, traces and profiles
- Grafana with the data sources already set up
- Prometheus for metrics, Loki for logs, Tempo for traces, Pyroscope for profiles
- Ready dashboards for common OpenTelemetry data
- Made for development, testing and home labs

## How to use

1. Open Grafana. You are signed in as an admin straight away.
2. Point your apps' OpenTelemetry exporter at http://[ZIMAOS-IP-ADDRESS]:7908 (HTTP) or port 7907 (gRPC).
3. Use Explore in Grafana to look at your metrics, logs and traces.

## Before you install

Grafana lets everyone in as an admin with no sign-in, which is upstream's default for this development image, so keep port 7906 on your home network, or set `GF_AUTH_ANONYMOUS_ENABLED=false` (then sign in as admin / admin and change it). Send data to `http://[ZIMAOS-IP-ADDRESS]:7908` (OTLP over HTTP) or port 7907 (gRPC). Upstream builds this image for development, demos and testing rather than for large production setups.
