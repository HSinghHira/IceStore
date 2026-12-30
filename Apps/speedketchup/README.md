---
site: https://speedketchup.com
source: https://github.com/gatispei/speedketchup
screenshots: [Speed and latency charts]
keywords: [speed test, internet, bandwidth, latency, monitoring, Speedtest Tracker, bufferbloat]
variables:
  - name: SPEEDKETCHUP_SERVER
    group: Tests
    default: ""
    description: >-
      speedtest.net server to use (host or host:port). Empty picks
      one by itself.
  - name: SPEEDKETCHUP_DOWNLOAD_DURATION
    group: Tests
    default: "10"
    description: >-
      Seconds to test download speed. 0 skips it.
  - name: SPEEDKETCHUP_UPLOAD_DURATION
    group: Tests
    default: "10"
    description: >-
      Seconds to test upload speed. 0 skips it.
  - name: SPEEDKETCHUP_DOWNLOAD_CONNECTIONS
    group: Tests
    default: "8"
    description: >-
      Parallel connections for download.
  - name: SPEEDKETCHUP_UPLOAD_CONNECTIONS
    group: Tests
    default: "8"
    description: >-
      Parallel connections for upload.
  - name: SPEEDKETCHUP_NAME
    group: Tests
    default: ""
    description: >-
      Name of the test profile shown on the page.
  - name: SPEEDKETCHUP_INFLUX_URL
    group: Export
    default: ""
    description: >-
      InfluxDB line protocol write address.
  - name: SPEEDKETCHUP_INFLUX_TOKEN
    group: Export
    default: ""
    description: >-
      Token for InfluxDB.
  - name: SPEEDKETCHUP_MQTT
    group: Export
    default: ""
    description: >-
      MQTT broker host:port, with Home Assistant discovery.
  - name: SPEEDKETCHUP_MQTT_USER
    group: Export
    default: ""
    description: >-
      MQTT user name.
  - name: SPEEDKETCHUP_MQTT_PASSWORD
    group: Export
    default: ""
    description: >-
      MQTT password.
---

# SpeedKetchup

SpeedKetchup is a tiny program that tests your internet connection against speedtest.net servers every few minutes, keeps every result in a CSV file and shows speed and latency charts on a built-in web page. It can also send results to InfluxDB, Prometheus or Home Assistant over MQTT.

## Features

- Download, upload and latency tests on a schedule you set
- Charts by day, month, time of day and day of week, with distributions
- Latency while downloading and uploading, to spot bufferbloat
- Results kept in a plain CSV file
- InfluxDB, Prometheus metrics and MQTT with Home Assistant discovery
- Tiny and fast, written in Rust

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8599 in your browser.
2. Wait for the first test, or press the play button to run one now.
3. Change SPEEDKETCHUP_INTERVAL in the app settings to test more or less often.

## Before you install

Tests measure the internet link of your ZimaOS box, not your Wi-Fi. Every test uses data. Raise the interval if your plan has a data cap. More settings are in the Variables tab; add them in the app settings.
