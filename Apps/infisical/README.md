---
site: https://infisical.com
source: https://github.com/Infisical/infisical
screenshots: [Secrets across environments]
keywords: [secrets management, api keys, env variables, vault, devops, HashiCorp Vault, Doppler, 1Password]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server for invites and alerts.
  - name: SMTP_PORT
    group: Email
    default: ""
    description: >-
      Port of the mail server.
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      User name for the mail server.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Password for the mail server.
  - name: SMTP_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      Sender of Infisical's emails.
  - name: SMTP_FROM_NAME
    group: Email
    default: "Infisical"
    description: >-
      Sender name.
  - name: TELEMETRY_ENABLED
    group: General
    default: "false"
    description: >-
      Send usage telemetry to Infisical.
  - name: ENCRYPTION_KEY
    group: Secrets
    default: ""
    description: >-
      Made on the first start. Keep it with your backups.
---

# Infisical

Infisical keeps API keys, passwords and certificates in one place for your team and your apps. Organise secrets by project and environment, see their history, share them safely, and inject them into apps with the CLI, SDKs or syncs to GitHub, Kubernetes and more. PostgreSQL and Redis run inside the app.

## Features

- Projects with dev, staging and production environments
- Secret versions, history and point-in-time recovery
- CLI and SDKs to load secrets into apps
- Syncs to GitHub, Vercel, AWS and Kubernetes
- Roles, approvals and audit logs

## How to use

1. Open Infisical from the your dashboard.
2. Sign up. The first account becomes the admin.
3. Create a project and add secrets, then load them with the Infisical CLI.

## Before you install

`SITE_URL` must be the address you open Infisical at, like `http://192.168.1.20:7751`. The encryption key and sign-in secret are made on the first start and kept in the app's data folder; back the folder up, as stored secrets cannot be read without the key. Sign up right after the install: the first account is the admin.
