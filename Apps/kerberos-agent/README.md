---
site: https://kerberos.io/
source: https://github.com/kerberos-io/agent
screenshots: [Dashboard, Login]
keywords: [kerberos, nvr, cctv, video surveillance, ip camera, rtsp, security camera]
variables:
  - name: AGENT_USERNAME
    group: Login
    default: "zima"
    description: >-
      The username for the web page.
  - name: AGENT_PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first start,
      shown in the CREDENTIALS box.
  - name: AGENT_NAME
    group: Camera
    default: ""
    description: >-
      A name for this camera.
  - name: AGENT_CAPTURE_IPCAMERA_RTSP
    group: Camera
    default: ""
    description: >-
      The camera's RTSP address, like
      rtsp://user:pass@192.168.1.30:554/stream1.
  - name: AGENT_CAPTURE_CONTINUOUS
    group: Camera
    default: "false"
    description: >-
      Set to true to record all the time.
  - name: AGENT_TIMEZONE
    group: Camera
    default: ""
    description: >-
      Time zone for the recordings, like Europe/Brussels.
---

# Kerberos Agent

Kerberos Agent is open-source video surveillance for one camera. Connect an IP camera over RTSP or ONVIF, record on motion or all the time, watch live in the browser and send recordings to Kerberos Hub, Vault or cloud storage. Install the app once per camera.

## Features

- Live view in the browser
- Motion or continuous recording
- RTSP and ONVIF cameras
- MQTT and webhooks
- Upload to Kerberos Hub, Vault or cloud storage

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open http://[ZIMAOS-IP-ADDRESS]:8230 and sign in.
3. Enter your camera's RTSP address in Settings, Camera.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the login. Recordings are saved in /DATA/AppData/kerberos-agent/recordings. Use one app per camera.
