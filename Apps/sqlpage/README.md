---
site: https://sql-page.com
source: https://github.com/sqlpage/SQLPage
keywords: [sql, low-code, web apps, database, dashboards]
screenshots: [Dashboard built in SQL, Cards, Form, Chart]
variables:
  - name: DATABASE_URL
    group: Database
    default: ""
    description: >-
      The database to use, like postgres://user:password@host/dbname. Leave it
      out to use the SQLite file sqlpage.db in the config folder.
  - name: DATABASE_PASSWORD
    group: Database
    default: ""
    description: >-
      The database password, if you don't want it inside DATABASE_URL.
  - name: MAX_DATABASE_POOL_CONNECTIONS
    group: Database
    default: ""
    description: >-
      Most database connections open at once. Leave it out for the default.
  - name: ALLOW_EXEC
    group: Features
    default: "false"
    description: >-
      Set to true to let pages run commands on the server with sqlpage.exec.
      Only do this if you trust everyone who writes pages.
  - name: MAX_UPLOADED_FILE_SIZE
    group: Features
    default: "5242880"
    description: >-
      Largest form or file upload, in bytes.
  - name: ENVIRONMENT
    group: Features
    default: "production"
    description: >-
      Set to development to see the SQL and request details on error pages.
  - name: SITE_PREFIX
    group: Features
    default: "/"
    description: >-
      Serve the site under a sub-path, like /sqlpage/, behind a reverse proxy.
  - name: SMTP_HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server for sqlpage.send_mail, like smtp.gmail.com.
  - name: SMTP_PORT
    group: Email (SMTP)
    default: ""
    description: >-
      The mail server port.
  - name: SMTP_USERNAME
    group: Email (SMTP)
    default: ""
    description: >-
      The mail server user name.
  - name: SMTP_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      The mail server password.
  - name: SMTP_FROM
    group: Email (SMTP)
    default: ""
    description: >-
      The address emails come from.
  - name: SMTP_TLS_MODE
    group: Email (SMTP)
    default: ""
    description: >-
      starttls or tls. none only for a trusted relay with no password.
  - name: OIDC_ISSUER_URL
    group: Single sign-on (OpenID Connect)
    default: ""
    description: >-
      The address of your sign-in provider (Authentik, Keycloak, Google, ...).
      Setting it turns single sign-on on.
  - name: OIDC_CLIENT_ID
    group: Single sign-on (OpenID Connect)
    default: "sqlpage"
    description: >-
      The client ID from your sign-in provider.
  - name: OIDC_CLIENT_SECRET
    group: Single sign-on (OpenID Connect)
    default: ""
    description: >-
      The client secret from your sign-in provider.
  - name: OIDC_PROTECTED_PATHS
    group: Single sign-on (OpenID Connect)
    default: "/"
    description: >-
      Paths that need sign-in, separated by spaces.
  - name: OIDC_PUBLIC_PATHS
    group: Single sign-on (OpenID Connect)
    default: ""
    description: >-
      Paths that stay open without sign-in, separated by spaces.
  - name: HOST
    group: Single sign-on (OpenID Connect)
    default: ""
    description: >-
      The address people use, like 192.168.1.20:7312, for the sign-in return
      link.
  - name: LOG_LEVEL
    group: Logs
    default: "sqlpage=info"
    description: >-
      Set to sqlpage=debug for more detailed logs.
---

# SQLPage

SQLPage turns plain .sql files into a web site. Each file is a page: your queries choose the components (tables, charts, forms, maps, cards) and fill them with data, with no HTML, JavaScript or backend code to write.

## Features

- One .sql file per page, served as soon as you save it
- Ready-made components: tables, charts, forms, lists, cards, maps, tabs and more
- Works with the built-in SQLite database, or PostgreSQL, MySQL, MariaDB, SQL Server and ODBC databases
- Forms, file uploads, sign-in with passwords or single sign-on (OpenID Connect)
- Database migrations and custom components from the config folder

## How to use

1. Open the app. The welcome page shows SQLPage is running.
2. Put an `index.sql` file in `/DATA/AppData/sqlpage/www` with the Files app. It becomes your home page.
3. Add more `.sql` files for more pages. Reload the browser to see each change.

## Before you install

Nothing needs to be set first. Open `http://[ZIMAOS-IP-ADDRESS]:7312` after install to see the welcome page, then put your `.sql` pages in `/DATA/AppData/sqlpage/www`. SQLPage keeps its settings and a SQLite database (`sqlpage.db`) in `/DATA/AppData/sqlpage/config`; set `DATABASE_URL` to use PostgreSQL, MySQL or another database instead. There is no sign-in by default, so anyone on your network can open your pages. Email, single sign-on and the other settings are in the Variables tab and are added in the app settings. The [documentation](https://sql-page.com/documentation.sql) lists every component with examples.
