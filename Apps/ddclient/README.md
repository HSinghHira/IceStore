---
site: https://ddclient.net/
source: https://github.com/linuxserver/docker-ddclient
keywords: [dynamic dns, ddns, dns, cloudflare, no-ip, dyndns, ip address, domain]
---

# DDclient

DDclient watches your public IP address and updates your dynamic DNS provider whenever it changes, so a name like home.example.com keeps reaching your server. It works with Cloudflare, DuckDNS, No-IP, Dynu, Namecheap, Google Domains, FreeDNS, Porkbun, OVH and dozens more. A small status page from IceStore shows whether it runs, what is left to set up and the end of its log.

## Features

- Works with dozens of dynamic DNS providers
- Checks your IP every 5 minutes
- IPv4 and IPv6
- Picks up changes to its settings by itself
- Status page with the last updates

## How to use

1. Install the app. It makes ddclient.conf on first start.
2. Open /DATA/AppData/ddclient/config/ddclient.conf in the Files app.
3. Remove the # in front of the lines for your provider and fill in your login and your domain name.
4. Save. DDclient reloads by itself; open the app to see the update in the log.

## Before you install

DDclient does nothing until you set your provider in /DATA/AppData/ddclient/config/ddclient.conf. The file has an example for each provider. Open the app to see whether the last update worked.
