---
site: https://solr.apache.org
source: https://github.com/apache/solr
screenshots: [Dashboard, Query screen, Collection overview]
keywords: [search, full-text search, Lucene, Elasticsearch, index, vector search, database]
services:
  - { name: Admin page, path: /solr/, icon: search }
variables:
  - name: SOLR_JAVA_MEM
    group: Memory
    default: ""
    description: >-
      Java memory options instead of SOLR_HEAP, like -Xms512m -Xmx2g.
  - name: SOLR_OPTS
    group: General
    default: ""
    description: >-
      Extra Solr start options.
  - name: SOLR_MODULES
    group: General
    default: ""
    description: >-
      Solr modules to load, separated by commas, like extraction,langid.
  - name: SOLR_ULIMIT_CHECKS
    group: General
    default: "false"
    description: >-
      Set false to hide the open files warning in the logs.
---

# Apache Solr

Apache Solr is the search platform behind many large websites. It indexes your documents and gives back fast full-text search with facets, highlighting, spelling suggestions, geo search and vector search, all through a simple HTTP API. Apps like Nextcloud, Dovecot, Drupal and Islandora can use it as their search engine.

## Features

- Full-text search with ranking, facets and highlighting
- Vector (dense) search for AI apps
- JSON, XML and CSV indexing over HTTP
- Admin page to create collections and try queries
- SolrCloud mode with a built-in ZooKeeper

## How to use

1. Open the Solr admin page.
2. Create a collection under Collections, or from the app terminal with: solr create -c mycollection.
3. Send documents to http://[ZIMAOS-IP-ADDRESS]:7926/solr/mycollection/update and search them at /select.

## Before you install

Solr is a search server for other apps and for developers: it has an admin page at `http://[ZIMAOS-IP-ADDRESS]:7926/solr/` and an HTTP API, but no sign-in by default, so keep it on your home network. Solr 10 runs in SolrCloud mode with a built-in ZooKeeper; create collections on the admin page or with `solr create -c <name>` in the app terminal. Give it memory with `SOLR_HEAP`.
