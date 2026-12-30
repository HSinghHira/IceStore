---
source: https://github.com/pgsty/silo
screenshots: [Metrics, Sign in]
keywords: [S3, object storage, MinIO, buckets, backup, storage server, AWS S3, Garage]
variables:
  - name: MINIO_ROOT_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The admin password. Made on first start when empty.
  - name: MINIO_BROWSER_REDIRECT_URL
    group: Network
    default: ""
    description: >-
      The public address of the console, behind a reverse proxy.
  - name: MINIO_SERVER_URL
    group: Network
    default: ""
    description: >-
      The public address of the S3 API, behind a reverse proxy.
---

# Silo

Silo is S3-compatible object storage, a community-maintained fork of the MinIO server by PGSTY. Make buckets, users and access keys in its web console, then point backup tools, photo apps and anything else that speaks S3 at it. It keeps the MinIO console and API that people already know.

## Features

- S3-compatible API for backup tools and apps
- Web console for buckets, users, policies and access keys
- Versioning, object locking and lifecycle rules
- Bucket notifications and metrics
- Community fork of MinIO with the full console

## How to use

1. Open the app log and find the CREDENTIALS box with the admin password.
2. Open http://[ZIMAOS-IP-ADDRESS]:8693 and sign in as admin.
3. Make a bucket and an access key, then use http://[ZIMAOS-IP-ADDRESS]:8694 as the S3 address in your app.

## Before you install

Silo makes the admin password on its first start. It is in the CREDENTIALS box in the app log. The console is on port 8693. Apps use the S3 API on port 8694. More settings are in the Variables tab; add them in the app settings.
