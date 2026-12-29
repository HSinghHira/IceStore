---
site: https://zipkin.io/
source: https://github.com/openzipkin/zipkin
screenshots: [Trace view, Dependencies]
keywords: [zipkin, tracing, distributed tracing, observability, latency, jaeger]
---

# Zipkin

Zipkin is a distributed tracing system. Apps send timing data, and Zipkin shows each request across your services, with a dependency diagram and search, to help find latency problems.

## Features

- Collects traces over HTTP
- Timeline view of each request
- Dependency diagram of services
- Search by service and duration
- Works with OpenTelemetry and Brave

## How to use

1. Send spans to http://[ZIMAOS-IP-ADDRESS]:8123/api/v2/spans from your apps.
2. Open http://[ZIMAOS-IP-ADDRESS]:8123 and run a query.

## Before you install

Start the installation. It is ready in about ten seconds. Traces are kept in memory, so they are gone after a restart. The page has no login, so keep it on your home network.
