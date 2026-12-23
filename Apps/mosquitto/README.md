---
site: https://mosquitto.org
source: https://github.com/eclipse-mosquitto/mosquitto
keywords: [MQTT, broker, IoT, smart home, home automation, Zigbee2MQTT, Tasmota, Home Assistant, messaging]
services:
  - { name: MQTT, path: /, icon: plug }
---

# Eclipse Mosquitto

Eclipse Mosquitto is a small, fast MQTT broker. Smart home devices, sensors, Zigbee2MQTT, Tasmota, Shelly, ESPHome, Node-RED and Home Assistant all send and receive their messages through it. This version comes ready to use from other devices, with sign-in turned on.

## Features

- MQTT 5, 3.1.1 and 3.1
- MQTT over WebSockets for browser apps
- Sign-in with a user and password, made on the first start
- Retained messages and sessions survive restarts
- A plain mosquitto.conf you can edit

## How to use

1. Open the app logs and find the box marked CREDENTIALS.
2. In each device or app, set the MQTT server to [ZIMAOS-IP-ADDRESS], port 7911, with that user and password.
3. Use port 7912 for apps that talk MQTT over WebSockets.

## Before you install

Mosquitto has no web page: it is a broker that your devices connect to at `[ZIMAOS-IP-ADDRESS]` on port 7911 (MQTT) or 7912 (WebSockets). Sign-in is on. The user is `mqtt` and its password is made on the first start and shown in the app logs, in the box marked CREDENTIALS; set `MQTT_PASSWORD` to use your own. The first start writes `mosquitto.conf` in `/DATA/AppData/mosquitto/config`. It is yours to edit and is never overwritten. More users can be added to the `passwd` file there with `mosquitto_passwd`.
