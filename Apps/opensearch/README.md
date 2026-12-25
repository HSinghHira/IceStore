---
site: https://opensearch.org/
source: https://github.com/opensearch-project/OpenSearch
screenshots: [Dashboard, Discover, Anomaly detection on a dashboard]
keywords: [search, analytics, logs, observability, dashboards, Elasticsearch, Kibana, ELK]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: OPENSEARCH_JAVA_OPTS
    group: Server
    default: "-Xms1g -Xmx1g"
    description: >-
      How much memory OpenSearch may use. Give it about half of the app's memory.
  - name: DISABLE_PERFORMANCE_ANALYZER_AGENT_CLI
    group: Server
    default: "true"
    description: >-
      Set to false to run the Performance Analyzer agent.
  - name: OPENSEARCH_DASHBOARDS_I18N_LOCALE
    group: Dashboards
    default: "en"
    description: >-
      The Dashboards language (en or zh-CN).
---

# OpenSearch

OpenSearch is an open source search and analytics engine, forked from Elasticsearch, with OpenSearch Dashboards (forked from Kibana) for exploring and charting the data. Send logs, metrics or documents to its REST API, then search them, build visualizations and dashboards, and set up alerts. Both run inside this one app, with the security plugin on and an admin password made for your install.

## Features

- Full-text search with a REST API that works with Elasticsearch clients and log shippers
- Discover, visualizations and dashboards in OpenSearch Dashboards
- Alerting, anomaly detection and index management
- Users, roles and tenants from the security plugin
- Query Workbench for SQL and PPL queries

## How to use

1. Open the app and sign in as admin with the password from the CREDENTIALS box in the app log.
2. Send data to the REST API on port 7839, signed in as admin, or add sample data from the home page.
3. Create an index pattern, then use Discover and Dashboards.

## Before you install

The admin password is made on the first start and shown in the CREDENTIALS box in the app log. Upstream's demo users (kibanaro, logstash, readall, snapshotrestore, anomalyadmin) are removed, and the Dashboards system user gets its own password. The REST API is on port 7839 over plain http; sign in as admin there too.
