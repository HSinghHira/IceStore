---
site: https://flowctl.net
source: https://github.com/cvhariharan/flowctl
screenshots: [Flows in a namespace, Schedules of a flow, Remote nodes]
keywords: [workflow, automation, runbooks, self-service, scripts, ssh, approvals, Rundeck, StackStorm, Jenkins]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: FLOWCTL_APP__ADMIN_USERNAME
    group: Admin
    default: "flowctl_admin"
    description: >-
      Admin user name. It cannot change after the first start.
  - name: FLOWCTL_APP__ADMIN_PASSWORD
    group: Admin
    default: ""
    description: >-
      Admin password, at least 8 characters. Leave empty for a random one.
  - name: FLOWCTL_SCHEDULER__WORKERS
    group: Runs
    default: "20"
    description: >-
      How many flows can run at once.
  - name: FLOWCTL_SCHEDULER__FLOW_EXECUTION_TIMEOUT
    group: Runs
    default: "1h"
    description: >-
      Longest time a run may take.
  - name: FLOWCTL_LOGGER__RETENTION_TIME
    group: Runs
    default: "0s"
    description: >-
      Delete run logs older than this, like 720h. 0s keeps them.
  - name: FLOWCTL_MESSENGERS__EMAIL__ENABLED
    group: Email
    default: "false"
    description: >-
      Set true to send notifications by email.
  - name: FLOWCTL_MESSENGERS__EMAIL__HOST
    group: Email
    default: ""
    description: >-
      Mail server.
  - name: FLOWCTL_MESSENGERS__EMAIL__PORT
    group: Email
    default: "587"
    description: >-
      Port of the mail server.
  - name: FLOWCTL_MESSENGERS__EMAIL__USERNAME
    group: Email
    default: ""
    description: >-
      User name for the mail server.
  - name: FLOWCTL_MESSENGERS__EMAIL__PASSWORD
    group: Email
    default: ""
    description: >-
      Password for the mail server.
  - name: FLOWCTL_MESSENGERS__EMAIL__FROM_ADDRESS
    group: Email
    default: "flowctl@flowctl.internal"
    description: >-
      Sender of notification emails.
---

# Flowctl

Flowctl runs your scripts and automation as workflows that others can start from a web page. Describe a flow in YAML with inputs and steps, run it on this server or on remote machines over SSH, and add approvals, schedules, notifications and a full log of every run. PostgreSQL runs inside the app.

## Features

- Workflows in YAML with forms for their inputs
- Run steps here or on remote nodes over SSH
- Approvals before a flow runs
- Cron schedules and live logs of every run
- Users, groups, namespaces and encrypted credentials

## How to use

1. Open Flowctl from the your dashboard.
2. Sign in with the user name and password in the CREDENTIALS banner of the app's logs.
3. Create a flow, give it inputs and steps, then run it from its form.

## Before you install

The admin password is made on the first start and shown in the CREDENTIALS banner in the app's logs; set `FLOWCTL_APP__ADMIN_PASSWORD` to choose one (it is applied on every start). Flows run inside this app or on remote machines you add as nodes over SSH. The Docker executor is not available, as the app has no access to Docker. Set `FLOWCTL_APP__ROOT_URL` to the address you open it at.
