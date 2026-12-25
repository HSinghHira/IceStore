---
site: https://archivesspace.org/
source: https://github.com/archivesspace/archivesspace
keywords: [archives, collections, finding aids, library, museum, records management, EAD, AtoM]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: APPCONFIG_ENABLE_PUBLIC
    group: General
    default: "true"
    description: >-
      Set to false to turn off the public catalog.
  - name: APPCONFIG_OAI_REPOSITORY_NAME
    group: General
    default: "ArchivesSpace OAI Provider"
    description: >-
      The name in the OAI-PMH feed.
  - name: APPCONFIG_EMAIL_DELIVERY_METHOD
    group: Email
    default: ""
    description: >-
      Set to smtp to send email.
  - name: APPCONFIG_EMAIL_SMTP_SETTINGS
    group: Email
    default: ""
    description: >-
      Your SMTP settings as Ruby hash text, as in ArchivesSpace's config docs.
  - name: APPCONFIG_DEFAULT_PAGE_SIZE
    group: General
    default: "10"
    description: >-
      Rows on each list page.
  - name: APPCONFIG_FRONTEND_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much the staff app writes to the log (debug or info or warn).
  - name: APPCONFIG_BACKEND_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much the backend writes to the log.
  - name: APPCONFIG_PUI_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much the public catalog writes to the log.
  - name: APPCONFIG_INDEXER_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much the search indexer writes to the log.
  - name: ASPACE_JAVA_XMX
    group: Server
    default: "-Xmx1024m"
    description: >-
      How much memory Java may use.
---

# ArchivesSpace

ArchivesSpace is the archives management system used by hundreds of libraries, museums and universities. Staff describe collections, accessions, agents, subjects and digital objects, build finding aids, and track locations and events. The public catalog lets anyone browse and search what you publish, and an OAI-PMH feed shares it with other systems. MySQL and Solr run inside this one app.

## Features

- Accessions, resources, archival objects and digital objects
- Agents, subjects, classifications and locations
- EAD, MARCXML and CSV import and export
- A public catalog for browsing and searching published records
- Reports, background jobs and an OAI-PMH feed
- Users, groups and permissions for each repository

## How to use

1. Set PUBLIC_URL to the address you open ArchivesSpace on before you install.
2. Open /staff/ on the app's address and sign in with admin and the password from the CREDENTIALS box in the app log.
3. Make a repository, then add accessions and resources. The public catalog is at the app's address.

## Before you install

ArchivesSpace builds links and sign-in redirects from PUBLIC_URL, so set it to http://[ZIMAOS-IP-ADDRESS]:7837 with your ZimaOS IP address before you install. The admin password is made on the first start (upstream's default is admin/admin) and shown in the CREDENTIALS box in the app log. The staff app is at /staff/.
