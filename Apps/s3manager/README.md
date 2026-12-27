---
site: https://github.com/cloudlena/s3manager
source: https://github.com/cloudlena/s3manager
screenshots: [Bucket contents]
keywords: [s3 manager, s3, minio, object storage, buckets, file browser]
variables:
  - name: REGION
    group: S3
    default: ""
    description: >-
      The region, if your server needs one.
  - name: SKIP_SSL_VERIFICATION
    group: S3
    default: "false"
    description: >-
      Set to true for a server with a self-signed certificate.
---

# S3 Manager

S3 Manager is a small web page for S3-compatible storage such as AWS S3, MinIO, Garage, SeaweedFS or RustFS. List buckets, upload, download and delete files, and make new buckets.

## Features

- Works with any S3-compatible storage
- Upload, download and delete files
- Make and remove buckets
- Small and quick
- No database

## How to use

1. Set ENDPOINT, ACCESS_KEY_ID and SECRET_ACCESS_KEY in the app settings.
2. Open http://[ZIMAOS-IP-ADDRESS]:8274.
3. Pick a bucket to browse.

## Before you install

Set ENDPOINT, ACCESS_KEY_ID and SECRET_ACCESS_KEY in the app settings first, or the page shows an error. The page has no login of its own, so anyone on your network can use these keys through it.
