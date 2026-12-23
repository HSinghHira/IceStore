---
site: https://uisp.ui.com
source: https://github.com/Nico640/docker-unms
keywords: [ubiquiti, UNMS, network management, EdgeRouter, airMAX, monitoring, ISP, Omada]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SSL_CERT
    group: HTTPS
    default: ""
    description: >-
      File name of your own certificate in /config/usercert/.
  - name: SSL_CERT_KEY
    group: HTTPS
    default: ""
    description: >-
      File name of its key in /config/usercert/.
  - name: DEMO
    group: Server
    default: "false"
    description: >-
      true starts UISP in demo mode.
---

# UISP

UISP (formerly UNMS) is Ubiquiti's software for managing UISP, EdgeMax, airMAX, airFiber and other Ubiquiti devices. See your network on a map, update firmware, back up configs and watch outages from one place. This community image puts UISP and everything it needs (PostgreSQL, Redis, RabbitMQ, SiriDB, nginx) into one container.

## Features

- Manage EdgeRouters, EdgeSwitches, airMAX, airFiber and UISP devices
- Network map, topology and outage alerts
- Firmware updates and config backups for many devices at once
- NetFlow traffic statistics
- Optional CRM and billing for internet service providers

## How to use

1. Open UISP at https://[ZIMAOS-IP-ADDRESS]:7915 and accept the self-signed certificate warning.
2. Finish the setup wizard and make your admin account.
3. In your devices, set the UISP key from Settings so they connect on port 7915 by themselves.

## Before you install

UISP answers over https at `https://[ZIMAOS-IP-ADDRESS]:7915` with its own self-signed certificate, so the browser warns the first time. Devices connect back to port 7915 with the UISP key from Settings. The first start takes a few minutes. In-app upgrades don't work in this image; new versions arrive as app updates. This is a community image, not made or supported by Ubiquiti.
