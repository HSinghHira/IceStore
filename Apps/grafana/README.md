---
site: https://grafana.com/oss/grafana/
source: https://github.com/grafana/grafana
keywords: [grafana, dashboards, monitoring, metrics, prometheus, influxdb, charts, observability]
variables:
  - name: GF_SECURITY_ADMIN_PASSWORD
    group: Login
    default: ""
    description: >-
      The admin password on first start. Leave it out to use the
      one made for you, shown in the CREDENTIALS box. It has no
      effect after the first start.
  - name: GF_SERVER_ROOT_URL
    group: Server
    default: ""
    description: >-
      The address people use to open Grafana, for links in alerts
      and emails, like http://192.168.1.20:7997.
  - name: GF_INSTALL_PLUGINS
    group: Plugins
    default: ""
    description: >-
      Plugins to install on start, separated by commas.
  - name: GF_USERS_ALLOW_SIGN_UP
    group: Login
    default: "false"
    description: >-
      Set to true to let people make their own accounts.
  - name: GF_AUTH_ANONYMOUS_ENABLED
    group: Login
    default: "false"
    description: >-
      Set to true to let people see dashboards without signing in.
  - name: GF_SMTP_ENABLED
    group: Email
    default: "false"
    description: >-
      Set to true to send alert and invite emails; also set
      GF_SMTP_HOST, GF_SMTP_USER, GF_SMTP_PASSWORD and
      GF_SMTP_FROM_ADDRESS.
  - name: GF_ANALYTICS_REPORTING_ENABLED
    group: Server
    default: "true"
    description: >-
      Set to false to stop the anonymous usage report.
---

# Grafana

Grafana is the open-source platform for dashboards and alerts. Connect Prometheus, InfluxDB, Loki, PostgreSQL, MySQL and dozens of other data sources, build dashboards with graphs and tables, and get alerts when something looks wrong.

## Features

- Dashboards with graphs gauges tables and maps
- Dozens of data sources
- Alerts to email Slack Discord and more
- Thousands of ready-made dashboards to import
- Users teams and folders

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open http://[ZIMAOS-IP-ADDRESS]:7997 and sign in as admin with that password.
3. Add a data source, like Prometheus at http://[ZIMAOS-IP-ADDRESS]:7999, and import a dashboard.

## Before you install

The admin password is in the CREDENTIALS box in the app's logs, and in /DATA/AppData/grafana/data/.icestore-secrets.env. Type data source addresses with your ZimaOS IP, not localhost.
