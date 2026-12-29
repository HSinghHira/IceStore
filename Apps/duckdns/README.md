---
site: https://www.duckdns.org/
source: https://github.com/linuxserver/docker-duckdns
keywords: [dynamic dns, ddns, duckdns, free domain, dns, ip address, remote access]
variables:
  - name: UPDATE_IP
    group: Updates
    default: ""
    description: >-
      Leave blank to let DuckDNS find your IPv4 address. Set to ipv4, ipv6
      or both to find it with Cloudflare instead; ipv6 and both need IPv6
      on your network.
  - name: LOG_FILE
    group: Updates
    default: "true"
    description: >-
      Keep a log in duck.log for the status page. IceStore turns it on.
---

# DuckDNS

DuckDNS is a free dynamic DNS service. Sign in at duckdns.org, pick a name, and this app tells DuckDNS your home IP address every 5 minutes, so yourname.duckdns.org always reaches your server, even when your internet provider changes your IP. A small status page from IceStore shows whether it runs, what is left to set up and the end of its log.

## Features

- Free subdomains at duckdns.org
- Updates every 5 minutes
- IPv4, IPv6 or both
- Several subdomains with one token
- Status page with each update

## How to use

1. Sign in at duckdns.org and add a subdomain.
2. Copy your token from the top of that page.
3. Install the app with SUBDOMAINS and TOKEN filled in.
4. Open the app to see each update.

## Before you install

You need a free account at duckdns.org first. Add a subdomain there and copy your token. Fill in SUBDOMAINS (just the name, like myhome) and TOKEN before you install.
