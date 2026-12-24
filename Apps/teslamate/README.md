---
site: https://docs.teslamate.org
source: https://github.com/teslamate-org/teslamate
screenshots: [Car status]
keywords: [tesla, electric car, ev, data logger, charging, trips, TeslaFi, Tessie]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ENCRYPTION_KEY
    group: Server
    default: ""
    description: >-
      Your own key for encrypting the Tesla tokens. Leave it out: one is
      made on the first start. Never change it after you sign in.
  - name: CHECK_ORIGIN
    group: Server
    default: "false"
    description: >-
      Set to a comma separated list of addresses TeslaMate is opened at to
      check the browser origin.
  - name: VIRTUAL_HOST
    group: Server
    default: ""
    description: >-
      Host name used in links TeslaMate makes, when behind a reverse proxy.
  - name: MQTT_HOST
    group: MQTT
    default: ""
    description: >-
      Your MQTT broker (like Mosquitto). Setting it turns MQTT on.
  - name: MQTT_PORT
    group: MQTT
    default: "1883"
    description: >-
      The broker's port.
  - name: MQTT_USERNAME
    group: MQTT
    default: ""
    description: >-
      Broker user name.
  - name: MQTT_PASSWORD
    group: MQTT
    default: ""
    description: >-
      Broker password.
  - name: MQTT_TLS
    group: MQTT
    default: "false"
    description: >-
      Set to true to use TLS to the broker.
  - name: MQTT_HOME_ASSISTANT_DISCOVERY
    group: MQTT
    default: "false"
    description: >-
      Set to true so Home Assistant finds your car by itself.
  - name: DISABLE_MQTT
    group: MQTT
    default: ""
    description: >-
      Leave it out: MQTT is on when MQTT_HOST is set. Set true or false to
      force it.
  - name: TOKEN
    group: Tesla API
    default: ""
    description: >-
      A token from a third-party Tesla API provider, when you use one.
  - name: TESLA_API_HOST
    group: Tesla API
    default: ""
    description: >-
      Another Tesla API host, for third-party providers or Fleet API.
---

# TeslaMate

TeslaMate logs everything your Tesla does, on your own server: every drive and charge, sleep and battery health, with maps and the cost of charging. The data stays at home in PostgreSQL, which runs inside this app. Upstream's Grafana dashboards are not included: the app's page shows live car status, geo-fences and settings, and the history is kept for Grafana you add later.

## Features

- Logs drives, charging sessions and sleep with very little battery drain
- Live car status, location and geofences
- Charging cost per location
- Optional MQTT for Home Assistant and other tools
- Import from TeslaFi

## How to use

1. Open TeslaMate from your dashboard.
2. Paste your Tesla API access and refresh tokens to sign in.
3. Your car appears and TeslaMate starts logging.

## Before you install

Nothing has to be set first. The database and its password and the `ENCRYPTION_KEY` for your Tesla tokens are made on the first start and kept in `/DATA/AppData/teslamate/data` (back the whole folder up; without the key the saved tokens can't be read). TeslaMate has no sign-in of its own, so keep `http://[ZIMAOS-IP-ADDRESS]:7517` on your home network or behind a reverse proxy with a login. TeslaFi files for import go in `/DATA/AppData/teslamate/data/import`. Grafana dashboards are not bundled; you can point a separate Grafana at the database later. More settings, like MQTT, are in the Variables tab and are added in the app settings.
