---
source: https://github.com/amir20/dozzle
keywords: [docker logs, logs, log viewer, containers, monitoring]
screenshots: [Live container logs, Search in logs]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: DOZZLE_ADMIN_USER
    group: Sign-in
    default: "admin"
    description: >-
      Name of the user made on the first start.
  - name: DOZZLE_ADMIN_PASSWORD
    group: Sign-in
    default: "(made for you)"
    description: >-
      Password for that user. Only used when users.yml is
      made. Blank means one is made and printed in the log.
  - name: DOZZLE_AUTH_PROVIDER
    group: Sign-in
    default: "simple"
    description: >-
      simple (users.yml), forward-proxy, oidc or none.
  - name: DOZZLE_ENABLE_ACTIONS
    group: Features
    default: "false"
    description: >-
      true adds start, stop and restart buttons for
      containers.
  - name: DOZZLE_ENABLE_SHELL
    group: Features
    default: "false"
    description: >-
      true lets you open a shell in containers from the
      browser.
  - name: DOZZLE_FILTER
    group: Features
    default: ""
    description: >-
      Show only matching containers, for example
      label=com.example.app.
  - name: DOZZLE_LEVEL
    group: Logging
    default: "info"
    description: >-
      Dozzle's own log detail.
---

# Dozzle

Dozzle is a small, fast web page that shows the logs of every container on your ZimaOS live, as they happen. Pick a container (or a whole app) on the left and watch its log stream, search and filter it, split the screen to follow several at once, and see live CPU and memory use. It stores no logs itself: it reads them straight from Docker.

## Features

- Live logs of every container
- Search, filter and highlight
- Several logs side by side
- Live CPU and memory graphs
- Groups containers by app (compose project)
- Sign-in on from the start

## How to use

1. Open the app and sign in as admin with the password from the app log.
2. Pick a container on the left.
3. Search with the magnifier or Ctrl+F.

## Before you install

Dozzle reads the Docker socket of ZimaOS, so it sees every container and its logs.
