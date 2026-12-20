---
site: https://frigate.video/
source: https://github.com/blakeblackshear/frigate
keywords: [nvr, cctv, security cameras, ip cameras, object detection, surveillance, Blue Iris]
screenshots: [Live view, Review]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: FRIGATE_RTSP_PASSWORD
    group: Cameras
    default: ""
    description: >-
      A password you can use in config.yml as
      {FRIGATE_RTSP_PASSWORD}.
  - name: PLUS_API_KEY
    group: Frigate+
    default: ""
    description: >-
      Your Frigate+ API key.
---

# Frigate

Frigate is a network video recorder for IP cameras with local AI object detection. It records your cameras, spots people, cars, animals and more in real time, and keeps clips and snapshots of what matters. It works with Home Assistant and runs fully on your own server.

## Features

- Real-time object detection on your own hardware
- 24/7 recording, events, clips and snapshots
- Zones, masks and alerts for what you care about
- Live view with low-latency WebRTC
- Home Assistant integration and MQTT

## How to use

1. Open the app's logs and copy the admin password Frigate printed on first start.
2. Sign in at https://[ZIMAOS-IP-ADDRESS]:7085 (accept the self-signed certificate).
3. Add your cameras in Settings, or in the config editor.

## Before you install

Frigate's web UI uses https with a self-signed certificate on port 7085; your browser will warn the first time. On the first start it prints an admin password in the app's logs.

Recordings can fill a disk quickly. They go to /DATA/Media/Frigate; set retention in config.yml.

Object detection runs on the CPU by default. For a Google Coral or a GPU, add the device in the app settings and set the detector in config.yml (see the Frigate docs).
