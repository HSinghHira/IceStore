---
site: https://opennvr.org
source: https://github.com/open-nvr/open-nvr
keywords: [nvr, cctv, security cameras, ip cameras, surveillance, ai detection, Frigate]
screenshots: [Dashboard, Live view, Search]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ADMIN_USERNAME
    group: Accounts
    default: "admin"
    description: >-
      The user name of the first admin account. Only used when the account is
      first made.
  - name: ADMIN_EMAIL
    group: Accounts
    default: "admin@opennvr.local"
    description: >-
      The email of the first admin account, used for password resets. Only
      used when the account is first made.
  - name: PUBLIC_HOSTNAME
    group: Server
    default: ""
    description: >-
      A domain name people use to reach OpenNVR from outside, like
      nvr.example.com. Used in emailed links and offered to live video when
      no public address is set under Settings, WebRTC.
  - name: MEDIAMTX_WEBRTC_HOSTS
    group: Server
    default: ""
    description: >-
      Addresses browsers use to reach the WebRTC video port 7289, separated
      by commas, like 192.168.1.20. Leave it out to use the host in
      PUBLIC_URL. You can also add addresses under Settings, WebRTC.
  - name: CAMERA_EXTRA_INTERNAL_CIDRS
    group: Server
    default: ""
    description: >-
      Extra networks your cameras are on that are not private ranges, like
      100.64.0.0/10 for Tailscale. Separate several with commas.
  - name: DETECT_PIPELINE_ENABLED
    group: Detection
    default: "true"
    description: >-
      Set to false to turn off live object detection. Recording and live view
      keep working.
  - name: DETECT_LABELS
    group: Detection
    default: "person,car,truck,bus,motorcycle,bicycle,cat,dog"
    description: >-
      What to look for, separated by commas. A camera can have its own list
      in its settings.
  - name: DETECT_CONF
    group: Detection
    default: "0.4"
    description: >-
      How sure the model must be before it reports something, from 0 to 1.
      Raise it if you get false alarms.
  - name: DETECT_FPS
    group: Detection
    default: "2"
    description: >-
      Frames per second checked on each camera. Raise it on a fast computer
      for busy scenes, like a road. A camera can override it in its settings.
  - name: DETECT_PROFILE
    group: Detection
    default: ""
    description: >-
      A ready-made model profile for the whole box, like aerial for cameras
      that look down from a drone or a mast. Leave it out for the normal
      model.
  - name: DETECT_STATIONARY_INTERVAL
    group: Detection
    default: "10"
    description: >-
      Things that stand still, like a parked car, are checked only every Nth
      frame. 0 checks every frame.
  - name: DETECT_MOTION_ENABLED
    group: Detection
    default: "true"
    description: >-
      Set to false to run the detector on every frame instead of only when
      something moves. Use it for moving cameras.
  - name: DETECT_GATE_MODE
    group: Detection
    default: "shadow"
    description: >-
      shadow only measures which frames could be skipped, enforce skips them
      to save power, off turns this off.
  - name: DETECT_DECODE_THREADS
    group: Performance
    default: "2"
    description: >-
      Video decoding threads per camera. Raise it only for one high-resolution
      camera on a big computer.
  - name: DETECT_CV_THREADS
    group: Performance
    default: "2"
    description: >-
      Threads the detector uses. Raise it on a computer with many cores.
  - name: INFERENCE_TAP_STREAM
    group: Performance
    default: "auto"
    description: >-
      Which camera stream detection reads: auto, sub (the small stream, less
      work) or main (the full picture).
  - name: EVENTS_RETENTION_DAYS
    group: Events and alerts
    default: "0"
    description: >-
      Days to keep detection events. 0 keeps them as long as the recordings.
  - name: ALERTS_INBOX_RETENTION_DAYS
    group: Events and alerts
    default: "90"
    description: >-
      Days to keep alerts in the inbox. 0 keeps them forever.
  - name: WORKFLOWS_LLM_URL
    group: AI
    default: ""
    description: >-
      The address of your own Ollama server, like http://192.168.1.30:11434,
      for workflows that look at pictures. Leave it out to keep this off.
  - name: WORKFLOWS_LLM_MODEL
    group: AI
    default: "qwen3-vl:2b-instruct"
    description: >-
      The vision model on that Ollama server. Pull it there first.
  - name: AI_SOVEREIGNTY
    group: AI
    default: "local_only"
    description: >-
      local_only refuses any AI adapter that sends data out. Set to
      cloud_allowed to allow cloud models.
  - name: LOG_LEVEL
    group: Logs
    default: "INFO"
    description: >-
      How much the core writes to the log: DEBUG, INFO, WARNING or ERROR.
---

# OpenNVR

OpenNVR records and streams your ONVIF and RTSP cameras like any NVR, and
finds people, cars and other objects in the video with an AI model that runs
on your own hardware. Nothing goes to a cloud. This is OpenNVR in a single
container: the core app, the live detection pipeline, the YOLO AI adapter,
MediaMTX, NATS and PostgreSQL inside, with one data folder.

## Features

- Add ONVIF and RTSP cameras from any brand, and watch them live in a grid
  (WebRTC, with HLS as a fallback)
- Records every camera around the clock, with a timeline to play back any day
- Live object detection (YOLO26n) with boxes on the live view, events and
  alerts
- Search your footage for what was seen, and jump to the recording
- Users, roles, two-step sign-in and an audit log
- Works with Home Assistant through MQTT discovery

## How to use

1. Open OpenNVR from your dashboard.
2. Sign in as admin with the password from the app's logs (the box marked
   CREDENTIALS).
3. Set up two-step sign-in with an authenticator app when asked.
4. Go to Cameras and add your camera with its RTSP address or ONVIF login.
5. Open Live View. Detection boxes show up within about a minute.

## Before you install

You can leave `ADMIN_PASSWORD` empty: a password is made on first start and
shown in the app's logs, in the box marked CREDENTIALS. OpenNVR works from any
address, like `http://[ZIMAOS-IP-ADDRESS]:7288`. Live video uses WebRTC on
port 7289 (UDP and TCP), which must stay open between your browser and the
server; if it can't get through, OpenNVR falls back to HLS. Plan for about
4 GB of free memory and about 25 GB of disk per 1080p camera per week of
recordings. More settings, like what to detect and how long to keep events,
are in the Variables tab; add them in the app settings. The first start takes
about 3 minutes.

Left out of this single container: the optional apps from the App Catalog
(they run as separate containers upstream), the camera agent, Intel and
Qualcomm hardware acceleration, and upstream's https edge with its
self-signed certificate. Put a reverse proxy with your domain in front of
port 7288 for https.
