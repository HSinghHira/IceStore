---
site: https://github.com/rootprint/rootprint
source: https://github.com/rootprint/rootprint
screenshots: [Log search, Traces, Service overview]
keywords: [logs, traces, observability, OpenTelemetry, search, Quickwit, Datadog, Grafana Loki]
variables:
  - name: BETTER_AUTH_SECRET
    group: Security
    default: ""
    description: >-
      Sign-in signing secret, at least 32 characters. Blank makes one on the first
      start and keeps it in the database.
  - name: TRUST_PROXY_HOPS
    group: Network
    default: "0"
    description: >-
      Number of reverse proxies in front of Rootprint that set X-Forwarded-For.
  - name: FRONTEND_URL
    group: Network
    default: ""
    description: >-
      Extra allowed CORS origin, for a web interface hosted elsewhere.
  - name: LOG_LEVEL
    group: Logging
    default: "info"
    description: >-
      Server log level (trace, debug, info, warn, error).
  - name: OIDC_ISSUER_URL
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect issuer address for single sign-on. Set all three OIDC values
      or none.
  - name: OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect client ID.
  - name: OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      OpenID Connect client secret.
---

# Rootprint

Rootprint collects logs and traces from your services and makes them searchable in a fast web interface. Send data with OpenTelemetry (OTLP), NDJSON over HTTP, or from Kafka, Kinesis and SQS, then search every line by text or field, follow a trace across services, build histograms and share saved searches. This app runs Rootprint with its PostgreSQL database inside and the Quickwit search engine as a second container that keeps its indexes in the app's data folder (or in S3-compatible storage if you point it there).

## Features

- Full-text search over logs and traces
- OpenTelemetry OTLP, NDJSON, Kafka, Kinesis and SQS ingest
- Trace view across services
- Histograms, field values and saved searches
- Users, roles, ingest keys and OpenID Connect sign-in
- Indexes kept by Quickwit, locally or on S3

## How to use

1. Open the app and create the first admin account.
2. Open Send data and follow the guide for your source; its first step makes an ingest key.
3. Search your logs and traces from the Search page.

## Before you install

Replace [ZIMAOS-IP-ADDRESS] in ORIGIN with your ZimaOS IP address before you install. Sign-in does not work when ORIGIN does not match the address in your browser. Create the first admin account right after installing. The first person to open the app gets it.
