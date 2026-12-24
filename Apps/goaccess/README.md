---
site: https://goaccess.io
source: https://github.com/allinurl/goaccess
keywords: [web analytics, log analyzer, access log, nginx, apache, traffic stats, Google Analytics, AWStats]
services:
  - { name: Live report, path: /, icon: monitor }
variables:
  - name: GOACCESS_ARGS
    group: Report
    default: ""
    description: >-
      Extra GoAccess options, like --ignore-crawlers or
      --anonymize-ip. They are added to the command line.
  - name: WS_PORT
    group: Report
    default: "7504"
    description: >-
      The WebSocket port. Only change it together with the published port,
      and keep both numbers the same.
---

# GoAccess

GoAccess reads your web server's access logs and turns them into a live dashboard: visitors, pages, 404s, browsers, systems, referrers, status codes and more, updated as new lines arrive. No tracking script on your sites, only the logs you already have.

## Features

- Live HTML report that updates by itself
- nginx, Apache, Caddy, CloudFront, Squid, W3C and custom log formats
- Unique visitors, top pages, 404s, referrers and status codes
- Browsers, operating systems, bots and time of day
- Statistics are kept across restarts

## How to use

1. Copy or write an access log into the app's logs folder, or set `LOG_FILE` to a log under `/zimaos-data` (your `/DATA` folder).
2. Open GoAccess from your dashboard and watch the report fill in.

## Before you install

Pick the log to read. By default it is `/logs/access.log`, which is `/DATA/AppData/goaccess/logs/access.log` on your server. Your whole `/DATA` folder is mounted read only at `/zimaos-data`, so `LOG_FILE` can also point straight at another app's log, like `/zimaos-data/AppData/nginx/logs/access.log`; wildcards work. Change `LOG_FORMAT` when the log is not nginx or Apache style (`CADDY`, `VCOMBINED`, `COMMON`, ...). The report is on `http://[ZIMAOS-IP-ADDRESS]:7503` and needs port 7504 as well for the live updates. Until the log file exists, the page says it is waiting. There is no sign-in, so anyone on your network can see the report.
