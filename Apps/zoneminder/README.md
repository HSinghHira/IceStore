---
site: https://zoneminder.com
source: https://github.com/ZoneMinder/zoneminder
screenshots: [Montage live view, Montage review timeline, Drawing a motion zone, Event list]
keywords: [cctv, nvr, security cameras, video surveillance, motion detection, rtsp, onvif, Blue Iris, Frigate]
services:
  - { name: Web UI, path: /zm/, icon: globe }
variables:
  - name: ZM_PUBLIC_URL
    group: Server
    default: ""
    description: >-
      The address browsers use, like http://zm.lan:7673. ZoneMinder's own
      daemons call URLs built from it (live view through go2rtc). Upstream
      advises a host name, not an IP address.
  - name: GO2RTC_API_ALLOW
    group: Server
    default: ""
    description: >-
      IP addresses or ranges (besides the container) that get go2rtc's whole
      API, like the address of your reverse proxy when ZM_PUBLIC_URL is https.
  - name: ZM_SERVER_HOST
    group: Server
    default: ""
    description: >-
      Server name for multi-server ZoneMinder setups.
  - name: ZM_ES_ENABLE
    group: Server
    default: ""
    description: >-
      1 turns the event notification server on, 0 off. Empty leaves it to
      Options in the web page.
  - name: PUID
    group: Server
    default: ""
    description: >-
      Run ZoneMinder as this user ID instead of www-data (33).
  - name: PGID
    group: Server
    default: ""
    description: >-
      Run ZoneMinder as this group ID instead of www-data (33).
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server for alert emails. Then turn on NEW_MAIL_MODULES and
      SSMTP_MAIL in Options, Email, with SSMTP_PATH /usr/bin/msmtp.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Mail server port.
  - name: SMTP_TLS
    group: Email
    default: ""
    description: >-
      starttls, tls or off. Empty picks tls for port 465, starttls otherwise.
  - name: SMTP_USER
    group: Email
    default: ""
    description: >-
      Mail server login.
  - name: SMTP_PASS
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: SMTP_FROM
    group: Email
    default: ""
    description: >-
      Sender address. Empty uses SMTP_USER.
---

# ZoneMinder

ZoneMinder is a full video surveillance (CCTV) system. It records your IP, USB and analog cameras, detects motion in zones you draw, and lets you watch live and recorded video from the browser or the zmNinja app. This is ZoneMinder's official image with MariaDB inside the same container.

## Features

- Record any number of IP (RTSP, ONVIF), USB and analog cameras
- Motion detection with zones you draw on the picture
- Live view in the browser with WebRTC (go2rtc)
- Timeline, events and montage views
- Filters that alert, upload or delete events on their own
- Users and permissions, an API, and the zmNinja phone app
- Hardware video decoding with /dev/dri

## How to use

1. Wait about two minutes on the first start, then open ZoneMinder at `http://[ZIMAOS-IP-ADDRESS]:7673/zm/`.
2. Click Add to add a camera with its RTSP address.
3. Turn on logins under Options, System, `OPT_USE_AUTH`, and change the admin password (`admin`) right away.

## Before you install

ZoneMinder starts **without a login**: anyone who can open port 7673 can see your cameras until you turn on `OPT_USE_AUTH` (Options, System) and change the `admin` / `admin` password. WebRTC live view uses port 7674 (TCP and UDP), which must keep the same number inside and outside. Recordings go to the `events` folder and fill a disk fast; set up the PurgeWhenFull filter. The container gets 1 GB of shared memory for camera buffers; many or high-resolution cameras may need more. For hardware decoding, add `/dev/dri` as a device in the app settings.
