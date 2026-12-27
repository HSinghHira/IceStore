---
site: https://phoscon.de/
source: https://github.com/deconz-community/deconz-docker
keywords: [deconz, phoscon, zigbee, conbee, raspbee, smart home, home assistant]
---

# deCONZ

deCONZ runs a Zigbee network with a ConBee or RaspBee stick from dresden elektronik. Pair lights, switches and sensors from many brands, control them in the Phoscon web app, and link the gateway to Home Assistant, ioBroker or openHAB.

## Features

- Zigbee lights, plugs, sensors and switches
- Phoscon web app
- REST and WebSocket API
- Works with Home Assistant and others
- Firmware updates for the stick

## How to use

1. Plug in your ConBee or RaspBee stick. The app runs privileged, so it can see the stick.
2. Open http://[ZIMAOS-IP-ADDRESS]:8296.
3. Set a gateway password in Phoscon and pair your devices.

## Before you install

Plug in your Zigbee stick first. If it is not /dev/ttyACM0, set DECONZ_DEVICE to its path in the app settings. Open http://[ZIMAOS-IP-ADDRESS]:8296 and set the gateway password, because the first person to open it does that.
