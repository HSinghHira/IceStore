---
site: https://umbrel.com/
source: https://github.com/dockur/umbrel
screenshots: [Home screen, App Store, Files]
keywords: [home server, app store, dashboard, self hosting, bitcoin node, umbrel apps, CasaOS]
---

# umbrelOS

This app runs umbrelOS, the home server system from Umbrel, inside a Docker container on your ZimaOS box. You get the Umbrel dashboard, its widgets and its app store with hundreds of one-click apps, which umbrelOS starts on your box's Docker. It is the dockur build of umbrelOS.

## Features

- The umbrelOS dashboard and widgets
- The Umbrel App Store with one-click apps
- Apps run as containers on your box
- Files app and backups
- Virtual machines with libvirt and QEMU

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8370 and make your Umbrel account.
2. Open the App Store and install apps.
3. Open each app from the dashboard.

## Before you install

umbrelOS needs full access to your box (privileged, host processes and the Docker socket), because it starts its own apps as containers. Apps you install from Umbrel run next to your ZimaOS apps, so two apps can want the same port. Check the port before you install.
