---
site: https://github.com/sauso/nightlight
source: https://github.com/sauso/nightlight
screenshots: [Live view, Sleep report, Child page]
keywords: [baby monitor, camera, video, audio, webrtc, nanny cam, privacy]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: PUBLIC_HOST
    group: Web
    default: ""
    description: >-
      The address phones use, if it is not found on its own.
  - name: CUSTOM_URL
    group: Web
    default: ""
    description: >-
      A full address to show in links, like https://monitor.example.com.
  - name: TRUST_PROXY
    group: Web
    default: ""
    description: >-
      Set when Nightlight sits behind a reverse proxy.
  - name: SESSION_TTL_DAYS
    group: Security
    default: ""
    description: >-
      Days a sign-in lasts.
  - name: JWT_SECRET
    group: Security
    default: ""
    description: >-
      Signs sign-ins. Empty: made on first start and kept.
  - name: STUN_SERVERS
    group: Video
    default: "stun:stun.l.google.com:19302"
    description: >-
      STUN servers for video outside your home.
  - name: WEBRTC_UDP_PORT
    group: Video
    default: ""
    description: >-
      The UDP port for live video.
  - name: MDNS_ANNOUNCE
    group: Network
    default: ""
    description: >-
      false stops it showing itself on your network.
---

# Nightlight

Nightlight turns a spare phone or a camera into a baby monitor. Watch live video and sound on another phone or a browser, get alerts for noise, and keep it all on your own network.

## Features

- Live video and audio with low delay
- Use a spare phone or an IP camera
- Noise and motion alerts
- Clips you can watch later
- Several viewers and children
- Found on your network on its own

## How to use

1. Open Nightlight from the your dashboard and make an account.
2. Open it on the phone in the baby room and choose camera.
3. Open it on your phone to watch.

## Before you install

Nothing needs to be set. Nightlight runs on the host network (port 7391) so live video works well on your home network. Make your account right after the install.
