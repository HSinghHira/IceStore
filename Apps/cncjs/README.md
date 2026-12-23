---
site: https://github.com/cncjs/cncjs
source: https://github.com/cncjs/cncjs
screenshots: [Workspace, Tool path view, Widgets]
keywords: [cnc, grbl, laser, g-code, maker, milling, 3d, controller]
services:
  - { name: Web App, path: /, icon: globe }
---

# CNCjs

CNCjs is a web controller for CNC milling machines and lasers that run Grbl, Smoothieware, TinyG or g2core. Plug the machine into your server by USB, then jog, load G-code and watch the job from any browser.

## Features

- Works with Grbl, Grbl_HAL, Smoothieware, TinyG and g2core
- 3D view of the tool path
- Jog, probe and set work zero
- Load and run G-code files
- Macros and custom widgets
- Use it from a phone or tablet

## How to use

1. Plug your machine into the ZimaOS by USB.
2. Open CNCjs from the your dashboard and pick the serial port.
3. Load a G-code file and start the job.

## Before you install

Plug the machine into the ZimaOS by USB first. CNCjs runs with `privileged: true` and the host `/dev` so it can open serial ports. Add a user in its settings to turn on the sign-in.
