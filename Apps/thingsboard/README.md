---
site: https://thingsboard.io
source: https://github.com/thingsboard/thingsboard
keywords: [iot, mqtt, sensors, dashboards, telemetry, device management, smart home, Home Assistant, AWS IoT]
services:
  - { name: Web page, path: /, icon: globe }
---

# ThingsBoard

ThingsBoard is an IoT platform. Connect sensors and devices over MQTT, HTTP or CoAP, store their readings, and build live dashboards, alarms and rules that react to the data. PostgreSQL runs inside the app.

## Features

- Device management with MQTT, HTTP and CoAP
- Live dashboards with charts, maps, gauges and tables
- Rule engine for alarms, notifications and data processing
- Customers, tenants and user roles
- REST API and many ready-made widgets

## How to use

1. Open ThingsBoard from your dashboard.
2. Sign in as tenant@thingsboard.org with the password tenant, and change the password.
3. Add a device, send it data over MQTT or HTTP, and add it to a dashboard.

## Before you install

ThingsBoard starts with known demo logins: **tenant@thingsboard.org** / **tenant** for building devices and dashboards, and **sysadmin@thingsboard.org** / **sysadmin** for the system admin. Change both passwords straight away in your profile. The first start sets up the database inside the app and takes about 3 minutes. Devices send data over MQTT to port 7771.
