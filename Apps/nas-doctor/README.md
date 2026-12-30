---
site: https://github.com/mcdays94/nas-doctor
source: https://github.com/mcdays94/nas-doctor
screenshots: [Dashboard, Drive details, Alerts, Stats]
keywords: [NAS, SMART, disk health, monitoring, alerts, Scrutiny, Docker, ZFS, UPS]
---

# NAS Doctor

NAS Doctor checks your server every few hours and tells you in plain words what needs attention. It reads SMART data from every drive with failure rates from Backblaze, watches disk space and temperatures, Docker containers, ZFS pools, UPS power and your services, and sends alerts when something goes wrong. It also makes a diagnostic report you can share.

## Features

- SMART health for every drive with temperatures, sector counts and age
- Findings in plain words, sorted by how serious they are
- Docker container use, top processes and system charts
- Service checks, speed tests, ZFS, UPS and tunnel status
- Alert rules with Discord, Telegram, ntfy, email and webhook messages
- Diagnostic report as a PDF and a fleet view of several servers

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8603 in your browser.
2. Click Run Scan and wait for the first scan to finish.
3. Read the findings on the dashboard, starting with the critical ones.
4. In Settings, Access, make an API key and turn on sign-in.

## Before you install

NAS Doctor runs privileged and reads the Docker socket so it can see your drives and containers. The page is open to everyone on your network until you turn on sign-in under Settings, Access.
