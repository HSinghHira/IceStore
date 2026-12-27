---
site: https://oss.oetiker.ch/smokeping/
source: https://github.com/oetiker/SmokePing
keywords: [ping, latency, packet loss, network monitoring, graphs, internet]
---

# SmokePing

SmokePing pings the hosts you choose, like your router, your ISP and websites you use, and draws graphs of latency and packet loss over hours, days and months. The smoke around each line shows how much the latency jumps, so you can see when and where your connection gets flaky.

## Features

- Latency and packet loss graphs for every host you add
- Hours, days, weeks and a year of history
- Ping, DNS, HTTP and other probes
- Groups of targets with their own pages
- Alerts when loss or latency crosses a limit

## How to use

1. Open SmokePing from the your dashboard to see the graphs.
2. Edit /DATA/AppData/smokeping/config/Targets to add your own hosts.
3. Restart the app to load the changes.

## Before you install

SmokePing starts with upstream's example targets. Edit `/DATA/AppData/smokeping/config/Targets` to ping your own hosts, then restart the app.
