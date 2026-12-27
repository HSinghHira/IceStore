---
site: https://github.com/bwssytems/ha-bridge
source: https://github.com/linuxserver/docker-habridge
keywords: [ha bridge, philips hue, alexa, google home, home automation, smart home]
---

# HA Bridge

HA Bridge pretends to be a Philips Hue bridge. Voice assistants such as Amazon Alexa then see your other devices as Hue lights, and HA Bridge turns their on, off and dim commands into calls to Home Assistant, HTTP addresses or other systems.

## Features

- Looks like a Hue bridge to Alexa and Google
- Calls Home Assistant, HTTP, MQTT and more
- Web page to add devices
- Backups of your device list
- No cloud needed

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8248.
2. Add a device and the address it should call.
3. Ask Alexa to discover devices.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8248 after installing. Alexa finds Hue bridges on port 80. For discovery to work, you may need to run the app on the host network on port 80.
