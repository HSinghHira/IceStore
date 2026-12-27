---
site: https://couchdb.apache.org/
source: https://github.com/apache/couchdb
keywords: [couchdb, database, nosql, json, replication, obsidian livesync, pouchdb]
variables:
  - name: COUCHDB_USER
    group: Login
    default: "admin"
    description: >-
      The admin username, used on the first start only.
  - name: COUCHDB_PASSWORD
    group: Login
    default: ""
    description: >-
      The admin password, used on the first start only. Leave it out to
      use the one made on first start, shown in the CREDENTIALS box.
---

# Apache CouchDB

Apache CouchDB is a document database that speaks JSON over HTTP. It syncs and replicates between servers and with PouchDB in browsers and phones, which makes it the back end for offline-first apps and for Obsidian LiveSync. Fauxton, its web admin page, lets you manage databases and documents.

## Features

- JSON documents over a plain HTTP API
- Replication and sync, also with PouchDB
- Fauxton web admin
- MapReduce views and Mango queries
- Back end for Obsidian Self-hosted LiveSync

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open http://[ZIMAOS-IP-ADDRESS]:8219/_utils and sign in as admin.
3. Create a database, or point your app at http://[ZIMAOS-IP-ADDRESS]:8219.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the admin password. Fauxton, the web admin, is at http://[ZIMAOS-IP-ADDRESS]:8219/_utils.
