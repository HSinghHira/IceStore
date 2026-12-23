---
site: https://www.zigbee2mqtt.io
source: https://github.com/Koenkk/zigbee2mqtt
screenshots: [Devices, Onboarding]
keywords: [zigbee, mqtt, smart home, home automation, sensors, lights, Home Assistant, Philips Hue, IKEA, deCONZ]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ZIGBEE2MQTT_CONFIG_MQTT_SERVER
    group: MQTT
    default: ""
    description: >-
      The broker address, like mqtt://192.168.1.20:1883. Overrides the
      onboarding choice.
  - name: ZIGBEE2MQTT_CONFIG_MQTT_USER
    group: MQTT
    default: ""
    description: >-
      The broker user name, if it needs one.
  - name: ZIGBEE2MQTT_CONFIG_MQTT_PASSWORD
    group: MQTT
    default: ""
    description: >-
      The broker password, if it needs one.
  - name: ZIGBEE2MQTT_CONFIG_SERIAL_PORT
    group: Adapter
    default: ""
    description: >-
      The adapter, like /dev/ttyUSB0 or tcp://192.168.1.50:6638.
      Overrides the onboarding choice.
  - name: ZIGBEE2MQTT_CONFIG_HOMEASSISTANT_ENABLED
    group: Integrations
    default: "false"
    description: >-
      true makes your devices show up in Home Assistant by themselves.
  - name: ZIGBEE2MQTT_CONFIG_FRONTEND_AUTH_TOKEN
    group: Web page
    default: ""
    description: >-
      A password for the web page. Leave it out for no sign-in.
  - name: Z2M_ONBOARD_NO_SERVER
    group: Web page
    default: ""
    description: >-
      Set to 1 to skip the onboarding page (only when the settings above
      are complete).
---

# Zigbee2MQTT

Zigbee2MQTT lets your Zigbee lights, sensors, switches and plugs from many brands work together without each vendor's hub. It talks to a Zigbee adapter (USB stick or network coordinator) and publishes every device to an MQTT broker, so Home Assistant, Node-RED and others can use them.

## Features

- Supports over 4,000 Zigbee devices from hundreds of brands
- Web page to pair, rename, group and update devices
- Network map, OTA firmware updates and device settings
- Works with USB sticks and network (Ethernet or Wi-Fi) coordinators
- Home Assistant discovery over MQTT

## How to use

1. Open Zigbee2MQTT. The first page is the onboarding form.
2. Pick your Zigbee adapter and enter your MQTT broker address, then submit.
3. Open it again, click Permit join and pair your devices.

## Before you install

You need an MQTT broker (for example Eclipse Mosquitto) and a Zigbee adapter. For a USB adapter, plug it in and add its device, usually `/dev/ttyUSB0` or `/dev/ttyACM0`, in the app settings (Devices) before you start; network adapters need nothing extra. The first start shows upstream's onboarding page at `http://[ZIMAOS-IP-ADDRESS]:7910`: pick the adapter and the broker, submit, and the web page takes over on the same address. Every setting in `configuration.yaml` can also be set as a `ZIGBEE2MQTT_CONFIG_...` variable; the common ones are in the Variables tab.
