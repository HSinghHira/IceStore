---
site: https://github.com/291-Group/LAN-Orangutan
source: https://github.com/291-Group/LAN-Orangutan
screenshots: [Devices, Device details]
keywords: [network scanner, LAN, devices, nmap, discovery, tailscale, inventory]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ORANGUTAN_SCAN_INTERVAL
    group: Scanning
    default: ""
    description: >-
      Seconds between automatic scans.
  - name: ORANGUTAN_CONTINUOUS_SCAN
    group: Scanning
    default: "true"
    description: >-
      false scans only when you ask.
  - name: ORANGUTAN_NETWORKS
    group: Scanning
    default: ""
    description: >-
      Extra networks to scan, comma separated, like 192.168.2.0/24.
  - name: ORANGUTAN_EXCLUDE_NETWORKS
    group: Scanning
    default: ""
    description: >-
      Found networks never to scan, comma separated.
  - name: ORANGUTAN_ONLY_CONFIGURED_NETWORKS
    group: Scanning
    default: "false"
    description: >-
      true scans only the networks you list.
  - name: ORANGUTAN_ENABLE_SERVICE_DETECTION
    group: Scanning
    default: "false"
    description: >-
      true checks a few well-known ports for better device types.
  - name: ORANGUTAN_SESSION_HOURS
    group: Security
    default: ""
    description: >-
      How many hours a sign-in lasts.
  - name: ORANGUTAN_THEME
    group: Look
    default: "auto"
    description: >-
      light, dark or auto.
---

# LAN Orangutan

LAN Orangutan scans your networks and lists every device it finds, with its address, MAC and maker. You can label devices, track when they come and go, and scan Tailscale networks too.

## Features

- Finds devices with nmap, with MAC address and maker
- Labels, notes and groups for each device
- Scans on a schedule or when you ask
- Tailscale networks are found on their own
- A command line tool in the same image

## How to use

1. Open LAN Orangutan from the your dashboard.
2. Make a password on the first page.
3. Start a scan and label the devices it finds.

## Before you install

Nothing needs to be set. LAN Orangutan runs on the host network (port 7349) with network scan rights so it can see your devices. Make a password on the first page; nothing is shown until you do.
