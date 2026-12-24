---
site: https://gladysassistant.com
source: https://github.com/GladysAssistant/Gladys
screenshots: [Dashboard]
keywords: [home automation, smart home, zigbee, z-wave, matter, mqtt, dashboard, scenes, Home Assistant, Jeedom]
services:
  - { name: Web page, path: /, icon: globe }
---

# Gladys Assistant

Gladys Assistant is a home assistant that keeps your data at home. Connect lights, plugs, sensors and cameras, see them on dashboards and make scenes that run on a schedule or when something happens. It runs on the host network so it can find devices on your home network.

## Features

- Zigbee (Zigbee2MQTT), Z-Wave, Matter, MQTT, Philips Hue, Tasmota, Sonos, Xiaomi, Tuya and more
- Dashboards for phones and computers
- Scenes with triggers, conditions and actions
- Cameras, energy monitoring and charts
- Telegram and calendar integrations
- Starts its own add-ons (Zigbee2MQTT, MQTT broker) in Docker

## How to use

1. Open Gladys and create your account.
2. Pick your house and rooms.
3. Go to Integrations and add your devices.
4. Make a dashboard and your first scene.

## Before you install

Gladys runs on the host network with full device access and the Docker socket, so it can reach USB sticks and start its own add-on containers (Zigbee2MQTT, MQTT broker). Its page is on port 7452: open `http://[ZIMAOS-IP-ADDRESS]:7452` and create your account; the first account is the admin. Plug in USB sticks before you add those integrations.
