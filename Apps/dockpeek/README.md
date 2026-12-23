---
site: https://github.com/dockpeek/dockpeek
source: https://github.com/dockpeek/dockpeek
screenshots: [Containers, Logs, Light mode]
keywords: [docker, containers, dashboard, ports, updates, logs, Portainer]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: DOCKER_HOST_NAME
    group: Display
    default: ""
    description: >-
      The server name shown in the page. Empty asks Docker.
  - name: DOCKER_HOST_PUBLIC_HOSTNAME
    group: Display
    default: ""
    description: >-
      The host name used in port links, like your ZimaOS IP.
  - name: PORT_RANGE_GROUPING
    group: Display
    default: "true"
    description: >-
      Show long runs of ports as one range.
  - name: PORT_RANGE_THRESHOLD
    group: Display
    default: "5"
    description: >-
      How many ports in a row make a range.
  - name: TRAEFIK_LABELS
    group: Display
    default: "true"
    description: >-
      Show Traefik router addresses as links.
  - name: TAGS
    group: Display
    default: "true"
    description: >-
      Show container tags.
  - name: UPDATE_FLOATING_TAGS
    group: Updates
    default: "disabled"
    description: >-
      How to check images on floating tags like latest.
  - name: DISABLE_AUTH
    group: Security
    default: "false"
    description: >-
      true turns the sign-in off. Only do this behind a proxy that asks
      for one.
  - name: TRUST_PROXY_HEADERS
    group: Security
    default: "false"
    description: >-
      true when Dockpeek sits behind a reverse proxy.
  - name: LOG_LEVEL
    group: Logs
    default: "INFO"
    description: >-
      DEBUG, INFO, WARNING or ERROR.
---

# Dockpeek

Dockpeek is a light Docker dashboard. It lists every container with its ports as links you click to open the web page, shows which images have updates, and lets you read logs, all from one page.

## Features

- Every container with clickable port links
- Update checks for images, and one-click updates
- Live container logs
- Search and filter by name, tag or status
- Labels to rename links or hide containers
- Several Docker hosts on one page

## How to use

1. Open Dockpeek from the your dashboard.
2. Sign in with the user name and password from the log.
3. Click a port to open that app.

## Before you install

Nothing needs to be set. Dockpeek reads the Docker socket (read only) to list your containers. Each install makes its own secret key and password; the password is shown in the log (ZimaOS app settings) and saved in the data folder. Upstream ships admin/admin, which this version replaces.
