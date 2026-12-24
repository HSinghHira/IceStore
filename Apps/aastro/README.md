---
site: https://capricont.github.io/aastro-docs/
source: https://github.com/voidrunner3074/aastro
keywords: [api gateway, microservices, aggregation, fan-out, reverse proxy, circuit breaker, KrakenD, Kong]
services:
  - { name: Example route, path: /api/example, icon: code }
---

# Aastro

Aastro is an API gateway for your own services. One request comes in, Aastro calls several upstream services in parallel, and sends one merged answer back. Timeouts, retries and circuit breakers are set per upstream, and every route is described in a YAML file, no code needed. It has no web page: you talk to it with HTTP requests.

## Features

- Parallel fan-out to several upstreams per route
- Merge, array or namespace the answers, with a conflict policy
- Best-effort mode answers with partial data when an upstream is down
- Timeouts, retries and circuit breakers per upstream
- Streaming routes for SSE and long-lived responses
- Rate limiting, CORS and plugins
- Prometheus metrics and OpenTelemetry tracing

## How to use

1. Install the app. A starter config with one example route is made for you.
2. Open the app: it calls the example route `/api/example` and shows a small JSON answer.
3. Open `aastro.yaml` in the Files app (`AppData/aastro/data`), replace the example with your own routes, and restart the app. Every option is explained in upstream's [sample.config.yaml](https://github.com/voidrunner3074/aastro/blob/main/sample.config.yaml).

## Before you install

Aastro has no web page and no login. Port 7666 is the gateway; anyone who can reach it can use your routes, so keep it inside your network or behind a reverse proxy. Port 7667 is the admin port with `/__health`, `/__ready` and Prometheus `/metrics`. All settings are in `aastro.yaml`, not in environment variables. Keep `gateway.server.port: 7805` and `gateway.admin.port: 9090` in that file, or the published ports stop working.
