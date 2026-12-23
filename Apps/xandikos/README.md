---
site: https://www.xandikos.org
source: https://github.com/jelmer/xandikos
keywords: [CalDAV, CardDAV, calendar, contacts, Git, sync, DAVx5, Radicale]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: CURRENT_USER_PRINCIPAL
    group: General
    default: "/user/"
    description: >-
      The path of the user folder.
  - name: ROUTE_PREFIX
    group: General
    default: "/"
    description: >-
      A path prefix when it runs under a sub-path behind a proxy.
  - name: METRICS_PORT
    group: General
    default: "8001"
    description: >-
      Port for Prometheus metrics inside the container.
---

# Xandikos

Xandikos is a small, standards-compliant CalDAV and CardDAV server. Your calendars and address books are stored as plain files in Git repositories, so every change is kept in history and easy to back up. It works with Thunderbird, DAVx5 on Android, Apple Calendar and Contacts, Evolution, GNOME and vdirsyncer.

## Features

- CalDAV calendars and tasks, CardDAV contacts
- Every change kept in Git history
- Works with Thunderbird, DAVx5, Apple, Evolution and vdirsyncer
- Makes a default calendar and address book on the first start
- Small and fast

## How to use

1. In your calendar or contacts app, add a CalDAV or CardDAV account with the server http://[ZIMAOS-IP-ADDRESS]:7939/.
2. Apps that can't find calendars by themselves use http://[ZIMAOS-IP-ADDRESS]:7939/user/calendars/calendar or /user/contacts/addressbook.
3. Create more calendars from your app, or as Git repositories in the data folder.

## Before you install

Xandikos has **no sign-in of its own**: anyone who can reach port 7939 can read and change your calendars and contacts. Use it only on your home network, or put a reverse proxy with a password in front of it. Point your CalDAV/CardDAV app at `http://[ZIMAOS-IP-ADDRESS]:7939/`; apps without discovery use `/user/calendars/calendar` and `/user/contacts/addressbook`. It runs as root (`user: "0:0"`) so it can write the data folder ZimaOS makes.
