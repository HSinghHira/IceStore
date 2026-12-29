---
site: https://checkmk.com/
source: https://github.com/Checkmk/checkmk
screenshots: [Dashboard, Service view]
keywords: [checkmk, monitoring, nagios, servers, network, snmp, alerts, zabbix]
variables:
  - name: CMK_PASSWORD
    group: Login
    default: ""
    description: >-
      The cmkadmin password on first start. Leave it out to get a
      random one printed in the logs.
  - name: CMK_SITE_ID
    group: Site
    default: "cmk"
    description: >-
      The site name, also the first part of the address.
---

# Checkmk Raw

Checkmk Raw is the free, open-source edition of Checkmk. It monitors servers, switches, storage, apps and cloud services with agents and SNMP, finds services by itself and alerts you when something breaks.

## Features

- Thousands of ready-made checks
- Agents for Linux Windows and more
- SNMP for network devices
- Automatic service discovery
- Dashboards and alerts

## How to use

1. Open the app's logs and copy the cmkadmin password printed on first start.
2. Open http://[ZIMAOS-IP-ADDRESS]:7995/cmk/check_mk/ and sign in as cmkadmin.
3. Add hosts under Setup, Hosts.

## Before you install

The first start takes a few minutes. The cmkadmin password is printed in the app's logs. Agents send data on port 8000, which this app does not publish; add it in the app settings if you need it.
