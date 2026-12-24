---
source: https://github.com/BentFender/netpulse
keywords: [speedtest, internet speed, uptime, ping, network monitor, outage, Ookla, Speedtest Tracker]
services:
  - { name: Dashboard, path: /, icon: monitor }
variables:
  - name: SPEEDTEST_INTERVAL_MIN
    group: Checks
    default: "30"
    description: >-
      Minutes between full speedtests. Each test uses a few hundred MB, so
      use a bigger number on a capped connection.
  - name: PING_INTERVAL_SEC
    group: Checks
    default: "60"
    description: >-
      Seconds between the small uptime pings.
  - name: PING_HOST
    group: Checks
    default: "1.1.1.1"
    description: >-
      The address that is pinged for uptime. Try 8.8.8.8 if your network
      blocks pings to 1.1.1.1.
  - name: NETPULSE_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Set a password to turn on a browser sign-in for the whole app. Leave
      it out for no sign-in.
  - name: NETPULSE_USERNAME
    group: Sign-in
    default: "admin"
    description: >-
      The user name for that sign-in.
---

# NetPulse

NetPulse runs real Ookla speedtests on a timer and pings all the time, then shows the history as charts, so you can see when your internet was slow or down. Each full speedtest uses real data (a few hundred MB), so raise the interval on a capped connection.

## Features

- Full speedtest (download, upload, ping) every 30 minutes by default
- Light ping check every 60 seconds for uptime
- 7-day outage heatmap, green, amber and red
- Speed and latency history charts from 1 hour to 30 days
- Run speedtest now button
- Optional sign-in with a password

## How to use

1. Open NetPulse from your dashboard.
2. Click Run speedtest now, or wait for the first scheduled test.
3. Come back later to see the charts and the outage heatmap.

## Before you install

Nothing has to be set first. There is no sign-in unless you add `NETPULSE_PASSWORD` in the app settings. Each full speedtest downloads and uploads a few hundred MB; on a capped or metered connection add `SPEEDTEST_INTERVAL_MIN` with a bigger number, like `120`. The dashboard is on `http://[ZIMAOS-IP-ADDRESS]:7502`. More settings are in the Variables tab and are added in the app settings. The speedtest uses Ookla's Speedtest CLI, which is free for personal use only.
