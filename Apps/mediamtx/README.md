---
site: https://mediamtx.org
source: https://github.com/bluenviron/mediamtx
screenshots: [Streams, Player]
keywords: [media server, rtsp, rtmp, webrtc, hls, live streaming, ip cameras]
services:
  - { name: WebRTC player, path: /mystream/, icon: monitor }
  - { name: HLS player, path: /mystream/, icon: monitor, port: 7310 }
variables:
  - name: MTX_WEBRTCADDITIONALHOSTS
    group: WebRTC
    default: ""
    description: >-
      Your ZimaOS IP or host name, like 192.168.1.20. Set it when WebRTC video doesn't start from other devices.
  - name: MTX_RTSPTRANSPORTS
    group: RTSP
    default: "udp,multicast,tcp"
    description: >-
      Set to tcp when RTSP players connect but show no picture.
  - name: MTX_PATHS_CAM1_SOURCE
    group: Cameras
    default: ""
    description: >-
      Pull a camera into the stream cam1, like rtsp://user:pass@192.168.1.50:554/stream1. Change CAM1 in the name for more cameras.
  - name: MTX_PATHDEFAULTS_SOURCEONDEMAND
    group: Cameras
    default: "false"
    description: >-
      Set to true to connect to cameras only while someone is watching.
  - name: MTX_PATHDEFAULTS_RECORD
    group: Recording
    default: "false"
    description: >-
      Set to true to record every stream. Add a volume for /recordings and set MTX_PATHDEFAULTS_RECORDPATH to keep them.
  - name: MTX_PATHDEFAULTS_RECORDPATH
    group: Recording
    default: "./recordings/%path/%Y-%m-%d_%H-%M-%S-%f"
    description: >-
      Where recordings go, like /recordings/%path/%Y-%m-%d_%H-%M-%S-%f.
  - name: MTX_PATHDEFAULTS_RECORDDELETEAFTER
    group: Recording
    default: "1d"
    description: >-
      How long recordings are kept, like 7d. 0s keeps them forever.
  - name: MTX_AUTHINTERNALUSERS_0_USER
    group: Passwords
    default: "any"
    description: >-
      The user allowed to publish and read streams. Set a name together with MTX_AUTHINTERNALUSERS_0_PASS to require a login.
  - name: MTX_AUTHINTERNALUSERS_0_PASS
    group: Passwords
    default: ""
    description: >-
      That user's password.
  - name: MTX_LOGLEVEL
    group: Logs
    default: "info"
    description: >-
      error, warn, info or debug.
---

# MediaMTX

MediaMTX is a live video server and proxy. Cameras, OBS and other apps push or offer streams to it, and it hands them out again over every common protocol, converting between them on the fly, so a security camera can be watched in a browser.

## Features

- Publish and read over RTSP, RTMP, WebRTC, HLS and SRT
- Converts between protocols with no re-encoding
- Pulls streams from cameras and other servers (proxy mode)
- Browser players for WebRTC and HLS
- Recording to disk and playback
- Users, passwords and IP rules per stream

## How to use

1. Send a stream to it, like OBS with the RTMP server `rtmp://[ZIMAOS-IP-ADDRESS]:7309` and the stream key `mystream`.
2. Watch it in a browser at `http://[ZIMAOS-IP-ADDRESS]:7307/mystream/`.
3. Or open `rtsp://[ZIMAOS-IP-ADDRESS]:7308/mystream` in VLC.

## Before you install

Nothing has to be set first. The main page says "404 page not found", which is normal: each page belongs to a stream, like `/mystream/`. The ports are WebRTC 7307, RTSP 7308, RTMP 7309, HLS 7310 and WebRTC video on UDP 7311. Anyone on your network can publish and watch until you add a user and password (Variables tab). Every MediaMTX setting can be set as an `MTX_` variable in the app settings (the setting name in capitals, with `_` between levels), which is how you pull cameras or turn on recording. SRT (8890/udp) and the control API (9997) are not published. The app is ready a few seconds after it starts.
