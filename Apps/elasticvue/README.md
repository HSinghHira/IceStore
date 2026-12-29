---
site: https://elasticvue.com/
source: https://github.com/cars10/elasticvue
screenshots: [Dashboard, Indices, REST, Dark mode]
keywords: [elasticvue, elasticsearch, opensearch, gui, search, admin, kibana]
variables:
  - name: ELASTICVUE_CLUSTERS
    group: Clusters
    default: ""
    description: >-
      Clusters to show on start, as JSON like
      [{"name":"home","uri":"http://192.168.1.20:9200"}].
---

# Elasticvue

Elasticvue is a free and open-source GUI for Elasticsearch and OpenSearch. See cluster health, nodes and shards, browse and edit documents, manage indices and snapshots and run REST queries.

## Features

- Cluster nodes and shard overview
- Browse search and edit documents
- Index and alias management
- REST query editor
- Several clusters in one list

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7976.
2. Add your cluster with its address, like http://192.168.1.20:9200.
3. Browse indices and documents or open the REST tab.

## Before you install

Start the installation. It is ready in a few seconds. Your cluster must allow requests from this page (CORS), as the Elasticvue docs explain. Connections are kept in your browser only.
