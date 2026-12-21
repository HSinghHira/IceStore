---
source: https://github.com/ossrs/srs
keywords: [live streaming, rtmp, webrtc, hls, media server, video]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: CANDIDATE
    group: WebRTC
    default: ""
    description: >-
      Your ZimaOS IP, like 192.168.1.20. WebRTC needs it to reach
      other devices.
  - name: SRS_MAX_CONNECTIONS
    group: General
    default: "1000"
    description: >-
      Most clients at once.
---

# SRS

SRS (Simple Realtime Server) takes a live stream from OBS, a camera or ffmpeg over RTMP or WebRTC and plays it back as HLS, HTTP-FLV or WebRTC in any browser, with very low delay. It has a web console to see streams and clients, and a demo player.

## Features

- RTMP and WebRTC in, HLS, HTTP-FLV and WebRTC out
- Converts between RTMP and WebRTC both ways
- Web console with streams, clients and server stats
- HTTP API and callbacks for your own apps
- Small and fast, for thousands of viewers

## How to use

1. In OBS, stream to rtmp://[ZIMAOS-IP-ADDRESS]:7064/live with the stream key livestream.
2. Open SRS and go to the console, set the API port to 7063.
3. Watch at http://[ZIMAOS-IP-ADDRESS]:7062/live/livestream.flv or the .m3u8.

## Before you install

SRS has no password. Anyone on your home network can publish and watch streams, so keep its ports off the internet unless you add SRS's callback checks.

Ports: 7062 console and HLS/FLV playback, 7063 API, 7064 RTMP, 7065 UDP WebRTC. For WebRTC from other devices, set CANDIDATE to your ZimaOS IP.

Streams are not recorded; HLS pieces are kept in the container only while the stream is live.
