---
site: https://adguard.com/adguard-home/overview.html
source: https://github.com/AdguardTeam/AdGuardHome
keywords: [ad blocker, dns, dns server, tracker blocking, privacy, parental control, Pi-hole]
screenshots: [Dashboard]
---

# AdGuard Home

AdGuard Home is a DNS server that blocks ads, trackers and harmful sites for every device on your network, with no app to install on them. Point your router at it and phones, TVs and game consoles are covered too.

## Features

- Blocks ads and trackers for the whole network
- Ready-made and custom filter lists, plus your own rules
- Parental controls and safe search
- Encrypted DNS: DNS-over-HTTPS, DNS-over-TLS and DNS-over-QUIC
- Per-device settings, query log and statistics
- Optional DHCP server

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:7271` and go through the setup wizard. Keep the web interface port at 3000 and pick your admin name and password.
2. Set your router's DNS server to your server's IP, or set it on one device first to test.
3. Watch blocked requests on the dashboard and add filter lists under Filters.

## Before you install

AdGuard Home needs port 53 for DNS, so stop any other DNS app first (like KyDNS or Pi-hole), or the install fails. There is no default login: you pick the admin name and password in the setup wizard at `http://[ZIMAOS-IP-ADDRESS]:7271`. Keep the web interface port at 3000 in the wizard; that is the port inside the app, and it is always reached on 7271. Every other setting, like filters, upstream DNS servers and encrypted DNS, is on AdGuard Home's own settings pages and saved in `/DATA/AppData/adguard-home/conf/AdGuardHome.yaml`. Encrypted DNS (853, 443) and DHCP (67) ports are not published; add them in the app settings if you use them. The app is ready a few seconds after it starts.
