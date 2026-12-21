---
source: https://github.com/composebastion-admin/composebastion
keywords: [docker, compose, containers, docker management, Portainer]
screenshots: [Fleet dashboard, Services, Containers, Recovery Center]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SECURE_COOKIES
    group: Web
    default: "false"
    description: >-
      Set to true when a reverse proxy serves the app over
      https.
  - name: TRUST_PROXY
    group: Web
    default: "false"
    description: >-
      Set to true behind a reverse proxy, so real visitor
      addresses are used.
  - name: CORS_ORIGINS
    group: Web
    default: ""
    description: >-
      Other web addresses allowed to call the API, comma
      separated.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server for alerts.
  - name: SMTP_PORT
    group: Email
    default: "587"
    description: >-
      Mail server port.
  - name: SMTP_USER
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: SMTP_PASS
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: SMTP_FROM
    group: Email
    default: "composebastion@example.com"
    description: >-
      From address for emails.
  - name: ALLOW_PRIVATE_AGENT_URLS
    group: Network
    default: "true"
    description: >-
      Allow host agents on private addresses like
      192.168.1.10.
  - name: ALLOW_PRIVATE_WEBHOOK_URLS
    group: Network
    default: "true"
    description: >-
      Allow alert webhooks on private addresses.
  - name: BLOCK_PRIVATE_S3_ENDPOINTS
    group: Network
    default: "false"
    description: >-
      Refuse S3 backup storage on private addresses.
  - name: BACKUP_ENCRYPTION_KEYS
    group: Backups
    default: ""
    description: >-
      Extra backup encryption keys as id:key pairs, comma
      separated.
  - name: BACKUP_ENCRYPTION_ACTIVE_KEY_ID
    group: Backups
    default: "app_secret"
    description: >-
      Which key encrypts new backups.
  - name: BACKUP_HOST_PATH_ALLOWED_ROOTS
    group: Backups
    default: ""
    description: >-
      Host folders recovery points may read, comma separated.
  - name: IMAGE_SCANNER_PROVIDER
    group: Security
    default: "auto"
    description: >-
      Image scanner: auto, trivy or off.
  - name: HOST_CHECK_INTERVAL_MS
    group: Worker
    default: "60000"
    description: >-
      How often hosts are checked, in milliseconds.
  - name: INVENTORY_SYNC_INTERVAL_MS
    group: Worker
    default: "300000"
    description: >-
      How often the inventory is refreshed, in milliseconds.
  - name: APP_SECRET
    group: Advanced
    default: "(made for you)"
    description: >-
      Key for sign-ins and backup encryption. Blank means one
      is made and kept. Never change it later.
---

# ComposeBastion

ComposeBastion is one private web console for running several Docker servers. Add hosts over SSH or with its small host agent, see every service, container, image, network and volume, deploy Compose apps from GitHub, make recovery points and test restores, and get alerts, all without logging in to a shell for routine work. This IceStore version runs the database, cache and background worker inside the same container. ComposeBastion is source-available for private use; read its license before using it at work.

## Features

- Many Docker hosts over SSH or a host agent
- Services, containers, images, networks and volumes
- Deploy Compose apps from GitHub
- Recovery points, restore tests and app moves
- Image update checks and cleanup
- Alerts, metrics, users and audit log

## How to use

1. Open the app and create the first owner account.
2. Add a Docker host with SSH, or install the ComposeBastion agent on it.
3. Check its services, then set up recovery points and alerts.

## Before you install


