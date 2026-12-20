---
source: https://github.com/versity/versitygw
keywords: [s3, object storage, storage, s3 gateway, MinIO, AWS S3]
screenshots: [WebUI bucket explorer]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: S3_PUBLIC_URL
    group: WebUI
    default: ""
    description: >-
      The S3 address your browser uses, like
      http://192.168.1.20:7110. Set it if the WebUI can't reach the
      gateway.
  - name: ROOT_ACCESS_KEY
    group: Root user
    default: ""
    description: >-
      Empty uses the one made on first start (shown in the logs).
  - name: ROOT_SECRET_KEY
    group: Root user
    default: ""
    description: >-
      Empty uses the one made on first start (shown in the logs).
  - name: VGW_REGION
    group: S3
    default: "us-east-1"
    description: >-
      The region the gateway reports.
  - name: VGW_READ_ONLY
    group: S3
    default: "false"
    description: >-
      Set true to allow reads only.
---

# Versity S3 Gateway

Versity S3 Gateway serves a plain folder as Amazon S3 compatible storage. Every subfolder is a bucket and every file an object, so backups and apps that speak S3 (restic, Kopia, Immich, Nextcloud) can use your ZimaOS disk, while the files stay normal files. The built-in WebUI lets you browse buckets and manage users.

## Features

- S3 API on a normal folder - files stay readable as files
- Buckets, objects, multipart uploads, tagging and ACLs
- Users and access keys with roles
- Built-in WebUI to browse buckets and manage users
- Fast, single small binary

## How to use

1. Open the app's logs and copy the access key and secret from the box marked CREDENTIALS.
2. Sign in to the WebUI, make a bucket, and point your S3 apps at port 7110.

## Before you install

The root access key and secret are made once per install and printed in the app's logs (the box marked CREDENTIALS). Anyone with them controls all buckets.

Ports: 7109 is the WebUI, 7110 the S3 API. S3 apps should use path-style addressing with the endpoint http://[ZIMAOS-IP-ADDRESS]:7110.

Buckets are folders in /DATA/AppData/versitygw/data, so you can also reach the files with the Files app.
