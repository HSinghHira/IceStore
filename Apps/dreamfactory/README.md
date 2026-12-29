---
site: https://www.dreamfactory.com/
source: https://github.com/dreamfactorysoftware/dreamfactory
screenshots: [Services]
keywords: [REST API, API generator, database API, API gateway, OpenAPI, MCP, Hasura, PostgREST]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ADMIN_PASSWORD
    group: Accounts
    default: ""
    description: >-
      Password for the first admin, at least 16 characters. Blank uses the one made for your install.
  - name: ADMIN_FIRST_NAME
    group: Accounts
    default: "FirstName"
    description: >-
      First admin's first name.
  - name: ADMIN_LAST_NAME
    group: Accounts
    default: "LastName"
    description: >-
      First admin's last name.
  - name: PUBLIC_URL
    group: Network
    default: "http://[ZIMAOS-IP-ADDRESS]:7499"
    description: >-
      Address shown in the CREDENTIALS box.
  - name: HTTPS_HEADER
    group: Network
    default: "off"
    description: >-
      Set to on behind a reverse proxy with HTTPS, so DreamFactory makes https links.
  - name: EXTERNAL_IP
    group: Network
    default: ""
    description: >-
      Public address used in generated links.
  - name: DF_OUTBOUND_ALLOWED_HOSTS
    group: Network
    default: ""
    description: >-
      Internal hosts or IP ranges that remote web services may call, comma separated.
  - name: APP_LOG_LEVEL
    group: Logs
    default: "warning"
    description: >-
      Log level: debug, info, warning or error.
  - name: LOG_TO_STDOUT
    group: Logs
    default: ""
    description: >-
      true also writes DreamFactory's log to the app log.
  - name: JWT_TTL
    group: Sessions
    default: ""
    description: >-
      Minutes a sign-in token lasts.
  - name: ENABLE_MCP_DAEMON
    group: AI
    default: ""
    description: >-
      true starts the MCP server for AI assistants.
  - name: SSMTP_mailhub
    group: Email
    default: ""
    description: >-
      SMTP server and port for outgoing email, like smtp.example.com:587.
  - name: SSMTP_AuthUser
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: SSMTP_AuthPass
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: SSMTP_UseSTARTTLS
    group: Email
    default: ""
    description: >-
      YES to use STARTTLS.
---

# DreamFactory

DreamFactory turns a database into a secure REST API in minutes. Connect MySQL, PostgreSQL, SQL Server, Oracle, MongoDB, SQLite and more, and it generates endpoints for every table, view and stored procedure, with live API docs. API keys, roles and rate limits decide who can do what, and server-side scripts add your own logic. An MCP server lets AI tools use your data through the same rules.

## Features

- REST APIs generated from your databases
- Live OpenAPI docs for every service
- API keys, roles and rate limits
- Server-side scripting on requests and responses
- File storage, email and remote web services as APIs
- MCP server for AI assistants

## How to use

1. Open DreamFactory and sign in with the email and password from the CREDENTIALS box in the app's log.
2. Under API Generation, add a database connection; DreamFactory makes its API and docs.
3. Make a role and an API key under Security, then call the API with that key.

## Before you install

DreamFactory makes its first admin for you. Sign in with the email and password from the CREDENTIALS box in the app's log. The system database is SQLite in the storage folder; the databases you turn into APIs are your own and stay where they are.
