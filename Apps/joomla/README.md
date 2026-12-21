---
site: https://www.joomla.org/
source: https://github.com/joomla/joomla-cms
keywords: [cms, website, website builder, blog, WordPress]
screenshots: [Administrator home dashboard]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: JOOMLA_ADMIN_USERNAME
    group: First install
    default: "admin"
    description: >-
      The admin's user name.
  - name: JOOMLA_ADMIN_USER
    group: First install
    default: "Administrator"
    description: >-
      The admin's full name.
  - name: JOOMLA_ADMIN_PASSWORD
    group: First install
    default: ""
    description: >-
      The admin's password, 12 characters or more. Empty makes one
      for you (shown in the logs).
  - name: JOOMLA_DB_PREFIX
    group: First install
    default: ""
    description: >-
      Table name prefix. Empty lets Joomla pick one.
  - name: JOOMLA_SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server, for Joomla's emails.
  - name: JOOMLA_SMTP_HOST_PORT
    group: Email
    default: ""
    description: >-
      The mail server port.
  - name: JOOMLA_EXTENSIONS_URLS
    group: First install
    default: ""
    description: >-
      Extension zip URLs to install on the first start, separated by
      semicolons.
---

# Joomla

Joomla is a content management system for websites of every size, from a club page to a company portal. It has articles, menus, users, many languages and thousands of extensions. This app installs Joomla for you on the first start, with MariaDB built in and its own admin password.

## Features

- Articles, categories, menus and modules
- Multilingual sites out of the box
- Users, groups and access levels
- Thousands of templates and extensions
- Workflows, scheduled tasks and a web services API

## How to use

1. Open the app's logs and find the box marked CREDENTIALS.
2. Sign in at /administrator with that user name and password.
3. Write an article and add it to a menu.

## Before you install

Joomla installs itself on the first start; the admin user name and password are in the app's logs (the box marked CREDENTIALS).

These settings are only used for that first install. Change the password and site details later inside Joomla.
