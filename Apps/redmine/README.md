---
site: https://www.redmine.org
source: https://github.com/redmine/redmine
screenshots: [Issues, Project overview, Issue]
keywords: [project management, issue tracker, bug tracker, gantt, time tracking, wiki, Jira]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: REDMINE_SECRET_KEY_BASE
    group: Security
    default: ""
    description: >-
      A long random text that signs sign-ins. Empty: a new one when the
      container is made, so you sign in again after an update.
  - name: REDMINE_DB_MYSQL
    group: Database
    default: ""
    description: >-
      The MySQL or MariaDB server to use instead of SQLite.
  - name: REDMINE_DB_POSTGRES
    group: Database
    default: ""
    description: >-
      The PostgreSQL server to use instead of SQLite.
  - name: REDMINE_DB_PORT
    group: Database
    default: ""
    description: >-
      The port of that database server.
  - name: REDMINE_DB_USERNAME
    group: Database
    default: ""
    description: >-
      The database user.
  - name: REDMINE_DB_PASSWORD
    group: Database
    default: ""
    description: >-
      The database password.
  - name: REDMINE_DB_DATABASE
    group: Database
    default: ""
    description: >-
      The database name.
  - name: REDMINE_PLUGINS_MIGRATE
    group: Plugins
    default: ""
    description: >-
      true runs plugin migrations on start.
---

# Redmine

Redmine is a project management and issue tracking web app. Plan projects, track bugs and tasks, log time, keep a wiki and documents, and see everything on Gantt charts and calendars.

## Features

- Projects with issues, trackers and workflows
- Gantt charts and calendars
- Time tracking and reports
- A wiki, forums, news and files per project
- Users, groups and roles
- Email notices and a REST API

## How to use

1. Open Redmine from the your dashboard.
2. Sign in as admin with the password admin. Redmine makes you pick a new password right away.
3. Load the default settings in Administration, then add your first project.

## Before you install

Nothing needs to be set. Redmine starts with the user `admin` and password `admin`, and makes you choose a new password the first time you sign in, so sign in right after the install. Data is kept in SQLite in the app folder.
