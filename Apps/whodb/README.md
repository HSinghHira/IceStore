---
site: https://whodb.com/
source: https://github.com/clidey/whodb
screenshots: [Tables, Data view, Schema graph]
keywords: [whodb, database, sql, postgres, mysql, sqlite, mongodb, redis, adminer]
variables:
  - name: WHODB_OLLAMA_HOST
    group: AI
    default: ""
    description: >-
      Address of an Ollama server for the chat-with-your-data
      feature.
---

# WhoDB

WhoDB is a fast, lightweight database explorer. Connect to PostgreSQL, MySQL, MariaDB, SQLite, MongoDB, Redis, ClickHouse or Elasticsearch, browse and edit tables, see a schema graph and run queries.

## Features

- Postgres MySQL MariaDB SQLite and more
- MongoDB Redis and Elasticsearch too
- Edit rows in a spreadsheet-like grid
- Schema graph of your tables
- Query editor

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7977.
2. Pick the database type and type its address, like 192.168.1.20, with the user and password.
3. Browse tables or open the query editor.

## Before you install

Start the installation. It is ready in a few seconds. Type database addresses with your ZimaOS IP, not localhost. For SQLite, put the file in /DATA/AppData/whodb/data.
