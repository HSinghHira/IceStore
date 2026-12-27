---
site: https://github.com/qdm12/ddns-updater
source: https://github.com/qdm12/ddns-updater
screenshots: [Status]
keywords: [ddns updater, dynamic dns, ddns, cloudflare, duckdns, dns]
variables:
  - name: SHOUTRRR_ADDRESSES
    group: Notifications
    default: ""
    description: >-
      Shoutrrr addresses for notifications, comma separated.
  - name: PUBLICIP_FETCHERS
    group: IP
    default: "all"
    description: >-
      How to find the public IP: all, http or dns.
---

# DDNS Updater

DDNS Updater keeps DNS A and AAAA records up to date with your public IP, for more than 50 providers, from Cloudflare and DuckDNS to Namecheap and OVH. A small web page shows each record and its history.

## Features

- More than 50 DNS providers
- IPv4 and IPv6
- Status web page
- Notifications through Shoutrrr
- Small and light

## How to use

1. Write your records in config.json in /DATA/AppData/ddns-updater/data (the README of the project has an example for each provider).
2. Restart the app.
3. Open http://[ZIMAOS-IP-ADDRESS]:8291 to see the status.

## Before you install

Put your settings in config.json in /DATA/AppData/ddns-updater/data before you use it. Open http://[ZIMAOS-IP-ADDRESS]:8291 to see each record.
