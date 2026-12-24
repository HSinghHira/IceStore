---
site: https://github.com/motioneye-project/motioneye
source: https://github.com/motioneye-project/motioneye
keywords: [cctv, security camera, nvr, motion detection, ip camera, surveillance, rtsp, webcam]
services:
  - { name: Web page, path: /, icon: globe }
---

# motionEye

motionEye is a web front end for the motion camera software. Add IP cameras (RTSP, MJPEG) or cameras plugged into your server, watch them live, record movies and pictures when motion is seen, and get told about it.

## Features

- Live view of many cameras on one page
- Motion detection with pictures and movies
- Recording schedules and storage limits
- Email and webhook alerts
- Upload recordings to network shares and cloud storage

## How to use

1. Open motionEye from the your dashboard.
2. Sign in as admin with no password, then set a password in the settings.
3. Choose Add Camera and type your camera's stream address.

## Before you install

The first sign-in is the user admin with an empty password, so set a password in the settings right away. Network cameras are added by their stream address. Recordings are kept in the media folder of the app. To use a USB camera plugged into the server, add its device (like /dev/video0) in the app settings.
