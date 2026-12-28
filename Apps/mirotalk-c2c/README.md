---
site: https://c2c.mirotalk.com/
source: https://github.com/miroslavpejic85/mirotalkc2c
screenshots: [Call with settings, Call on laptop and phone]
keywords: [video call, webrtc, video chat, screen sharing, meeting, Zoom, Google Meet, FaceTime]
variables:
  - name: HOST
    group: Server
    default: ""
    description: >-
      The public address people use, like https://call.example.com.
  - name: TRUST_PROXY
    group: Server
    default: "false"
    description: >-
      Set true behind a reverse proxy.
  - name: API_KEY_SECRET
    group: Server
    default: "mirotalkc2c_default_secret"
    description: >-
      The key for the REST API that makes meeting links. Change it if you use the
      API.
  - name: STUN_SERVER_ENABLED
    group: Calls
    default: "true"
    description: >-
      Use a STUN server to find a direct path between the browsers.
  - name: STUN_SERVER_URL
    group: Calls
    default: "stun:stun.l.google.com:19302"
    description: >-
      The STUN server.
  - name: TURN_SERVER_ENABLED
    group: Calls
    default: "true"
    description: >-
      Use a TURN server to relay calls when no direct path works.
  - name: TURN_SERVER_URL
    group: Calls
    default: "turn:a.relay.metered.ca:443"
    description: >-
      Your TURN server
  - name: TURN_SERVER_USERNAME
    group: Calls
    default: ""
    description: >-
      TURN user name.
  - name: TURN_SERVER_CREDENTIAL
    group: Calls
    default: ""
    description: >-
      TURN password.
  - name: ALLOWED_EMBED_ORIGINS
    group: Pages
    default: ""
    description: >-
      Sites allowed to show calls in an iframe, comma separated. Empty allows any.
  - name: SURVEY_URL
    group: Pages
    default: ""
    description: >-
      A survey page shown when someone leaves a call.
  - name: REDIRECT_URL
    group: Pages
    default: ""
    description: >-
      A page to send people to when they leave a call.
  - name: PWA_ENABLED
    group: Pages
    default: "true"
    description: >-
      Offer Install app on https.
---

# MiroTalk C2C

MiroTalk C2C (cam to cam) makes a private video call between two people in the browser. Make a room, send the link, and the other person joins with no app or account. The video goes straight between the two browsers over WebRTC.

## Features

- One-to-one video and audio calls
- Screen sharing
- Chat and file sharing in the call
- Noise suppression
- Works in any modern browser

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8366.
2. Type a room name and your name and join.
3. Send the room link to the other person.

## Before you install

Browsers only allow the camera and microphone on https pages or on localhost. For calls from other devices, put MiroTalk C2C behind a reverse proxy or tunnel with https. It uses free public STUN and TURN servers by default.
