---
site: https://zwave-js.github.io/zwave-js-ui/
source: https://github.com/zwave-js/zwave-js-ui
screenshots: [Control panel, Light mode, Debug]
keywords: [z-wave, zwave, smart home, home assistant, mqtt, home automation, usb stick]
variables:
  - name: SESSION_SECRET
    group: Security
    default: ""
    description: >-
      A random secret for sign-in sessions, used when you turn on
      the login.
  - name: ZWAVEJS_EXTERNAL_CONFIG
    group: Z-Wave
    default: ""
    description: >-
      A folder for extra device configuration files.
---

# Z-Wave JS UI

Z-Wave JS UI is a full Z-Wave control panel built on Z-Wave JS. Add and remove devices, change their settings, see the network map and connect everything to Home Assistant or MQTT.

## Features

- Add and remove Z-Wave devices
- Device settings associations and firmware updates
- Network map and health checks
- Home Assistant through its WebSocket server
- MQTT gateway for other systems

## How to use

1. In the app settings, add your Z-Wave USB stick as a device, like /dev/ttyUSB0 or /dev/serial/by-id/....
2. Open http://[ZIMAOS-IP-ADDRESS]:7968 and under Settings, Z-Wave, pick that serial port.
3. Generate the network keys, save, and start adding devices.

## Before you install

Plug in your Z-Wave USB stick and add it as a device in the app settings, like /dev/ttyUSB0. The page has no login until you turn one on under Settings, General. Back up the store folder; it holds the network keys.
