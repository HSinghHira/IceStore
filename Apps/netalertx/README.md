---
site: https://netalertx.com
source: https://github.com/netalertx/NetAlertX
screenshots: [Devices, Network tree, Presence, Settings]
keywords: [network scanner, device discovery, intrusion detection, network monitoring, alerts, Fing]
variables:
  - name: LISTEN_ADDR
    group: Server
    default: "0.0.0.0"
    description: >-
      The address the web page listens on. Set your ZimaOS IP to keep it off other networks.
  - name: NETALERTX_DEBUG
    group: Logs
    default: "0"
    description: >-
      Set to 1 to keep the other services running when one of them stops, for debugging.
---

# NetAlertX

NetAlertX scans your home network on a schedule, keeps a list of every phone, laptop and gadget it finds and tells you when something new joins, goes offline or changes. It is the successor of Pi.Alert.

## Features

- Finds devices with ARP scans, ping, nmap, mDNS and NetBIOS
- Device list with names, vendors, presence history and a network map
- Alerts for new, offline and changed devices
- Notifications by email, ntfy, Telegram, Pushover, MQTT, webhooks and more (through Apprise)
- Imports from Pi-hole, routers, DHCP leases and UniFi
- Plugins and a REST API

## How to use

1. Open NetAlertX and wait for the first scan (a few minutes).
2. Name your known devices and mark them as known.
3. Turn on a password under Settings > Set password, and set up notifications.

## Before you install

NetAlertX runs on your server's own network (host networking) with the network scanning permissions it needs, so ports 7299 (web page) and 7288 (API) must be free. There is no password at first: open `http://[ZIMAOS-IP-ADDRESS]:7299` and turn one on under Settings, in the "Set password" section. Scans, notifications and plugins are set up on the Settings page and saved in `/DATA/AppData/netalertx/data/config/app.conf`. The first start takes about a minute and the first scan a few more.
