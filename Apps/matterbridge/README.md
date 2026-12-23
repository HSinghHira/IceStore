---
site: https://github.com/Luligu/matterbridge
source: https://github.com/Luligu/matterbridge
screenshots: [Home with pairing code and plugins, Devices, Logs]
keywords: [Matter, smart home, bridge, Apple Home, Google Home, Alexa, Zigbee2MQTT, Shelly, HomeKit]
services:
  - { name: Web App, path: /, icon: globe }
---

# Matterbridge

Matterbridge is a Matter bridge with a web page and plugins. It takes devices that don't speak Matter, from Zigbee2MQTT, Shelly, Home Assistant, Somfy, Tuya and more, and shows them to any Matter controller: Apple Home, Google Home, Amazon Alexa, SmartThings or Home Assistant. Pair it once with a QR code and your devices appear in the controller's app.

## Features

- Shows non-Matter devices to Apple Home, Google Home, Alexa and SmartThings
- Plugins for Zigbee2MQTT, Shelly, Home Assistant, Somfy Tahoma and more
- Pair with a QR code from the web page
- Bridge mode (one pairing for all) or childbridge mode (one per plugin)
- Install, update and configure plugins from the web page

## How to use

1. Open the Matterbridge web page.
2. Add the plugin for your devices (for example Zigbee2MQTT or Shelly) and fill in its settings.
3. In Apple Home, Google Home or another Matter app, add a Matter device and scan the QR code shown on the web page.

## Before you install

Matterbridge uses the host network, because Matter controllers find it with mDNS and talk to it over UDP and IPv6. Its web page is on port 7919, and Matter uses UDP port 5540 (and the next ones in childbridge mode). Upstream's image only ships the bridge: add the plugin for your devices from the web page, then pair Matterbridge in your Matter app with the QR code it shows. Your ZimaOS network needs IPv6 turned on for Matter to work.
