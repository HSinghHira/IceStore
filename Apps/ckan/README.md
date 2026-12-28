---
site: https://ckan.org
source: https://github.com/ckan/ckan
screenshots: [Dataset page, Create a dataset, Organization members]
keywords: [open data, data portal, datasets, catalog, metadata, API, government data, DataStore]
variables:
  - name: CKAN_SYSADMIN_PASSWORD
    group: Admin
    default: ""
    description: >-
      Password for the first administrator, used only when that user is made.
      Blank makes one.
  - name: CKAN__PLUGINS
    group: Features
    default: "image_view text_view datatables_view datastore envvars"
    description: >-
      CKAN plugins to turn on, separated by spaces. Keep envvars in the list.
  - name: CKAN__SITE_TITLE
    group: Site
    default: "CKAN"
    description: >-
      Name of the site in the header and page titles.
  - name: CKAN__AUTH__CREATE_USER_VIA_WEB
    group: Security
    default: "true"
    description: >-
      false stops people from making their own accounts.
  - name: CKAN_SMTP_SERVER
    group: Email
    default: ""
    description: >-
      Mail server and port, for example smtp.example.com:587.
  - name: CKAN_SMTP_USER
    group: Email
    default: ""
    description: >-
      User name for the mail server.
  - name: CKAN_SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Password for the mail server.
  - name: CKAN_SMTP_MAIL_FROM
    group: Email
    default: ""
    description: >-
      Sender address for emails from CKAN.
  - name: CKAN_SMTP_STARTTLS
    group: Email
    default: "true"
    description: >-
      Use STARTTLS with the mail server.
---

# CKAN

CKAN is the open source data management system behind many government and research open data portals. Publish datasets with their files and metadata, group them by organization and topic, search and preview them in the browser, and give other programs access through a full API. The DataStore keeps table data so people can query and filter it online.

## Features

- Publish datasets with files, links and metadata
- Organizations, groups, tags and licenses
- Full text search with filters
- Table, text and image previews in the browser
- DataStore with a query API for table data
- Full API for every action

## How to use

1. Set CKAN_SITE_URL to http://<your ZimaOS IP>:8488 in the app settings.
2. Sign in with ckan_admin and the password from the log.
3. Create an organization, then add your first dataset.

## Before you install

Replace [ZIMAOS-IP-ADDRESS] in CKAN_SITE_URL with your ZimaOS IP address before you install, or sign-in sends you to a wrong address. Sign in with the user ckan_admin. The password is made on the first start, shown in the app's log and saved in /DATA/AppData/ckan/data/secrets.env as SYSADMIN_PASSWORD (put Ice- in front of it).
