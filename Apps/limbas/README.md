---
site: https://www.limbas.com
source: https://github.com/limbas/limbas
screenshots: [Table view, Admin menu]
keywords: [low-code, database, CRM, ERP, document management, workflow, forms, Airtable]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: LIMBAS_USERNAME
    group: First install
    default: "admin"
    description: >-
      The first admin user name.
  - name: LIMBAS_PASSWORD
    group: First install
    default: ""
    description: >-
      The first admin password. Blank makes a random one, shown in the
      CREDENTIALS box.
  - name: LIMBAS_PACKAGE
    group: First install
    default: "clean.tar.gz"
    description: >-
      What to install: clean.tar.gz for an empty system, or demo.tar.gz
      for the demo data.
  - name: LIMBAS_LANGUAGE
    group: First install
    default: "2"
    description: >-
      The language: 1 for German, 2 for English.
  - name: LIMBAS_HOST
    group: Web
    default: "localhost"
    description: >-
      The host name LIMBAS uses for itself.
---

# LIMBAS

LIMBAS is an open source low-code framework for database apps. Build tables, forms, reports, workflows and user rights in the browser, and run CRM, ERP or document management on top of PostgreSQL.

## Features

- Tables, forms and reports built in the browser
- Workflows and reminders
- Document management with full-text search
- Users, groups and fine-grained rights
- Import, export, backup and sync
- Mail templates and a template manager

## How to use

1. Open the app logs and find the CREDENTIALS box.
2. Sign in to LIMBAS as admin with that password.
3. Build your first table under admin.

## Before you install

The admin password is made for this install and shown in the CREDENTIALS box in the app logs. LIMBAS and PostgreSQL run in one container; the first start installs LIMBAS, which takes about a minute.
