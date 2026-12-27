---
site: https://rustfs.com/
source: https://github.com/rustfs/rustfs
keywords: [rustfs, s3, object storage, minio, buckets, storage]
variables:
  - name: RUSTFS_ACCESS_KEY
    group: Login
    default: "zima"
    description: >-
      The root access key (like a username).
  - name: RUSTFS_SECRET_KEY
    group: Login
    default: ""
    description: >-
      The root secret key. Leave it out to use the one made on first
      start, shown in the CREDENTIALS box.
  - name: RUSTFS_REGION
    group: Server
    default: "us-east-1"
    description: >-
      The S3 region name.
---

# RustFS

RustFS is an S3-compatible object storage server written in Rust, an alternative to MinIO. Store files in buckets, use them from any S3 tool or app, and manage buckets, users and policies in its web console.

## Features

- S3-compatible API
- Web console for buckets, users and policies
- Versioning and lifecycle rules
- Fast and memory-safe Rust
- Apache 2.0 license

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open http://[ZIMAOS-IP-ADDRESS]:8224/rustfs/console/ and sign in with the access key and secret key.
3. Point S3 tools at http://[ZIMAOS-IP-ADDRESS]:8225.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the access key and secret key. The console is on port 8224; S3 apps use port 8225.
