---
site: https://deepspace2.github.io/PlugNPiN
source: https://github.com/DeepSpace2/PlugNPiN
keywords: [dns, pi-hole, adguard home, nginx proxy manager, docker labels, local domains, reverse proxy, automation]
services:
  - { name: Metrics, path: /metrics, icon: server }
variables:
  - name: PIHOLE_DISABLED
    group: Pi-hole
    default: "false"
    description: >-
      Set to true if you have no Pi-hole (for example when you use AdGuard
      Home only).
  - name: ADGUARD_HOME_DISABLED
    group: AdGuard Home
    default: "true"
    description: >-
      Set to false to add DNS rewrites in AdGuard Home.
  - name: ADGUARD_HOME_HOST
    group: AdGuard Home
    default: ""
    description: >-
      The address of your AdGuard Home, like http://192.168.1.10:3000.
  - name: ADGUARD_HOME_USERNAME
    group: AdGuard Home
    default: ""
    description: >-
      Your AdGuard Home user name.
  - name: ADGUARD_HOME_PASSWORD
    group: AdGuard Home
    default: ""
    description: >-
      Your AdGuard Home password.
  - name: METRICS_SERVER_PORT
    group: Behaviour
    default: "9100"
    description: >-
      Port of the metrics page inside the container. Leave it at 9100, or
      the app page stops answering.
  - name: RUN_INTERVAL
    group: Behaviour
    default: 1h
    description: >-
      How often PlugNPiN checks every container again, like 30m or 1h. 0
      runs once and stops.
  - name: DOCKER_HOST
    group: Docker
    default: ""
    description: >-
      Use a Docker socket proxy instead of the mounted Docker socket, like
      tcp://192.168.1.10:2375.
  - name: DOCKER_HOSTS
    group: Docker
    default: ""
    description: >-
      Watch more than one Docker host: a comma-separated list, where an
      empty entry means this one. For example ,tcp://192.168.1.20:2375
  - name: DEBUG
    group: Logs
    default: "false"
    description: >-
      Set to true for more detail in the log.
---

# PlugNPiN

PlugNPiN watches your Docker containers. When a container with the `plugNPiN.ip` and `plugNPiN.url` labels starts, it adds a local DNS record in Pi-hole (or a DNS rewrite in AdGuard Home) and a matching proxy host in Nginx Proxy Manager. When the container stops, it removes them again. It has no web page of its own; port 7665 shows its Prometheus metrics.

## Features

- Finds containers by their plugNPiN labels, right when they start or stop
- Local DNS or CNAME records in Pi-hole
- DNS rewrites in AdGuard Home
- Proxy hosts in Nginx Proxy Manager, with SSL, HSTS, websockets, access lists and custom nginx settings set by labels
- A full check every hour fixes anything that was missed
- Watch more than one Docker host
- Prometheus metrics

## How to use

1. Fill in your Nginx Proxy Manager and Pi-hole addresses and logins before you install.
2. Add two labels to a container you want a name for, like `plugNPiN.ip=192.168.1.10:8080` and `plugNPiN.url=myapp.home`, and recreate it.
3. PlugNPiN adds `myapp.home` to Pi-hole and Nginx Proxy Manager. Check the PlugNPiN logs to see what it did.

More labels (SSL certificate, force SSL, websockets, access list, CNAME target) are in the [upstream documentation](https://deepspace2.github.io/PlugNPiN/configuration/).

## Before you install

PlugNPiN needs Nginx Proxy Manager, and Pi-hole or AdGuard Home, already running. Fill in every `CHANGEME` value: `NGINX_PROXY_MANAGER_HOST` and `PIHOLE_HOST` are the addresses of those apps (like `http://192.168.1.10:81`), the others are your logins. Upstream suggests a Nginx Proxy Manager user that may only manage proxy hosts and a Pi-hole app password. With AdGuard Home only, add `PIHOLE_DISABLED=true`, `ADGUARD_HOME_DISABLED=false` and the `ADGUARD_HOME_*` settings from the Variables tab. PlugNPiN reads the Docker socket (read-only) to see your containers.
