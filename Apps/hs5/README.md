---
site: https://hs5.eu
source: https://github.com/uroni/hs5
screenshots: [Buckets]
keywords: [s3, object storage, bucket, backup target, minio, garage, seaweedfs, Amazon S3]
services:
  - { name: Web page and S3 API, path: /, icon: globe }
variables:
  - name: HS5_INIT_ROOT_PASSWORD
    group: Accounts
    default: ""
    description: >-
      Your own root password, used on the first start only. Leave it out
      and one is made and shown in the app log.
  - name: HS5_INIT_ROOT_ACCESS_KEY
    group: Accounts
    default: "root"
    description: >-
      Name of the root S3 access key, made on the first start.
  - name: HS5_INIT_ROOT_SECRET_ACCESS_KEY
    group: Accounts
    default: ""
    description: >-
      The root S3 secret key, made on the first start. Empty uses the
      root password.
  - name: HS5_SERVER_URL
    group: Server
    default: ""
    description: >-
      The address apps use to reach HS5, like
      http://192.168.1.20:7456, for links HS5 makes.
  - name: HS5_MANUAL_COMMIT
    group: Writing
    default: "false"
    description: >-
      Set to true for faster writes that are not yet on disk when they
      are confirmed. Only for data you can lose.
  - name: HS5_WAL_MODE
    group: Writing
    default: ""
    description: >-
      Write-ahead log: all, metadata-only or data-only. Helps when the
      data folder is on slow storage.
  - name: HS5_REDIS_PORT
    group: Redis and AMQP
    default: ""
    description: >-
      Port inside the container for Redis access to the redis bucket.
      Also add the port to the app's ports.
  - name: HS5_AMQP_PORT
    group: Redis and AMQP
    default: ""
    description: >-
      Port inside the container for RabbitMQ (AMQP) queues in the amqp
      bucket. Also add the port to the app's ports.
---

# HS5

HS5 is S3-compatible object storage for a single server. Backup tools, photo apps and anything else that speaks S3 can keep their files in it. It is quick, uses little memory, writes every object safely to disk, and has a web page for buckets, users and keys.

## Features

- S3 API with versioning and object locks
- Web page for buckets, users, roles and policies
- Browse and upload files in the browser
- Every write is on disk before it is confirmed
- Low memory use, quick start with millions of objects
- Optional Redis and RabbitMQ (AMQP) access to buckets

## How to use

1. Open HS5 and sign in as `root` with the password from the app log.
2. Click Add Bucket and make a bucket.
3. In your S3 app, use `http://[ZIMAOS-IP-ADDRESS]:7456` as the endpoint, `root` as the access key and the password as the secret key.

## Before you install

The root password is made on the first start and shown in the app log, in the box marked CREDENTIALS, with the S3 keys (the root secret key is the same as the password). Use `http://[ZIMAOS-IP-ADDRESS]:7456` as the S3 endpoint with path-style addresses. More settings are in the Variables tab and are added in the app settings.
