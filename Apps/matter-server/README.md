---
source: https://github.com/matter-js/matterjs-server
keywords: [Matter, Home Assistant, smart home, Thread, IoT, matter.js, python-matter-server]
---

# Matter Server

Matter Server is the Matter controller that Home Assistant's Matter integration talks to, built on matter.js by the Open Home Foundation. Run it on your server, point Home Assistant at its WebSocket address and pair Matter lights, plugs, sensors and locks over your network or Thread. It also has a small dashboard to see your nodes.

## Features

- The Matter controller for Home Assistant's Matter integration
- Pairs Wi-Fi, Ethernet and Thread Matter devices
- Dashboard of your nodes and their state
- Keeps your Matter fabric and keys on your own server
- Built on matter.js by the Open Home Foundation

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8687 to see the dashboard.
2. In Home Assistant, add the Matter integration and enter ws://[ZIMAOS-IP-ADDRESS]:8687/ws as the server address.
3. Pair your Matter devices from the Home Assistant app.

## Before you install

Matter Server uses the host network so it can find devices on your home network. It needs IPv6 to work on your network. It has no password. Anyone on your network can reach it.
