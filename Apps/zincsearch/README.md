---
site: https://github.com/zincsearch/zincsearch
source: https://github.com/zincsearch/zincsearch
screenshots: [Search, Users]
keywords: [search engine, full text search, elasticsearch, logs, indexing, api, OpenSearch]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ZINC_WAL_SYNC_INTERVAL
    group: Storage
    default: "1s"
    description: >-
      How often new data is written to disk.
  - name: ZINC_ENABLE_TEXT_KEYWORD_MAPPING
    group: Search
    default: "false"
    description: >-
      true also adds a keyword field to every text field.
  - name: ZINC_PLUGIN_GSE_ENABLE
    group: Search
    default: "false"
    description: >-
      true turns on Chinese word splitting.
---

# ZincSearch

ZincSearch is a search engine for your documents and logs. It speaks the same API as Elasticsearch for adding and searching data, uses little memory, and has a web page to search and manage indexes.

## Features

- Full text search on your documents
- Elasticsearch-style API for adding data
- A web page to search, see indexes and manage users
- Small memory use, one single binary
- Works with Fluent Bit, Vector and other log tools

## How to use

1. Open ZincSearch from the your dashboard.
2. Sign in as admin with the password you typed.
3. Send data with the API, then search it on the page.

## Before you install

Type an admin password in `ZINC_FIRST_ADMIN_PASSWORD` first; ZincSearch refuses to start without one.
