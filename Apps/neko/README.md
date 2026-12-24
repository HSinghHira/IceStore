---
site: https://neko.m1k1o.net
source: https://github.com/m1k1o/neko
screenshots: [Shared browser]
keywords: [virtual browser, remote browser, watch party, webrtc, screen sharing, firefox, Hyperbeam, Kasm]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: NEKO_MEMBER_MULTIUSER_ADMIN_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Your own admin password. Leave it out and one is made for this
      install and shown in the logs.
  - name: NEKO_MEMBER_MULTIUSER_USER_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Your own password for guests (they can watch and ask for control).
      Leave it out and one is made and shown in the logs.
  - name: NEKO_SESSION_IMPLICIT_HOSTING
    group: Sessions
    default: "true"
    description: >-
      Set to false so people must ask for control instead of taking it by
      clicking.
  - name: NEKO_SESSION_MERCIFUL_RECONNECT
    group: Sessions
    default: "true"
    description: >-
      Lets someone who reconnects take over their old session.
  - name: NEKO_DESKTOP_SCREEN
    group: Screen
    default: "1920x1080@30"
    description: >-
      Screen size and frame rate, like 1280x720@30. Smaller is lighter on
      the CPU.
  - name: NEKO_WEBRTC_ICESERVERS_FRONTEND
    group: Network
    default: ""
    description: >-
      STUN or TURN servers for browsers outside your network, as JSON.
---

# Neko

Neko runs Firefox on your server and streams it to your browser over WebRTC, with sound. Several people can join, watch together and pass the keyboard and mouse around, which makes it great for watch parties, a private browser that stays on your server, or showing someone a page.

## Features

- Full Firefox with sound, streamed with low delay
- Many viewers at once, one person in control at a time
- Chat, emotes and hand-over of control
- Admin password for full control, user password for guests
- Bookmarks and add-ons kept in your own profile folder

## How to use

1. Open Neko from your dashboard.
2. Type a display name and the admin password from the app's logs.
3. Click the keyboard icon to take control and browse.

## Before you install

**You must set `NEKO_WEBRTC_NAT1TO1` first.** It starts as `[ZIMAOS-IP-ADDRESS]`: replace it with your ZimaOS IP, like `192.168.1.20`. Browsers send the video stream to that address on port 7509 (UDP, with TCP as a fallback), so that port must stay free and the same number inside and out. On the first start the app makes an admin and a user password and shows them in the app's logs, in the box marked CREDENTIALS. The page is on `http://[ZIMAOS-IP-ADDRESS]:7508`. More settings are in the Variables tab and are added in the app settings. Neko needs a fair bit of CPU while someone is watching.
