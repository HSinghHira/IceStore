---
site: https://mathesar.org
source: https://github.com/mathesar-foundation/mathesar
screenshots: [Table editor, Schema with tables, Database]
keywords: [postgresql, database, spreadsheet, tables, no-code, Airtable, NocoDB]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: MATHESAR_INSTANCE_NAME
    group: Look
    default: "Mathesar"
    description: >-
      The name shown on the login page.
  - name: MATHESAR_LOGIN_PAGE_BACKGROUND
    group: Look
    default: ""
    description: >-
      A picture link for the login page background.
  - name: MATHESAR_AUTH_LOGO_URL
    group: Look
    default: ""
    description: >-
      A logo link for the login page.
  - name: MATHESAR_LANDING_PAGE_URL
    group: Look
    default: ""
    description: >-
      Where people land after sign-in.
  - name: SSO_CONFIG_DICT
    group: Sign-in
    default: "{}"
    description: >-
      Single sign-on settings as JSON. See the Mathesar docs.
  - name: REQUIRE_SSO_LOGIN
    group: Sign-in
    default: "false"
    description: >-
      true allows only SSO sign-in.
  - name: PER_USER_DATABASES_ENABLED
    group: Features
    default: "false"
    description: >-
      true gives each user their own database.
  - name: MATHESAR_DJANGO_ADMIN_ENABLED
    group: Features
    default: "false"
    description: >-
      true turns on the Django admin pages.
  - name: FILE_STORAGE_DICT
    group: Features
    default: "{}"
    description: >-
      File storage settings as JSON, like an S3 bucket. See the Mathesar
      docs.
  - name: WEB_CONCURRENCY
    group: Performance
    default: "3"
    description: >-
      How many web workers run.
  - name: ALLOWED_HOSTS
    group: Web
    default: "*"
    description: >-
      Host names Mathesar answers to.
---

# Mathesar

Mathesar is a spreadsheet-like web app for PostgreSQL. Browse and edit tables, link records, build queries without SQL and make forms, while it uses real Postgres tables and permissions underneath.

## Features

- Edit tables like a spreadsheet
- Make new databases here or connect existing PostgreSQL ones
- Relationships and linked records
- The Data Explorer builds queries without SQL
- Forms for adding records
- Users with Postgres roles and permissions

## How to use

1. Open Mathesar and make the admin account on the first page.
2. Click Connect Database and create a new database, with sample data if you like.
3. Open a table and start editing.

## Before you install

Nothing needs to be set. This is an all-in-one build: Mathesar and a PostgreSQL server for your data run in one container. Make the admin account on the first page you open.
