---
site: https://www.dolibarr.org/
source: https://github.com/Dolibarr/dolibarr
keywords: [erp, crm, invoices, inventory, stock, accounting, business, Odoo, SAP]
screenshots: [Home dashboard, Invoice statistics, Product tags and categories]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: DOLI_ADMIN_LOGIN
    group: First install
    default: "admin"
    description: >-
      The first admin's user name.
  - name: DOLI_ADMIN_PASSWORD
    group: First install
    default: ""
    description: >-
      The first admin's password. Empty makes one for you (shown in the
      logs).
  - name: DOLI_ENABLE_MODULES
    group: First install
    default: ""
    description: >-
      Modules to turn on at the first install, separated by commas
      (for example Societe,Facture,Stock).
  - name: DOLI_INIT_DEMO
    group: First install
    default: "0"
    description: >-
      1 loads Dolibarr's demo data on the first install (it downloads
      it from GitHub). Only for trying Dolibarr out.
  - name: DOLI_URL_ROOT
    group: Address
    default: "http://localhost"
    description: >-
      Dolibarr takes its address from your browser. Set this to your
      own address (like https://erp.example.com) only if links come
      out wrong behind a reverse proxy.
  - name: DOLI_CRON_KEY
    group: Scheduled jobs
    default: ""
    description: >-
      The key for Dolibarr's cron URL. Empty makes one for you, saved
      in secrets.env (CRON_KEY_MADE).
  - name: DOLI_AUTH
    group: Sign-in
    default: "dolibarr"
    description: >-
      How people sign in: dolibarr, ldap, http, or a list like
      ldap,dolibarr.
  - name: DOLI_LDAP_HOST
    group: Sign-in
    default: "127.0.0.1"
    description: >-
      Your LDAP server, when DOLI_AUTH includes ldap.
  - name: DOLI_LDAP_DN
    group: Sign-in
    default: "ou=users,dc=my-domain,dc=com"
    description: >-
      The LDAP base DN for users.
  - name: DOLI_PROD
    group: Advanced
    default: "1"
    description: >-
      1 hides PHP errors from pages (production). 0 shows them.
  - name: PHP_INI_MEMORY_LIMIT
    group: Advanced
    default: "256M"
    description: >-
      PHP memory limit.
  - name: PHP_INI_UPLOAD_MAX_FILESIZE
    group: Advanced
    default: "20M"
    description: >-
      Largest file you can upload.
  - name: PHP_INI_POST_MAX_SIZE
    group: Advanced
    default: "22M"
    description: >-
      Largest form you can send; keep it above the upload limit.
---

# Dolibarr

Dolibarr is an all-in-one ERP and CRM for small businesses, freelancers and associations. Keep customers and suppliers, send quotes and invoices, follow orders and stock, run projects and do your accounting in one web app. This app installs Dolibarr for you on the first start, with MariaDB built in and its own admin password.

## Features

- Customers, suppliers, contacts and a sales pipeline
- Quotes, orders, invoices and payments, with PDF output
- Products, services, stock and warehouses
- Projects, tasks, time sheets and expense reports
- Accounting, banks, taxes and HR modules
- Hundreds of modules you turn on as you need them

## How to use

1. Open the app's logs and find the box marked CREDENTIALS.
2. Sign in with that user name and password.
3. Go to Home > Setup > Modules and turn on the modules you need.

## Before you install

Set your company name and two-letter country code: Dolibarr turns on that country's tax rules on the first install. The first start takes a few minutes while Dolibarr creates its tables.

The admin user name and password are in the app's logs (the box marked CREDENTIALS). They are only used for the first install; change the password later in Dolibarr.
