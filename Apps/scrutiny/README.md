---
site: https://github.com/AnalogJ/scrutiny
source: https://github.com/AnalogJ/scrutiny
screenshots: [Dashboard, Drive details]
keywords: [hard drive, smart, disk health, ssd, monitoring, smartctl, backblaze]
services:
  - { name: Web App, path: /, icon: globe }
---

# Scrutiny

Scrutiny reads the S.M.A.R.T. data of your hard drives and SSDs, keeps its history, and warns you before a disk fails. It uses real failure rates from Backblaze to judge each value.

## Features

- S.M.A.R.T. data for every disk, with history
- Failure thresholds based on real drive data
- Temperature charts
- Notifications by email, Discord, Telegram, ntfy and more
- A clean dashboard with every disk at a glance

## How to use

1. Open Scrutiny from the your dashboard.
2. Wait for the first scan, or restart the app to scan now.
3. Click a disk to see its details.

## Before you install

Nothing needs to be set. Scrutiny runs with `privileged: true` so it can read the S.M.A.R.T. data of your disks. It has no sign-in; keep it on your home network. Notifications are set in `scrutiny.yaml` in the config folder.
