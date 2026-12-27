---
site: https://gostrix.github.io/
source: https://github.com/eduard256/Strix
screenshots: [Stream testing, Camera, Stream URLs]
keywords: [ip camera, cctv, rtsp, stream url, frigate, go2rtc, onvif, nvr]
variables:
  - name: STRIX_FRIGATE_URL
    group: Features
    default: ""
    description: >-
      Your Frigate address, like http://192.168.1.20:5000. Leave it out
      and Strix looks for Frigate on your network.
  - name: STRIX_GO2RTC_URL
    group: Features
    default: ""
    description: >-
      Your go2rtc address, like http://192.168.1.20:1984. Leave it out and
      Strix looks for go2rtc on your network.
  - name: STRIX_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much to log: trace, debug, info, warn or error.
---

# Strix

Strix finds the right stream address for your IP cameras. Type a camera's IP, and it probes the device, tries the known URL patterns for its brand from a database of 3,600 brands, shows live snapshots of the streams that work, and writes a ready Frigate or go2rtc config.

## Features

- Database of 3,600+ camera brands and 100,000+ stream URL patterns
- Probes ports, MAC vendor, mDNS, HomeKit and the camera's web server
- Tests many URLs at once and shows live snapshots
- RTSP, HTTP, RTMP, Bubble, DVRIP and more
- Ready Frigate config, merged into your existing one
- Finds Frigate and go2rtc on your network by itself

## How to use

1. Open Strix from the your dashboard.
2. Type your camera's IP address, and its user name and password if it has one.
3. Click Discover Streams, then pick a working stream and copy the Frigate or go2rtc config.

## Before you install

Strix runs on your ZimaOS network directly (host network), so it can reach and probe cameras; its page is on port 7574, which must be free. There is no login, and it sees the camera passwords you type, so keep it on your home network. It finds Frigate and go2rtc by itself; set their addresses in the Variables tab if it doesn't. It keeps no data of its own. The app starts in a few seconds.
