---
site: https://docs.baby-buddy.net/
source: https://github.com/linuxserver/docker-babybuddy
screenshots: [Dashboard]
keywords: [baby, baby tracker, parenting, sleep tracking, feeding, nappy, diaper, family]
variables:
  - name: ADMIN_PASSWORD
    group: Login
    default: ""
    description: >-
      The first password for admin. Leave it out to use the one made on
      first start. Only used while admin still has the default password.
  - name: CSRF_TRUSTED_ORIGINS
    group: Access
    default: ""
    description: >-
      Extra addresses you open Baby Buddy at, like
      https://baby.example.com, comma separated. Only needed behind a
      reverse proxy.
  - name: ALLOWED_HOSTS
    group: Access
    default: "*"
    description: >-
      The host names Baby Buddy answers to.
  - name: DB_ENGINE
    group: Database
    default: "django.db.backends.sqlite3"
    description: >-
      The database type. Leave it for the built-in SQLite file.
  - name: DB_HOST
    group: Database
    default: ""
    description: >-
      The database server, for PostgreSQL or MySQL.
  - name: DB_NAME
    group: Database
    default: ""
    description: >-
      The database name.
  - name: DB_USER
    group: Database
    default: ""
    description: >-
      The database user.
  - name: DB_PASSWORD
    group: Database
    default: ""
    description: >-
      The database password.
  - name: DB_PORT
    group: Database
    default: ""
    description: >-
      The database port.
  - name: SUB_PATH
    group: Access
    default: ""
    description: >-
      Serve Baby Buddy under a sub-path like /babybuddy.
  - name: NAP_START_MAX
    group: Settings
    default: "18:00"
    description: >-
      The latest time a sleep still counts as a nap.
  - name: NAP_START_MIN
    group: Settings
    default: "06:00"
    description: >-
      The earliest time a sleep counts as a nap.
  - name: SECURE_PROXY_SSL_HEADER
    group: Access
    default: "False"
    description: >-
      Set to True behind an https reverse proxy.
---

# Baby Buddy

Baby Buddy helps parents and carers keep track of a baby's sleep, feeds, nappy changes, tummy time, pumping, temperature, weight and more. Everyone who looks after the baby can log in and add entries, and the dashboard and charts show patterns so you can guess what the baby needs next.

## Features

- Sleep, feeding, nappy changes, tummy time and pumping
- Weight, height, head size, temperature and BMI
- Timers you can start from a phone
- Charts and a dashboard for each child
- Several children and carers
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open Baby Buddy and sign in as admin with that password.
3. Add your child, then start logging.

## Before you install

The login is in the app's logs, in the box marked CREDENTIALS. The username is admin. Add the app to your phone's home screen to log feeds and nappies quickly.
