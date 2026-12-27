---
source: https://github.com/Turbootzz/Nimbus
screenshots: [The dashboard with widgets, Services with live status, Metrics, Theme settings]
keywords: [dashboard, homelab, start page, status page, Homepage, Homarr, Dashy, Heimdall]
variables:
  - name: INITIAL_ADMIN_EMAIL
    group: First admin
    default: "admin@nimbus.local"
    description: >-
      The first admin's email. Only used while Nimbus has no users.
  - name: INITIAL_ADMIN_PASSWORD
    group: First admin
    default: ""
    description: >-
      The first admin's password, 8 characters or more. Leave it out to
      use the one made on first start, shown in the CREDENTIALS box.
  - name: ENCRYPTION_KEY
    group: Server
    default: ""
    description: >-
      Your own key for saved integration credentials. Leave it out to use
      the one Nimbus makes.
---

# Nimbus

Nimbus is a start page for your home server. Add your services and see at a glance which are up, with response times, widgets for Proxmox, Jellyfin, Immich, Pi-hole and more, several boards, themes and a user for everyone in your home.

## Features

- Service cards with live health checks, response times and uptime
- Widgets for clock, weather, calendar, RSS, notes, system stats and more
- Integrations for Proxmox, Home Assistant, Jellyfin, Immich, Pi-hole, the arr apps and more
- Several boards, a shared read-only board and a kiosk view for wall screens
- Themes like Catppuccin, Nord and Dracula, custom fonts and CSS
- Several users with an admin panel, import from Homepage, Homarr, Homer or Dashy

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open Nimbus from the your dashboard and sign in with that email and password.
3. Click Add Service, or import your old dashboard in Settings, Export & Import.
4. Change the admin's email and password in your profile.

## Before you install

Nimbus makes its first admin on first start: the email is `admin@nimbus.local` and the password is shown in the app's logs in the box marked CREDENTIALS (also saved in `/DATA/AppData/nimbus/data/secrets.env`). Change both in your profile once you are in. The first start takes about a minute.
