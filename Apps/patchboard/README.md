---
source: https://github.com/sourpatchdad/patchboard
screenshots: [Home, Container runbook and logs, Apps, Server]
keywords: [dashboard, start page, homelab, Docker, monitoring, updates, Homepage, Homarr]
variables:
  - name: PATCHBOARD_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The sign-in password. Set it before others can reach the
      port.
---

# Patchboard

Patchboard is a homelab dashboard and start page that tells you what is broken. It reads the Docker socket, finds your apps and puts a stopped container, a full disk, a stalled download or an app that stopped answering at the top. Each problem links to the fix, with live logs, restart, and updates that show the release notes first and roll back if the new image is not healthy.

## Features

- Finds your Docker apps by itself and makes the start page
- Problems first, with the fix one click away
- Live logs, restart and safe updates with release notes and rollback
- Widgets for download clients, media servers and more
- Runbook notes for each app

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8672 in your browser.
2. On the first-run sheet, set a password.
3. Your running apps show up by themselves. Add links and widgets from Settings.

## Before you install

Patchboard can start, stop and update every container on this ZimaOS. Open it right after you install and set a password on the first-run sheet, or set PATCHBOARD_PASSWORD now. More settings are in the Variables tab; add them in the app settings.
