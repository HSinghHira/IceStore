---
site: https://github.com/google/cadvisor
source: https://github.com/google/cadvisor
keywords: [container monitoring, docker, metrics, prometheus, resource usage, CPU, memory, Portainer, Glances]
services:
  - { name: Containers, path: /containers/, icon: monitor }
  - { name: Docker, path: /docker/, icon: server }
  - { name: Metrics, path: /metrics, icon: table }
---

# cAdvisor

cAdvisor (Container Advisor) shows how much CPU, memory, network and disk every running container uses, live and over the last minutes. It also serves the numbers as Prometheus metrics.

## Features

- Live CPU, memory, network and disk graphs for each container
- A view of the whole machine and of every Docker container
- Prometheus metrics at /metrics
- A REST API for other tools
- Read-only: it only looks, it changes nothing

## How to use

1. Open cAdvisor.
2. Click Docker Containers to see each app.
3. Click a container to see its graphs.

## Before you install

cAdvisor needs full (privileged) access and reads your system folders and the Docker folder, read only. It has no sign-in, so keep port 7903 on your home network. There are no settings to change.
