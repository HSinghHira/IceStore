---
site: https://seaweedfs.com
source: https://github.com/seaweedfs/seaweedfs
keywords: [object storage, s3, file storage, distributed file system, backup target, MinIO, Amazon S3]
services:
  - { name: Admin UI, path: /, icon: server }
  - { name: S3 API, path: /, icon: plug, port: 7501 }
variables:
  - name: S3_BUCKET
    group: Storage
    default: ""
    description: >-
      Bucket names to make on every start if they are missing, comma
      separated (like backups,photos).
  - name: S3_TABLE_BUCKET
    group: Storage
    default: ""
    description: >-
      Iceberg table bucket names to make on start, comma separated.
  - name: AWS_ACCESS_KEY_ID
    group: Sign-in
    default: ""
    description: >-
      Your own S3 access key for the first start. Leave it out and one is
      made and shown in the logs. Change keys later in the Admin UI.
  - name: AWS_SECRET_ACCESS_KEY
    group: Sign-in
    default: ""
    description: >-
      Your own S3 secret key for the first start. Leave it out and one is
      made and shown in the logs.
  - name: WEED_ADMIN_USER
    group: Sign-in
    default: "admin"
    description: >-
      The Admin UI user name.
  - name: WEED_ADMIN_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Your own Admin UI password. Leave it out and one is made for this
      install and shown in the logs.
---

# SeaweedFS

SeaweedFS is a fast storage system for billions of files. This app runs it as one node (`weed mini`): a master, a volume server, the filer and an S3 API in one container, plus the Admin UI to manage buckets, S3 users and files. Use it as your own S3 for backups, photo apps and anything that speaks S3, like MinIO or Amazon S3.

## Features

- S3 compatible API with access keys made for this install
- Admin UI with buckets, S3 users, a file browser and cluster status
- Small files are stored and read very fast
- Built-in upkeep jobs (vacuum, balancing, erasure coding)
- Optional first bucket made on start (`S3_BUCKET`)

## How to use

1. Open SeaweedFS from your dashboard and sign in to the Admin UI with the login from the app's logs.
2. Make a bucket under Object Store, Buckets.
3. In your other app or backup tool, use the S3 endpoint `http://[ZIMAOS-IP-ADDRESS]:7501` with the access key and secret key from the logs.

## Before you install

Nothing has to be set first. On the first start the app makes an Admin UI password and an S3 access key and secret key for this install and shows them in the app's logs, in the box marked CREDENTIALS. The Admin UI is on `http://[ZIMAOS-IP-ADDRESS]:7500` and the S3 API on `http://[ZIMAOS-IP-ADDRESS]:7501`. The filer and WebDAV run inside the container only; they have no sign-in, so they are not published. More settings are in the Variables tab and are added in the app settings. The first start takes about a minute.
