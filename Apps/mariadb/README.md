---
site: https://mariadb.org/
source: https://github.com/linuxserver/docker-mariadb
keywords: [mariadb, mysql, database, sql, db server]
variables:
  - name: MYSQL_ROOT_PASSWORD
    group: Login
    default: ""
    description: >-
      The root password. Leave it out to use the one made on first start.
      Only read when the database is first made.
  - name: MYSQL_PASSWORD
    group: Login
    default: ""
    description: >-
      The password for MYSQL_USER. Leave it out to use a made one.
  - name: REMOTE_SQL
    group: Setup
    default: ""
    description: >-
      Web addresses of .sql files to load on first start, comma separated.
  - name: CLI_OPTS
    group: Advanced
    default: ""
    description: >-
      Extra options for mariadbd.
---

# MariaDB

MariaDB is one of the most popular database servers, made by the original developers of MySQL. Use it as the database for your own projects or for apps that need MySQL or MariaDB, and manage it with phpMyAdmin, Adminer or MySQL Workbench.

## Features

- Works with anything that speaks MySQL
- Root password made for you on first start
- Can make a database and user on first start
- Data kept in one folder

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Connect your app or tool to [ZIMAOS-IP-ADDRESS] port 8528 as root with that password.
3. Make databases and users as you need them.

## Before you install

The root password is in the app's logs, in the box marked CREDENTIALS. It is not a web page: apps connect to port 8528 on your server.
