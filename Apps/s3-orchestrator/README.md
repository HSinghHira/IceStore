---
site: https://github.com/afreidah/s3-orchestrator
source: https://github.com/afreidah/s3-orchestrator
screenshots: ["Dashboard: object browser and upload", "Dashboard: storage, usage, integrity and logs", "Terminal browser"]
keywords: [s3, object storage, multi-cloud, replication, storage quotas, free tier, rclone union, MinIO gateway]
services:
  - { name: Dashboard, path: /ui/, icon: monitor }
  - { name: S3 API, path: /, icon: server }
---

# S3 Orchestrator

S3 Orchestrator puts many S3-compatible storage providers behind one S3 endpoint. Your apps talk to one address and one set of keys, and it decides where each object goes, keeps extra copies on other providers, stops at each provider's free-tier limits and moves data between them. This version starts with one backend on this box (a folder in the data folder, served by rclone inside the container), so it works right away; add Cloudflare R2, Backblaze B2, Oracle, AWS or MinIO in `config.yaml`.

## Features

- One S3 API endpoint for many providers, with virtual buckets and per-bucket keys
- Storage quotas and monthly request and transfer limits per provider
- Replication across providers, with automatic failover on reads
- Rebalance, drain and import of an existing bucket without downtime
- Optional encryption and compression of stored objects
- Web dashboard with usage, an object browser, integrity checks and live logs

## How to use

1. Open the app's log and find the box marked CREDENTIALS.
2. Open `http://[ZIMAOS-IP-ADDRESS]:7614/ui/` and sign in with the ROOT ACCESS KEY and ROOT SECRET KEY.
3. Point any S3 tool at `http://[ZIMAOS-IP-ADDRESS]:7614` with the BUCKET ACCESS KEY and BUCKET SECRET KEY, bucket `files`, path-style addressing, region `us-east-1`.
4. Add cloud backends in `config.yaml` in the app's data folder.

## Before you install

The first start writes `/DATA/AppData/s3-orchestrator/data/config.yaml` with this install's own root keys, dashboard session secret and a first bucket, `files`, and prints the keys in the log box marked CREDENTIALS. IceStore never changes that file again, so all settings (buckets, backends, quotas, replication, encryption) live there; see upstream's [configuration reference](https://github.com/afreidah/s3-orchestrator/blob/main/docs/configuration.md). To add a cloud provider, add it under `backends:` (an example is in the file) and set `replication.factor: 2` to keep a copy on each, then restart the app. The S3 API has no HTTPS of its own; put a reverse proxy in front of port 7614 if you use it from outside your network.
