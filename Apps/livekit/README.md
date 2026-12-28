---
site: https://livekit.io/
source: https://github.com/livekit/livekit
keywords: [webrtc, video calls, sfu, real-time, voice agents, streaming, Twilio, Agora]
variables:
  - name: LIVEKIT_API_KEY
    group: Keys
    default: "icestore"
    description: >-
      The API key name.
  - name: LIVEKIT_API_SECRET
    group: Keys
    default: ""
    description: >-
      Your own API secret (at least 32 characters). Blank uses the one made on the
      first start.
  - name: LIVEKIT_CONFIG
    group: Server
    default: ""
    description: >-
      A full LiveKit config in YAML. When set it replaces the IceStore defaults.
  - name: REDIS_HOST
    group: Server
    default: ""
    description: >-
      Redis host and port
  - name: REDIS_PASSWORD
    group: Server
    default: ""
    description: >-
      Redis password.
---

# LiveKit Server

LiveKit is a real-time media server built on WebRTC. Apps and AI voice agents connect to it to share audio, video, screens and data in rooms, with simulcast, recording hooks and SDKs for the web, phones, Unity, Python and Go. This app runs one LiveKit server with its own API key.

## Features

- Rooms with audio, video, screen share and data
- Scales to many participants with an SFU
- SDKs for JavaScript, iOS, Android, Flutter, Unity, Python, Go and more
- Works with LiveKit Agents for AI voice apps
- Webhooks and a server API

## How to use

1. Set NODE_IP to your ZimaOS IP address.
2. Open the app's log and copy the API key and secret from the CREDENTIALS box.
3. Point a LiveKit app or SDK at ws://[ZIMAOS-IP-ADDRESS]:8384 with that key and secret.
4. Try it with the LiveKit Meet example app.

## Before you install

Before you install, in NODE_IP replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP address. The API key and secret are in the CREDENTIALS box of the app's log. LiveKit has no web page of its own. Browsers need https for the camera, so apps on other devices should reach LiveKit through a reverse proxy with https.
