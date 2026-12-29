---
site: https://honeywire.dev
source: https://github.com/andreicscs/HoneyWire
screenshots: [Dashboard, Light mode]
keywords: [honeypot, intrusion detection, canary, deception, security, tripwire, alerts, Thinkst Canary, OpenCanary]
services:
  - { name: Hub dashboard, path: /, icon: globe }
variables:
  - name: HW_DASHBOARD_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Set the dashboard password here instead of on the first page. This
      turns off the password reset in the dashboard.
  - name: HW_TRUST_PROXY
    group: Server
    default: "false"
    description: >-
      Set to true behind a reverse proxy, so visitor addresses come from
      its X-Forwarded-For header.
---

# HoneyWire

HoneyWire is an early-warning system for your home or office network. You place small decoy sensors (fake services, canary files, scan detectors) where nobody should ever look. When one is touched, the Hub shows the event with its details and sends you an alert. This app is the Hub with its dashboard.

## Features

- Dashboard with live events and forensic details
- Manage nodes and sensors from the browser
- Official sensors: TCP tarpit, router decoy, file canary, ICMP canary, network scan detector
- Alerts to Discord, Slack, ntfy and Gotify
- Syslog forwarding to Splunk, Elastic, Wazuh and others
- Write your own sensors with a simple JSON event format

## How to use

1. Open HoneyWire and create your master password.
2. Check the Hub address, then click Initialize Hub.
3. Add a node and run the command it shows on that machine to install the setup wizard and sensors.

## Before you install

Open `http://[ZIMAOS-IP-ADDRESS]:7457` and create your master password on the first page; set the Hub address to `http://[ZIMAOS-IP-ADDRESS]:7457` so sensors on other machines can reach it. `HW_ENV=development` lets the sign-in cookie work over plain http; behind an https reverse proxy, change it to `production`. Upstream publishes the Hub for amd64 only. More settings are in the Variables tab and are added in the app settings.
