---
site: https://0xerr0r.github.io/blocky/
source: https://github.com/0xERR0R/blocky
screenshots: [Dashboard, Query stats]
keywords: [dns, ad blocker, dns proxy, dns over https, network filter, Pi-hole, AdGuard Home]
variables:
  - name: BLOCKY_CONFIG_FILE
    group: Settings
    default: "/app/data/config.yml"
    description: >-
      Where Blocky reads its settings.
---

# Blocky

Blocky is a small, fast DNS server for your home network. It blocks ads, trackers and other unwanted domains for every device, sends the rest to private upstream DNS over HTTPS, caches answers and can give different devices different rules. All settings live in one YAML file.

## Features

- Ad and tracker blocking with block lists
- DNS over HTTPS and TLS to your upstream servers
- Caching and prefetching
- Rules per client group
- Prometheus metrics and an API

## How to use

1. Install the app, then set your router's DNS server to your ZimaOS IP address.
2. Or set the DNS server on one device to try it first.
3. Change block lists and upstream servers in config.yml in the app's data folder, then restart the app.

## Before you install

Blocky uses port 53 on your box for DNS. Stop any other DNS app (like AdGuard Home or Pi-hole) first. Blocky has no web page. Its settings are in config.yml in the app's data folder.
