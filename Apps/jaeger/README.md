---
site: https://www.jaegertracing.io/
source: https://github.com/jaegertracing/jaeger
screenshots: [Service monitor, Trace search]
keywords: [jaeger, tracing, distributed tracing, opentelemetry, otlp, observability, zipkin]
---

# Jaeger

Jaeger is the CNCF's distributed tracing platform. Apps send traces over OpenTelemetry, and Jaeger shows each request across your services as a timeline, so you can find slow calls and errors.

## Features

- Traces from OpenTelemetry over gRPC and HTTP
- Timeline of every request
- Service map of your apps
- Compare traces
- Search by service tag and time

## How to use

1. Send traces from your apps to http://[ZIMAOS-IP-ADDRESS]:8122 (OTLP HTTP) or port 8121 (OTLP gRPC).
2. Open http://[ZIMAOS-IP-ADDRESS]:8120 and search for your service.

## Before you install

Start the installation. It is ready in a few seconds. This all-in-one setup keeps traces in memory, so they are gone after a restart. The page has no login, so keep it on your home network.
