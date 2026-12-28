---
site: https://solectrus.de
source: https://github.com/solectrus/solectrus
screenshots: [Power balance on desktop and phone]
keywords: [solar, photovoltaic, PV dashboard, energy monitoring, battery, heat pump, wallbox, InfluxDB]
variables:
  - name: ADMIN_PASSWORD
    group: Admin
    default: ""
    description: >-
      Password for the dashboard settings. Blank uses the one made on the first
      start.
  - name: INFLUX_POLL_INTERVAL
    group: Data
    default: "5"
    description: >-
      How often the dashboard reads new values, in seconds.
  - name: APP_HOST
    group: Network
    default: ""
    description: >-
      Host name to allow when a reverse proxy with your own domain is in front.
  - name: FORCE_SSL
    group: Network
    default: "false"
    description: >-
      true sends every visitor to https. Set it only behind a reverse proxy with
      HTTPS.
  - name: LOCKUP_CODEWORD
    group: Security
    default: ""
    description: >-
      A word that people must type before they can see the dashboard.
---

# SOLECTRUS

SOLECTRUS is a dashboard for home solar systems. It shows what your panels make, what your home, heat pump, car charger and battery use, what goes to and comes from the grid, and what all of that costs or saves you, live and over days, months and years. Data comes from SOLECTRUS collectors for many inverters, smart meters, wallboxes, MQTT and Shelly devices, which write to the InfluxDB built into this app.

## Features

- Live power flow of solar, home, battery, grid and car
- Daily, monthly and yearly charts
- Costs, savings and self-consumption figures
- Heat pump and wallbox views
- Collectors for many inverters, MQTT and Shelly
- Built-in InfluxDB for the measurements

## How to use

1. Open SOLECTRUS. It stays empty until a collector sends data.
2. Run a SOLECTRUS collector for your inverter or meter (or the MQTT collector) and point it at InfluxDB on port 8498 with the token from the log.
3. Sign in to the settings with the admin password from the log to set prices and names.

## Before you install

SOLECTRUS shows data only after a collector writes to its InfluxDB. Collectors run as their own containers; they need the address http://<your ZimaOS IP>:8498, the org and bucket solectrus, and the InfluxDB token from the app's log. The admin password (for settings) and the InfluxDB token are made on the first start, shown in the app's log and saved in /DATA/AppData/solectrus/data/secrets.env.
