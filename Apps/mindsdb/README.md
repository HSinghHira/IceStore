---
site: https://mindsdb.com
source: https://github.com/mindsdb/mindsdb
keywords: [ai, sql, machine learning, databases, llm, data]
variables:
  - name: MINDSDB_USERNAME
    group: Sign-in
    default: ""
    description: >-
      A user name for the editor and HTTP API. Set it together with MINDSDB_PASSWORD; with only one of them MindsDB won't start.
  - name: MINDSDB_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The password for that user. Never add it empty.
  - name: MINDSDB_DEFAULT_LLM_API_KEY
    group: AI
    default: ""
    description: >-
      The API key of your default AI model provider, used by agents and knowledge bases that don't set their own.
  - name: MINDSDB_DEFAULT_EMBEDDING_MODEL_API_KEY
    group: AI
    default: ""
    description: >-
      The API key for the default embedding model used by knowledge bases.
  - name: MINDSDB_GUI_AUTOUPDATE
    group: Server
    default: "true"
    description: >-
      Set to false to stop the editor from updating itself on start.
  - name: MINDSDB_LOG_LEVEL
    group: Logs
    default: "INFO"
    description: >-
      DEBUG, INFO, WARNING or ERROR.
---

# MindsDB

MindsDB is a query engine that connects to your databases, files and apps, and lets AI models and agents work on that data. Ask questions in SQL or plain language, build knowledge bases for search, and serve it all to your own apps.

## Features

- Connects to hundreds of sources: Postgres, MySQL, files, Google Sheets, Slack, GitHub and more
- One SQL dialect across all of them, with joins between sources
- AI models and agents that answer questions about your data
- Knowledge bases for semantic search
- Built-in SQL editor in the browser
- HTTP API, MySQL protocol and an MCP server

## How to use

1. Open the MindsDB editor.
2. Connect a data source with `CREATE DATABASE`, or upload a file.
3. Query it with SQL, or add an AI model and agent to ask questions.

## Before you install

There is no login by default: anyone on your network who opens `http://[ZIMAOS-IP-ADDRESS]:7284` can use MindsDB and the data sources you connect. To require one, add both `MINDSDB_USERNAME` and `MINDSDB_PASSWORD` in the app settings (MindsDB refuses to start with only one, or with an empty value). SQL tools connect with MySQL settings on port 7285, user `mindsdb`. The editor is downloaded on the first start, so that start needs internet and takes about two minutes. Everything is kept in `/DATA/AppData/mindsdb/storage`.
