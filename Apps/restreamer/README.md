---
source: https://github.com/datarhei/restreamer
keywords: [live streaming, restream, youtube, twitch, broadcast, Restream]
screenshots: [Live stream overview]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: CORE_API_AUTH_USERNAME
    group: Login
    default: ""
    description: >-
      Set the admin user name here instead of on the first visit.
  - name: CORE_API_AUTH_PASSWORD
    group: Login
    default: ""
    description: >-
      Set the admin password here instead of on the first visit.
  - name: CORE_HOST_NAME
    group: Network
    default: ""
    description: >-
      Your ZimaOS IP or domain, so the stream addresses Restreamer
      shows use it.
  - name: CORE_RTMP_ENABLE
    group: Network
    default: "false"
    description: >-
      Set true to turn on the RTMP server without the settings page.
  - name: CORE_SRT_ENABLE
    group: Network
    default: "false"
    description: >-
      Set true to turn on the SRT server without the settings page.
  - name: CORE_LOG_LEVEL
    group: Advanced
    default: "info"
    description: >-
      silent, error, warn, info or debug.
---

# Restreamer

Restreamer takes a live video feed (an IP camera, OBS, a phone or a video file) and sends it to YouTube, Twitch, Facebook and many other sites at the same time. It also gives you your own player page and website for the stream. Everything is set up in a web page with a wizard.

## Features

- Inputs from IP cameras (RTSP), OBS (RTMP or SRT), HLS and video files
- Send to YouTube, Twitch, Facebook, Vimeo and dozens more at once
- Built-in RTMP and SRT servers for OBS
- Your own player and a small stream website
- Audio and video settings, and an overview of CPU and network use

## How to use

1. Open Restreamer and make your login.
2. Run the wizard and choose your video source.
3. Add YouTube, Twitch or another site under Publications.

## Before you install

Restreamer asks you to make a login on your first visit. Do it right after installing.

The RTMP server listens on port 7048 and SRT on 7049 (UDP) once you turn them on in the System settings. For a USB camera you would need to add the device in the app settings; network cameras work as they are.
