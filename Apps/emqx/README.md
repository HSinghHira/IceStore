---
site: https://www.emqx.com
source: https://github.com/emqx/emqx
keywords: [mqtt, mqtt broker, iot, smart home, sensors, Mosquitto]
services:
  - { name: Dashboard, path: /, icon: monitor }
variables:
  - name: EMQX_DASHBOARD__DEFAULT_PASSWORD
    group: Dashboard
    default: "public"
    description: >-
      The admin password used on the very first start, instead of public. It has no effect once EMQX has started once.
  - name: EMQX_DASHBOARD__DEFAULT_USERNAME
    group: Dashboard
    default: "admin"
    description: >-
      The admin user name made on the very first start.
  - name: EMQX_MQTT__MAX_PACKET_SIZE
    group: MQTT
    default: "1MB"
    description: >-
      The largest message EMQX accepts.
  - name: EMQX_MQTT__SESSION_EXPIRY_INTERVAL
    group: MQTT
    default: "2h"
    description: >-
      How long the broker keeps a disconnected client's session.
  - name: EMQX_LOG__CONSOLE__LEVEL
    group: Logs
    default: "warning"
    description: >-
      debug, info, notice, warning, error or critical.
---

# EMQX

EMQX is an MQTT broker: the post office your smart home devices, sensors and apps use to send each other messages. It comes with a web dashboard to see who is connected, try topics and set up rules.

## Features

- MQTT 3.1, 3.1.1 and 5.0, plus MQTT over WebSocket
- Web dashboard with live clients, topics and a WebSocket test client
- Passwords and access rules for devices
- Rule engine to filter and reshape messages with SQL
- Bridges to other MQTT brokers, HTTP and databases
- Retained messages, shared subscriptions and persistent sessions

## How to use

1. Open the dashboard and sign in with `admin` / `public`, then pick a new password.
2. Point your devices at `[ZIMAOS-IP-ADDRESS]` port 7295.
3. Watch them connect under Monitoring > Clients.

## Before you install

The dashboard starts with EMQX's well-known login, `admin` / `public`; sign in at `http://[ZIMAOS-IP-ADDRESS]:7294` right after installing and pick a new password when it asks. MQTT is on port 7295 and MQTT over WebSocket on 7296 (`ws://[ZIMAOS-IP-ADDRESS]:7296/mqtt`). Devices can connect without a password until you add an authenticator under Access Control. Every EMQX setting can be set as an `EMQX_` variable in the app settings (`EMQX_` plus the setting path in capitals, with `__` between levels); the common ones are in the Variables tab. This is the single-node broker under the EMQX Community License, which is free for home and non-commercial use. The first start takes about 30 seconds.
