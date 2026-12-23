---
site: https://kestra.io
source: https://github.com/kestra-io/kestra
screenshots: [Flow editor]
keywords: [workflow, orchestration, automation, data pipelines, scheduler, Airflow, n8n]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: KESTRA_CONFIGURATION
    group: Advanced
    default: ""
    description: >-
      Your own Kestra settings as YAML. Empty: PostgreSQL inside, storage
      in /data/storage.
  - name: KESTRA_USAGE_REPORT
    group: Privacy
    default: "false"
    description: >-
      true sends Kestra anonymous usage data.
  - name: JAVA_OPTS
    group: Advanced
    default: ""
    description: >-
      Java options, like -Xmx2g to give Kestra more memory.
---

# Kestra

Kestra is an event-driven orchestration platform. Write workflows in YAML or build them in the no-code editor, run them on a schedule or when something happens, and follow every run in a clean UI with logs, outputs and retries. Hundreds of plugins connect it to databases, clouds, APIs and scripts.

## Features

- Flows in YAML or with the no-code editor
- Schedules, webhooks and event triggers
- Hundreds of plugins for data and infrastructure
- Python, shell and other scripts
- Run history with logs, outputs and retries
- Namespaces, secrets, dashboards and an AI copilot

## How to use

1. Open Kestra and make your admin account on the setup page.
2. Open Flows and click Create.
3. Write or build your flow, save it and click Execute.

## Before you install

Make your admin account on the setup page right after the install. Kestra and PostgreSQL run in one container. Upstream also mounts the Docker socket so scripts can run in their own containers; this build does not, so scripts run inside the Kestra container (the Process task runner).
