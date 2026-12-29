---
site: https://www.iobroker.net/
source: https://github.com/buanet/ioBroker.docker
screenshots: [Dashboard]
keywords: [iobroker, smart home, home automation, iot, mqtt, zigbee, home assistant]
variables:
  - name: PACKAGES
    group: System
    default: ""
    description: >-
      Extra Debian packages to install on start, separated by
      spaces.
  - name: AVAHI
    group: System
    default: "false"
    description: >-
      Set to true to start Avahi for adapters that need it.
---

# ioBroker

ioBroker is an open-source integration platform for the smart home. More than 500 adapters link lights, heating, sensors, cameras, voice assistants and cloud services, with scripts, visual logic and dashboards.

## Features

- 500+ adapters for devices and services
- Scripts in JavaScript Blockly and Rules
- Dashboards with VIS
- History and charts
- Runs on several hosts

## How to use

1. Wait a minute or two after the first start.
2. Open http://[ZIMAOS-IP-ADDRESS]:7992 and follow the setup wizard.
3. Install adapters for your devices under Adapters.

## Before you install

The first start takes a minute or two. The admin page has no login until you turn one on in the admin adapter settings. Some adapters find devices only with host networking.
