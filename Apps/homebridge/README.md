---
site: https://homebridge.io
source: https://github.com/homebridge/homebridge
keywords: [homekit, apple home, smart home, siri, home automation, plugins, Home Assistant]
services:
  - { name: Web page, path: /, icon: globe }
---

# Homebridge

Homebridge lets devices that don't work with Apple HomeKit show up in the Home app anyway. Install a plugin for your lights, cameras, robot vacuum or thermostat, and control them with Siri, the Home app and automations on your iPhone.

## Features

- Thousands of plugins for brands that lack HomeKit support
- Web page to install plugins, edit settings and see logs
- Cameras with FFmpeg built in
- Child bridges to keep plugins apart
- Backups and restore from the web page

## How to use

1. Open Homebridge from your dashboard and create the admin account.
2. Install plugins for your devices from the Plugins page.
3. In the Home app on your iPhone, add an accessory and scan the QR code on the Homebridge page.

## Before you install

Homebridge runs on your ZimaOS network directly (host network), which HomeKit needs to find it. Its web page is on port 7776. On the first visit you create the admin account. To pair, scan the QR code on the Homebridge page with the Home app.
