---
site: https://github.com/fearmikey/Vectura-Garage-Server
source: https://github.com/fearmikey/Vectura-Garage-Server
screenshots: [Your garage, Vehicle overview, Service schedule]
keywords: [car, vehicle maintenance, fuel log, garage, service history, LubeLogger, Hammond, mileage]
variables:
  - name: GARAGE_ADMIN_USER
    group: Setup
    default: ""
    description: >-
      First account name. Only used while there is no account.
  - name: GARAGE_ADMIN_PASSWORD
    group: Setup
    default: ""
    description: >-
      First account password with at least 12 characters.
  - name: GARAGE_BASE_URL
    group: Network
    default: ""
    description: >-
      Public address used in the setup link and the WebDAV
      address.
  - name: GARAGE_SECURE_COOKIES
    group: Network
    default: ""
    description: >-
      Set to true when the server is only reached over HTTPS.
  - name: GARAGE_OIDC_ISSUER
    group: Sign-in
    default: ""
    description: >-
      OIDC issuer address.
  - name: GARAGE_OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      OIDC client ID.
  - name: GARAGE_OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      OIDC client secret.
---

# Vectura Garage Server

Vectura Garage Server is the home server for the Vectura Garage Android app. See every vehicle in your browser with its service history, schedule, fuel and charging log, expenses, parts, documents and trips. The app syncs to it with an app password, and several people can each keep their own private garage on one server.

## Features

- Vehicles with service history, schedule and reminders
- Fuel and charging log with costs and economy
- Expenses, parts, mods, documents, notes and trips
- Two-way sync and backups with the Vectura Garage app
- CSV export and a PDF service report per vehicle
- Several people, invites, two-step sign-in and OIDC

## How to use

1. Open the app's log in ZimaOS and find the one-time setup link.
2. Open it with http://[ZIMAOS-IP-ADDRESS]:8624 in place of the address in the link.
3. Create your account and add a vehicle.
4. In the Android app, connect to this server with the app password from Backups and settings.

## Before you install

The setup link is only in the app's log. You can also set GARAGE_ADMIN_USER and GARAGE_ADMIN_PASSWORD before the first start. More settings are in the Variables tab; add them in the app settings.
