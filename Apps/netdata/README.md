---
site: https://www.netdata.cloud/
source: https://github.com/netdata/netdata
screenshots: [Dashboard]
keywords: [netdata, monitoring, metrics, server stats, cpu, disks, alerts, grafana]
variables:
  - name: NETDATA_CLAIM_TOKEN
    group: Cloud
    default: ""
    description: >-
      Your Netdata Cloud claim token, to link this server to your
      Netdata Cloud space.
  - name: NETDATA_CLAIM_ROOMS
    group: Cloud
    default: ""
    description: >-
      The Netdata Cloud room IDs to add this server to.
  - name: DO_NOT_TRACK
    group: Server
    default: ""
    description: >-
      Set to 1 to stop the anonymous usage report.
---

# Netdata

Netdata collects thousands of metrics a second from your server, its disks, network, containers and apps, and shows them live in ready-made dashboards with alerts and anomaly detection.

## Features

- Per-second metrics with no setup
- CPU memory disks network and sensors
- Containers and hundreds of apps
- Ready-made alerts
- Anomaly detection

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:7994.
2. Skip the sign-in to use the local dashboard, or connect it to Netdata Cloud.

## Before you install

Start the installation. It is ready in about half a minute. It reads the host's /proc and /sys to see the whole server. The dashboard has no login, so keep it on your home network.
