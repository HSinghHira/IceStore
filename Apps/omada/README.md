---
site: https://www.tp-link.com/en/support/download/omada-software-controller/
source: https://github.com/mbentley/docker-omada-controller
screenshots: [Dashboard, Insights, Topology]
keywords: [Omada, TP-Link, Wi-Fi, access points, network controller, UniFi, switches, guest portal]
services:
  - { name: Controller, path: /, icon: server }
variables:
  - name: PUID
    group: User
    default: "508"
    description: >-
      The user the controller runs as.
  - name: PGID
    group: User
    default: "508"
    description: >-
      The group the controller runs as.
  - name: SHOW_SERVER_LOGS
    group: Logs
    default: "true"
    description: >-
      Show the controller log in the app logs.
  - name: JAVA_MAX_HEAP_SIZE
    group: Memory
    default: ""
    description: >-
      Most memory Java may use, like 512m or 1g.
  - name: MONGOD_EXTRA_ARGS
    group: Memory
    default: ""
    description: >-
      Extra options for the built-in MongoDB, like
      --wiredTigerCacheSizeGB 0.25 to use less memory.
  - name: SHOW_MONGODB_LOGS
    group: Logs
    default: "false"
    description: >-
      Show the MongoDB log in the app logs.
  - name: SSL_CERT_NAME
    group: Certificate
    default: "tls.crt"
    description: >-
      Name of your own certificate file, when you mount one to /cert.
  - name: SSL_KEY_NAME
    group: Certificate
    default: "tls.key"
    description: >-
      Name of your own key file, when you mount one to /cert.
---

# TP-Link Omada Controller

The Omada Software Controller from TP-Link lets you set up and look after your Omada Wi-Fi access points, switches and gateways from one web page: networks and Wi-Fi, guest portals, firmware updates, statistics and alerts. This is mbentley's well known Docker image of it, with the built-in database.

## Features

- Adopt and manage Omada access points, switches and gateways
- Wi-Fi networks, VLANs and guest portals
- Firmware upgrades for all devices from one place
- Client and traffic statistics, alerts and logs
- Automatic backups

## How to use

1. Open the controller at https://[ZIMAOS-IP-ADDRESS]:7921 and accept the browser warning (the certificate is self-signed).
2. Create a local account and follow the setup wizard.
3. Your Omada devices on the same network show up under Devices. Adopt them there.

## Before you install

The controller uses the host network, because Omada devices find it with a network broadcast on fixed ports (UDP 29810 and 27001, TCP 29811 to 29817). The web page is on `https://[ZIMAOS-IP-ADDRESS]:7921` with a self-signed certificate, so the browser shows a warning the first time. No other app may use ports 29810 to 29817, 27001 or 27217 (the built-in database). The first start takes a few minutes. Keep the port variables as they are.
