---
site: https://www.home-assistant.io
source: https://github.com/home-assistant/core
keywords: [home automation, smart home, iot, zigbee, z-wave, lights, sensors, Google Home, Alexa, SmartThings]
screenshots: [Dashboard, Energy dashboard]
services:
  - { name: Dashboard, path: /, icon: globe }
---

# Home Assistant

Home Assistant is open-source home automation that puts local control and privacy first. It connects to thousands of smart home devices and services, shows them on one dashboard and runs your automations on your own server. This is the Home Assistant Container version; it has no add-on store (install other apps from IceStore instead).

## Features

- Works with thousands of devices and services
- Finds most devices on your network by itself
- Dashboards you can change, for every screen
- Automations, scripts and scenes with a visual editor
- Energy dashboard, history and logbook
- Companion apps for Android and iOS

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:7276` and create your account. The first account is the owner.
2. Set your home's name, location and units.
3. Add the devices Home Assistant found, or add more under Settings, Devices and services.

## Before you install

Home Assistant runs on your server's own network (host network) and privileged, as upstream recommends, so it can find devices, use Bluetooth and USB sticks, and work with HomeKit. Because of that, its port is set inside Home Assistant: on the first start the app writes `configuration.yaml` with `http: server_port: 7276`. If you bring an old `configuration.yaml` that has an `http:` section, add `server_port: 7276` to it, or the page stays on 8123.

There is no default login: create your account as soon as the app has started. Everything is kept in `/DATA/AppData/home-assistant/config`; back that folder up. Home Assistant's settings are made in its own pages and in `configuration.yaml`, not with variables. The first start takes a few minutes.
