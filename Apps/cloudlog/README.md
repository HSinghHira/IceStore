---
site: https://www.magicbug.co.uk/cloudlog/
source: https://github.com/magicbug/Cloudlog
screenshots: [Dashboard, Logging, Gridsquare map]
keywords: [ham radio, amateur radio, logbook, QSO, LoTW, QRZ, DXCC, awards]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: BASE_LOCATOR
    group: Station
    default: "IO91WM"
    description: >-
      Your Maidenhead grid square, used as the home locator.
---

# Cloudlog

Cloudlog is a web-based logbook for amateur radio operators. Log contacts by hand or live from your radio with CAT control, import and export ADIF, and see your progress toward DXCC, WAS, IOTA, SOTA, POTA and other awards. It syncs with Logbook of The World, QRZ.com, eQSL and Clublog, prints QSL labels and shows your contacts on maps. MariaDB runs inside this one app.

## Features

- Log contacts by hand or from your radio
- ADIF import and export
- DXCC, WAS, IOTA, SOTA, POTA, WWFF and other award tracking
- Logbook of The World, QRZ.com, eQSL and Clublog sync
- Maps, statistics and QSL card management
- Several station locations and users

## How to use

1. Open the app and sign in as m0abc with the password from the CREDENTIALS box in the app log.
2. Under Admin, change the user name, callsign and password to your own.
3. Add a station location, then start logging contacts.

## Before you install

Cloudlog starts with upstream's demo user m0abc. Its upstream password is "demo"; this app gives it a password made for your install, shown in the CREDENTIALS box in the app log. Sign in and change the user name, callsign and password to your own.
