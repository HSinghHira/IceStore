---
site: https://octoprint.org/
source: https://github.com/OctoPrint/OctoPrint
keywords: [3d printing, 3d printer, printer control, webcam, monitoring]
screenshots: [Settings]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ENABLE_MJPG_STREAMER
    group: Webcam
    default: "false"
    description: >-
      Set true to stream a USB webcam (add the /dev/video0 device
      too).
  - name: MJPG_STREAMER_INPUT
    group: Webcam
    default: "-y -n -r 640x480"
    description: >-
      Webcam options, like the resolution.
  - name: CAMERA_DEV
    group: Webcam
    default: "/dev/video0"
    description: >-
      The webcam device.
---

# OctoPrint

OctoPrint gives your 3D printer a web interface. Upload and slice files, start and stop prints, watch temperatures and a webcam, and get timelapses, all from any browser. Hundreds of plugins add notifications, bed levelling, and much more.

## Features

- Start, pause and stop prints from anywhere on your network
- Temperature graphs, G-code viewer and terminal
- Webcam stream and timelapses
- Hundreds of plugins
- Users and access control

## How to use

1. Plug the printer into your ZimaOS with USB.
2. Add the printer's device (like /dev/ttyUSB0) in the app settings.
3. Open OctoPrint and follow the setup wizard.

## Before you install

OctoPrint needs to reach your printer over USB. After installing, add the printer's device (often /dev/ttyUSB0 or /dev/ttyACM0) under the app's Devices settings; ZimaOS can't add a device that isn't plugged in, so it isn't set by default.

The setup wizard makes your admin account on the first visit.
