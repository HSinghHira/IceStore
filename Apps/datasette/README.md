---
source: https://github.com/simonw/datasette
keywords: [sqlite, data, database, data exploration, publishing, api]
screenshots: [Table view with facets]
services:
  - { name: Web App, path: /, icon: globe }
---

# Datasette

Datasette opens SQLite databases in your browser. Browse tables, filter and sort with a click, facet by any column, write SQL, and get every result as JSON or CSV. Drop .db files into its data folder and they show up.

## Features

- Browse, filter, sort and facet any table
- Run SQL queries and share them as links
- JSON and CSV for every table and query
- Full-text search for tables that have it
- Maps, charts and more with plugins

## How to use

1. Copy a SQLite .db file into /DATA/AppData/datasette/data with the Files app.
2. Restart Datasette.
3. Open Datasette and click the database.

## Before you install

Datasette shows every .db file in /DATA/AppData/datasette/data. Add or remove files, then restart the app. It opens them for reading and writing, but the web page itself only reads.

It has no password. Anyone on your home network can read the data.
