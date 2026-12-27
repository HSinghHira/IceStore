---
site: https://www.prefect.io/
source: https://github.com/PrefectHQ/prefect
keywords: [prefect, workflow, orchestration, python, data pipelines, airflow, scheduler]
variables:
  - name: PREFECT_SERVER_API_AUTH_STRING
    group: Login
    default: ""
    description: >-
      A user:password pair. When set, the dashboard and API ask for it
      (basic auth), and clients need PREFECT_API_AUTH_STRING.
  - name: PREFECT_UI_API_URL
    group: Server
    default: ""
    description: >-
      The API address the web UI calls, if it is not the same address,
      like http://192.168.1.20:8179/api.
  - name: PREFECT_LOGGING_LEVEL
    group: Server
    default: "INFO"
    description: >-
      How much the server logs: DEBUG, INFO or WARNING.
---

# Prefect

Prefect is a workflow orchestration tool for Python. Turn Python functions into flows and tasks, schedule them, retry them on failure and watch every run in the dashboard. This app runs the Prefect server and its web UI on your home server; your flows run wherever you start them and report to it.

## Features

- Dashboard of flows, runs and logs
- Schedules, retries and caching
- Work pools and deployments
- Automations and notifications
- Runs saved in a SQLite database

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8179.
2. On your computer, run prefect config set PREFECT_API_URL=http://[ZIMAOS-IP-ADDRESS]:8179/api.
3. Run a Python flow there. It shows up in the dashboard.

## Before you install

Start the installation. It is ready in about half a minute. The dashboard has no login by default. Set PREFECT_SERVER_API_AUTH_STRING (like admin:password) in the app settings to ask for one. Point your Prefect clients at http://[ZIMAOS-IP-ADDRESS]:8179/api.
