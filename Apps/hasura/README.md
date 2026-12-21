---
site: https://hasura.io/
source: https://github.com/hasura/graphql-engine
keywords: [graphql, api, rest, database, postgres, backend]
screenshots: [GraphiQL queries in the console]
services:
  - { name: Console, path: /console, icon: monitor }
  - { name: GraphQL API, path: /v1/graphql, icon: code }
variables:
  - name: HASURA_GRAPHQL_ADMIN_SECRET
    group: Security
    default: ""
    description: >-
      Empty uses the one made on first start (shown in the logs).
  - name: HASURA_GRAPHQL_JWT_SECRET
    group: Security
    default: ""
    description: >-
      JWT settings (JSON) to sign users in with your auth provider.
  - name: HASURA_GRAPHQL_UNAUTHORIZED_ROLE
    group: Security
    default: ""
    description: >-
      The role for requests without a token, like anonymous.
  - name: HASURA_GRAPHQL_ENABLE_CONSOLE
    group: General
    default: "true"
    description: >-
      Set false to turn off the web console.
  - name: HASURA_GRAPHQL_DEV_MODE
    group: General
    default: "false"
    description: >-
      Set true for detailed error messages.
  - name: HASURA_GRAPHQL_ENABLE_TELEMETRY
    group: General
    default: "true"
    description: >-
      Set false to stop sending anonymous usage data.
  - name: HASURA_GRAPHQL_CORS_DOMAIN
    group: General
    default: "*"
    description: >-
      Websites allowed to call the API from a browser.
  - name: HASURA_GRAPHQL_LOG_LEVEL
    group: General
    default: "info"
    description: >-
      debug, info, warn or error.
---

# Hasura

Hasura turns your databases into a fast GraphQL and REST API with permissions, in minutes. Point it at PostgreSQL, track your tables, and query, change and subscribe to your data right away. A PostgreSQL database is built in for its metadata and for your own tables.

## Features

- Instant GraphQL queries, mutations and live subscriptions
- Row and column permissions per role
- REST endpoints, actions and remote schemas
- Event triggers and scheduled triggers to call webhooks
- Web console with a data browser and GraphiQL

## How to use

1. Open the app's logs and copy the admin secret from the box marked CREDENTIALS.
2. Open /console and sign in with it.
3. Make a table under Data and query it in the API tab.

## Before you install

Every install makes its own admin secret on first start. It is in the app's logs (the box marked CREDENTIALS); the console asks for it.

The built-in PostgreSQL holds Hasura's metadata and is also connected as the default database for your tables.
