---
source: https://github.com/gibz104/SpoolmanSync
screenshots: [Dashboard, Reports]
keywords: [3D printing, filament, Spoolman, Bambu Lab, Creality, Home Assistant, AMS, inventory]
---

# SpoolmanSync

SpoolmanSync links your 3D printers to Spoolman. It reads your Bambu Lab AMS or Creality CFS trays through Home Assistant, lets you assign a spool to each tray, scans spool QR codes, and takes the used filament off the spool in Spoolman after each print. It also watches dry-box humidity and sends low-stock alerts.

## Features

- Assign spools to AMS and CFS trays
- Filament use taken off in Spoolman
- QR and barcode scanning
- Humidity monitoring
- Low-stock and runout alerts
- Home Assistant sensors

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8763.
2. Connect your Home Assistant and your Spoolman.
3. Assign a spool to each tray.

## Before you install

It needs Home Assistant with your printer added and Spoolman. Both are in IceStore.
