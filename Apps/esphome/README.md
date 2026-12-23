---
site: https://esphome.io
source: https://github.com/esphome/esphome
screenshots: [Device Builder]
keywords: [ESP32, ESP8266, firmware, microcontroller, sensors, Home Assistant, smart home, IoT, Tasmota]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ESPHOME_USERNAME
    group: Sign-in
    default: ""
    description: >-
      A user name for the dashboard. Set ESPHOME_PASSWORD too to turn on
      sign-in.
  - name: ESPHOME_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      A password for the dashboard. Leave it out for no sign-in.
  - name: ESPHOME_TRUSTED_DOMAINS
    group: Server
    default: ""
    description: >-
      Extra host names allowed to open the dashboard, comma separated,
      for a reverse proxy.
---

# ESPHome

ESPHome turns ESP32, ESP8266 and other small boards into smart home devices. Describe sensors, lights and switches in a short YAML file, and ESPHome builds the firmware and sends it to the board over Wi-Fi. Devices work with Home Assistant out of the box.

## Features

- Dashboard to add, edit, build and update devices
- Hundreds of ready sensors, displays, lights and switches
- Updates over Wi-Fi after the first install
- Live device logs in the browser
- Native Home Assistant connection, MQTT and a web server on the device

## How to use

1. Open ESPHome and click Create device.
2. Give it a name and your Wi-Fi details, then pick the board type.
3. Install the first firmware from your computer with the browser (USB) or by downloading it, then update over Wi-Fi from then on.

## Before you install

The dashboard has no sign-in unless you add `ESPHOME_USERNAME` and `ESPHOME_PASSWORD` in the app settings (Variables tab). Devices are found by their addresses, because mDNS does not reach into the container. The first firmware has to go onto the board over USB: install it from your browser on the computer the board is plugged into, or download the file. After that, ESPHome updates the board over Wi-Fi. The first build downloads its tools and takes several minutes.
