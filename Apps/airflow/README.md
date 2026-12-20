---
site: https://airflow.apache.org/
source: https://github.com/apache/airflow
keywords: [data pipelines, etl, workflows, scheduler, python, dag, orchestration, Prefect, Luigi]
screenshots: [DAG list, DAG overview, Graph view]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: AIRFLOW__CORE__LOAD_EXAMPLES
    group: General
    default: "True"
    description: >-
      Set False to hide the example DAGs.
  - name: AIRFLOW__CORE__DEFAULT_TIMEZONE
    group: General
    default: "utc"
    description: >-
      Time zone for schedules, like Europe/Berlin.
  - name: AIRFLOW__API__EXPOSE_CONFIG
    group: General
    default: "False"
    description: >-
      Set True to show the config in the UI.
  - name: _PIP_ADDITIONAL_REQUIREMENTS
    group: Setup
    default: ""
    description: >-
      Extra Python packages to install on every start, like
      apache-airflow-providers-http. Slows the start.
---

# Apache Airflow

Apache Airflow runs workflows you write as Python code (DAGs): extract and load data, run scripts, call APIs and chain tasks with retries and schedules. The web UI shows every run, task log and failure. This app runs Airflow in standalone mode, all in one container, for home labs and learning.

## Features

- Workflows as Python code with hundreds of operators
- Schedules, retries, backfills and dependencies
- Web UI with run history, graphs and task logs
- Connections and variables for your services
- REST API and plugins

## How to use

1. Open the app's logs and find the admin password Airflow printed on first start.
2. Sign in as admin.
3. Put your DAG files in /DATA/AppData/airflow/home/dags.

## Before you install

The admin password is printed in the app's logs on the first start and saved in /DATA/AppData/airflow/home.

This is Airflow's standalone mode (SQLite, one scheduler, sequential tasks), meant for trying Airflow and small home jobs.
