---
site: https://datalust.co/seq
source: https://github.com/datalust/seq-tickets
screenshots: [Log search, Light mode, Errors]
keywords: [seq, logs, structured logging, serilog, opentelemetry, log search]
variables:
  - name: SEQ_FIRSTRUN_ADMINPASSWORD
    group: Login
    default: ""
    description: >-
      The admin password, used on the first start only. Leave it out to
      use the one made on first start, shown in the CREDENTIALS box.
  - name: SEQ_FIRSTRUN_ADMINUSERNAME
    group: Login
    default: "admin"
    description: >-
      The admin username, used on the first start only.
  - name: SEQ_CACHE_SYSTEMRAMTARGET
    group: Server
    default: ""
    description: >-
      Share of memory Seq may use for its cache, like 0.5.
---

# Seq

Seq is a search and analysis server for structured logs. Apps send their logs to it (Serilog, NLog, OpenTelemetry and many more), and you search, filter, chart and set alerts on them in its web page. Seq is free for individual use; teams need a license.

## Features

- Fast search over structured logs
- OpenTelemetry logs and traces
- Dashboards, charts and alerts
- Serilog, NLog, log4net and more
- Free for individual use

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open http://[ZIMAOS-IP-ADDRESS]:8222 and sign in as admin.
3. Send logs to http://[ZIMAOS-IP-ADDRESS]:8223.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the admin password. Apps send logs to port 8223. Seq is free for individual use. By installing you accept its license (EULA).
