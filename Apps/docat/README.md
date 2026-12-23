---
site: https://github.com/docat-org/docat
source: https://github.com/docat-org/docat
screenshots: [Home, Docs version, Upload]
keywords: [documentation, docs hosting, versioned docs, mkdocs, sphinx, static site, Read the Docs]
services:
  - { name: Web App, path: /, icon: globe }
  - { name: API docs, path: /api/docs, icon: code }
variables:
  - name: MAX_UPLOAD_SIZE
    group: Uploads
    default: 100M
    description: >-
      The biggest upload nginx accepts, like 100M or 1G.
---

# docat

docat hosts the static documentation your tools make (MkDocs, Sphinx, mdBook, Docusaurus and others), with every version side by side. Upload a zip or a folder with one command and readers pick the version they need from a menu.

## Features

- Many projects and many versions of each
- Tags like `latest` that point at a version
- Search across projects and versions
- Claim a project to protect it with a token
- Hide old versions without deleting them
- Upload with `curl` or the [docatl](https://github.com/docat-org/docatl) command line tool

## How to use

1. Open docat from your dashboard.
2. Upload docs from your computer: `curl -X POST -F "file=@docs.zip" http://[ZIMAOS-IP-ADDRESS]:7343/api/myproject/1.0.0`
3. Open the project on the docat page and pick a version.

With docatl: `docatl push --host http://[ZIMAOS-IP-ADDRESS]:7343 ./site myproject 1.0.0 --tag latest`.

## Before you install

Nothing needs to be set. docat is empty until you upload docs. By default anyone on your network can upload; claim each project with `curl -X GET http://[ZIMAOS-IP-ADDRESS]:7343/api/myproject/claim` and keep the token, which is then needed to add or delete its versions (`-H "Docat-Api-Key: <token>"`). The image is amd64 only. Uploads bigger than 100 MB need `MAX_UPLOAD_SIZE` (Variables tab), added in the app settings.
