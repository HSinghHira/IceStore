---
site: https://thingport.net
source: https://github.com/Thingport/Thingport
screenshots: [Dashboard, Models, Model details, 3D preview]
keywords: [3d printing, 3d models, stl, model library, openscad, cad, Printables, Thingiverse, Manyfold]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: PUID
    group: General
    default: "1000"
    description: >-
      User id the files are written as.
  - name: PGID
    group: General
    default: "1000"
    description: >-
      Group id the files are written as.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server for password reset emails.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Port of the mail server.
  - name: SMTP_USER
    group: Email
    default: ""
    description: >-
      User name for the mail server.
  - name: SMTP_PASS
    group: Email
    default: ""
    description: >-
      Password for the mail server.
  - name: SMTP_FROM
    group: Email
    default: "Thingport <no-reply@localhost>"
    description: >-
      Sender of Thingport's emails.
---

# Thingport

Thingport gathers your 3D print models in one library you own. Import from model sites, keep your collections in sync, organise everything with tags and folders, and check, fix or design parts in the built-in CAD studio. Its own database runs inside the app.

## Features

- Imports models and collections from many model sites
- Tags, folders, search and 3D previews
- CAD studio with OpenSCAD support
- Print quality checks and optional AI descriptions
- Share the library with your household

## How to use

1. Open Thingport from the your dashboard.
2. Register. The first account becomes the admin.
3. Import models, or connect a model site under Providers.

## Before you install

Thingport keeps its own database, its sign-in secret and your models in the app's data folders. The first account you register is the admin, so register right after the install. Set `PUBLIC_URL` to the address you open it at if you put it behind a domain name.
