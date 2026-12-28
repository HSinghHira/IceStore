---
site: https://www.syslog-ng.com/products/open-source-log-management/
source: https://github.com/linuxserver/docker-syslog-ng
keywords: [syslog, logs, log server, logging, network monitoring, router logs]
---

# syslog-ng

syslog-ng collects log messages sent over the network by routers, firewalls, switches, NAS boxes and servers, and saves, filters or forwards them. Point your devices at it to keep their logs on your home server.

## Features

- Takes syslog over UDP, TCP and TLS
- Filters, rewrites and routes logs
- Writes to files or forwards to other tools
- Settings in one syslog-ng.conf file

## How to use

1. Point your devices' remote syslog at [ZIMAOS-IP-ADDRESS], UDP port 8529 or TCP port 8530.
2. Read the logs in /DATA/AppData/syslog-ng/logs.
3. Edit syslog-ng.conf to filter or forward them, then restart the app.

## Before you install

There is no web page. Devices send logs to UDP 8529 or TCP 8530. Collected logs are in /DATA/AppData/syslog-ng/logs.
