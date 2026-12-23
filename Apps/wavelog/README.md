---
site: https://www.wavelog.org
source: https://github.com/wavelog/wavelog
screenshots: [Logbook, Contest logger, CQ zone award map]
keywords: [ham radio, amateur radio, logbook, QSO, LoTW, QRZ, Cloudlog, WSJT-X]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: PHP_MEMORY_LIMIT
    group: PHP
    default: "256M"
    description: >-
      PHP memory limit.
  - name: PHP_UPLOAD_MAX_FILESIZE
    group: PHP
    default: "64M"
    description: >-
      Largest upload.
  - name: PHP_POST_MAX_SIZE
    group: PHP
    default: "64M"
    description: >-
      Largest form post.
  - name: PHP_MAX_EXECUTION_TIME
    group: PHP
    default: "600"
    description: >-
      Longest PHP run, in seconds.
  - name: DISABLE_CRON
    group: General
    default: "false"
    description: >-
      true stops the built-in scheduled jobs.
---

# Wavelog

Wavelog is a logbook for amateur radio operators that runs in the browser. Log QSOs by hand or live from your radio with CAT control and WSJT-X, then sync with Logbook of The World, eQSL, QRZ.com, Club Log and HRDLog. It tracks awards like DXCC, WAS, IOTA and POTA, shows your contacts on maps, prints QSL labels, and supports several stations and operators. MariaDB is built in, so it runs as one container.

## Features

- Log QSOs by hand, from CAT control or WSJT-X
- Sync with LoTW, eQSL, QRZ.com, Club Log and HRDLog
- Awards: DXCC, WAS, IOTA, POTA, SOTA, WWFF and more
- Maps, statistics and a public logbook page
- Several station locations and operators
- QSL labels and ADIF import and export
- MariaDB built in

## How to use

1. Open Wavelog. The first visit opens its installer.
2. At the Database step, type the details from the CREDENTIALS box in the app log.
3. Make your first user, then sign in and set up your station location.

## Before you install

The first visit opens **Wavelog's installer**. At the Database step, type the details from the **CREDENTIALS box in the app log**: host `127.0.0.1`, database `wavelog`, user `wavelog` and the password shown there (made on the first start). MariaDB runs inside the container.
