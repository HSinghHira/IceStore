---
site: https://nicolargo.github.io/glances/
source: https://github.com/nicolargo/glances
screenshots: [Web page, Alerts]
keywords: [system monitor, cpu, memory, processes, docker, top, htop, monitoring]
services:
  - { name: Web App, path: /, icon: globe }
---

# Glances

Glances is a system monitor. It shows CPU, memory, load, disks, network, sensors, processes and Docker containers in one page that updates every few seconds.

## Features

- CPU, memory, load, swap and processes
- Disk, file system and network use
- Docker containers with their CPU and memory
- Sensors, RAID and SMART where the hardware has them
- Alerts when something goes over a limit
- A REST API and exports to InfluxDB, Prometheus and more

## How to use

1. Open Glances from the your dashboard.
2. Watch the numbers; red means a limit is passed.
3. Click a column title to sort the processes.

## Before you install

Nothing needs to be set. Glances runs on the host network (port 7371) with `pid: host`, and reads the Docker socket and the disk read only. It has no sign-in; keep it on your home network.
