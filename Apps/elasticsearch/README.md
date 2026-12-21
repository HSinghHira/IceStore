---
site: https://www.elastic.co/elasticsearch
source: https://github.com/elastic/elasticsearch
keywords: [search engine, full-text search, analytics, database, logs, Algolia]
services:
  - { name: REST API, path: /, icon: server }
---

# Elasticsearch

Elasticsearch is a fast search and analytics engine. Apps send it documents and ask it questions over a REST API: full-text search, filters, aggregations and vector search. This app runs one node for your home server, with sign-in on. It has no web page of its own; use it from other apps, or add Kibana or another dashboard.

## Features

- Full-text search with relevance scoring and many languages
- Aggregations and analytics over large data
- Vector and hybrid search for AI apps
- JSON documents, no fixed schema needed
- Sign-in with users and roles

## How to use

1. Find the elastic user's password in the app's logs, in the box marked CREDENTIALS.
2. Point your app at `http://[ZIMAOS-IP-ADDRESS]:7275` with the user `elastic` and that password.
3. Test it in a browser: open the address and sign in. You see the cluster name and version.

## Before you install

The app makes a random password for the `elastic` user on the first start and shows it in the app's logs, in the box marked CREDENTIALS (it is also saved in `/DATA/AppData/elasticsearch/icestore/elastic_password`). Set `ELASTIC_PASSWORD` to pick your own. Elasticsearch gets 1 GB of memory (`ES_JAVA_OPTS=-Xms1g -Xmx1g`); keep both numbers the same. The API is plain http on your home network; put a reverse proxy with https in front of it before you reach it from the internet. Elasticsearch settings go in the app settings as variables with dots in their names, like `indices.query.bool.max_clause_count`, the way upstream's Docker image reads them. The first start takes a minute or two.
