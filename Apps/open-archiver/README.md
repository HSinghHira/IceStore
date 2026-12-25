---
site: https://openarchiver.com
source: https://github.com/LogicLabs-OU/OpenArchiver
keywords: [email, archive, backup, IMAP, Gmail, Microsoft 365, PST, eDiscovery, MailStore]
screenshots: [Dashboard, Archived emails, Search]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: SYNC_FREQUENCY
    group: Archiving
    default: "* * * * *"
    description: >-
      How often mailboxes are checked for new mail (cron format).
  - name: ALL_INCLUSIVE_ARCHIVE
    group: Archiving
    default: "false"
    description: >-
      Set to true to also archive Junk and Trash folders.
  - name: ARCHIVE_DRAFTS
    group: Archiving
    default: "false"
    description: >-
      Set to true to also archive unsent drafts.
  - name: ENABLE_DELETION
    group: Archiving
    default: "false"
    description: >-
      Set to true to allow deleting archived emails.
  - name: INGESTION_WORKER_CONCURRENCY
    group: Archiving
    default: "5"
    description: >-
      How many mailboxes sync at once.
  - name: BODY_SIZE_LIMIT
    group: Archiving
    default: "100M"
    description: >-
      Largest file you can upload
  - name: STORAGE_TYPE
    group: Storage
    default: "local"
    description: >-
      local keeps emails in the data folder; s3 sends them to S3 storage.
  - name: STORAGE_S3_ENDPOINT
    group: Storage
    default: ""
    description: >-
      S3 address when STORAGE_TYPE is s3.
  - name: STORAGE_S3_BUCKET
    group: Storage
    default: ""
    description: >-
      S3 bucket.
  - name: STORAGE_S3_ACCESS_KEY_ID
    group: Storage
    default: ""
    description: >-
      S3 access key.
  - name: STORAGE_S3_SECRET_ACCESS_KEY
    group: Storage
    default: ""
    description: >-
      S3 secret key.
  - name: STORAGE_S3_REGION
    group: Storage
    default: ""
    description: >-
      S3 region.
  - name: STORAGE_S3_FORCE_PATH_STYLE
    group: Storage
    default: "false"
    description: >-
      Set to true for MinIO and similar.
  - name: TIKA_URL
    group: Search
    default: ""
    description: >-
      Address of an Apache Tika server for better attachment text (optional).
---

# Open Archiver

Open Archiver keeps a permanent copy of your email. Connect Google Workspace, Microsoft 365 or any IMAP account, or import PST, EML and mbox files, and every message and attachment is stored, deduplicated and indexed for fast full-text search. PostgreSQL, Valkey-compatible Redis, Meilisearch and the workers all run inside this one app.

## Features

- Archive Gmail, Microsoft 365 and IMAP mailboxes continuously
- Import PST, EML and mbox files
- Full-text search across emails and attachments
- Retention rules and legal holds
- Encrypted storage and an audit log
- Local storage or S3

## How to use

1. Set PUBLIC_URL to your ZimaOS address before you install.
2. Open the app and make the admin account.
3. Add an ingestion source, like an IMAP account, and let it sync.

## Before you install

**Set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7812`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP. Make the admin account on the first visit.
