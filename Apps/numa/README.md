---
site: https://numa.rs
source: https://github.com/razvandimescu/numa
screenshots: [Dashboard, Phone setup]
keywords: [dns, ad blocker, pi-hole, adguard, privacy, local dns, resolver]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: NUMA_API_TOKEN
    group: Dashboard
    default: ""
    description: >-
      Your own dashboard token. Leave empty to use the one Numa makes in
      the api_token file.
---

# Numa

Numa is a DNS server written in Rust. It caches answers, blocks ads and trackers, gives your home services friendly local names, and shows every query on a live dashboard.

## Features

- Blocks ads and trackers for every device
- A fast cache with DNS over HTTPS and TLS upstreams
- Local names for your home services
- A live dashboard of queries and blocked domains
- Phone setup with a QR code
- A small Rust program

## How to use

1. Open the data folder in the Files app and copy the token from the api_token file.
2. Open Numa, type any user name and the token as the password.
3. Set your router DNS to your ZimaOS address so every device uses Numa.

## Before you install

Nothing needs to be set. Numa publishes DNS on port 53, so stop any other DNS app first. The dashboard token is in the `api_token` file in its data folder.
