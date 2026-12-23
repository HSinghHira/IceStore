---
site: https://www.phpmyadmin.net
source: https://github.com/phpmyadmin/phpmyadmin
screenshots: [Table rows, Database tables, Home]
keywords: [mysql, mariadb, database, sql, admin, adminer, DBeaver]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: PMA_HOST
    group: Server
    default: ""
    description: >-
      Always use this database server, like 192.168.1.10. Set
      PMA_ARBITRARY to 0 with it to hide the server box.
  - name: PMA_PORT
    group: Server
    default: "3306"
    description: >-
      The port of PMA_HOST.
  - name: PMA_HOSTS
    group: Server
    default: ""
    description: >-
      Several servers, comma separated, to pick from on the sign-in page.
  - name: PMA_ABSOLUTE_URI
    group: Web
    default: ""
    description: >-
      The full address when a proxy serves phpMyAdmin, like
      https://db.example.com/.
  - name: UPLOAD_LIMIT
    group: Limits
    default: "2048K"
    description: >-
      The biggest file you can import, like 64M.
  - name: MEMORY_LIMIT
    group: Limits
    default: "512M"
    description: >-
      How much memory PHP may use.
  - name: MAX_EXECUTION_TIME
    group: Limits
    default: "600"
    description: >-
      Seconds a page may run, for long imports.
  - name: HIDE_PHP_VERSION
    group: Security
    default: "false"
    description: >-
      true hides the PHP version in replies.
---

# phpMyAdmin

phpMyAdmin is the classic web tool for MySQL and MariaDB. Browse tables, edit rows, run SQL, import and export data, and manage users, all from your browser.

## Features

- Browse and edit tables and rows
- Run SQL with highlighting and saved queries
- Import and export as SQL, CSV, JSON and more
- Manage users and their rights
- Charts and a designer for table links

## How to use

1. Open phpMyAdmin from the your dashboard.
2. Type the address of your database server, like [ZIMAOS-IP-ADDRESS] with its port, and its user and password.
3. Pick a database and start working.

## Before you install

Nothing needs to be set. phpMyAdmin has no database of its own: on the sign-in page you type the database server (like `[ZIMAOS-IP-ADDRESS]:3306`), user and password. Set `PMA_HOST` to always use one server.
