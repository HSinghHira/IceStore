---
site: https://evcc.io/
source: https://github.com/evcc-io/evcc
keywords: [ev charging, electric car, solar, energy, wallbox]
screenshots: [Main page on phone and tablet, Charging statistics]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: EVCC_LOG
    group: General
    default: "info"
    description: >-
      Log level: error, warn, info, debug or trace.
---

# evcc

evcc controls your EV charger so your car charges from your solar panels, from the cheapest grid hours, or as fast as possible. It works with hundreds of wallboxes, cars, inverters, batteries and energy meters, and is set up from its web page.

## Features

- Solar, cheapest-hours and fast charging modes
- Hundreds of chargers, cars, meters and inverters
- Home battery control and dynamic tariffs
- Charging plans with a target time and charge level
- MQTT, Home Assistant and a REST API

## How to use

1. Open evcc and set an admin password.
2. Add your grid meter, solar, charger and car in the configuration screens.
3. Pick a charging mode on the main page.

## Before you install

evcc is set up in its web page; set the admin password on your first visit.

Docker's network hides device discovery (mDNS), so add chargers, meters and inverters by their IP address.
