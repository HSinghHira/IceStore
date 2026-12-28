---
site: https://netboxlabs.com/oss/netbox/
source: https://github.com/linuxserver/docker-netbox
screenshots: [Dashboard, Prefixes, Rack]
keywords: [netbox, ipam, dcim, network documentation, ip address management, racks, homelab, inventory]
variables:
  - name: SUPERUSER_EMAIL
    group: Login
    default: "admin@example.com"
    description: >-
      The email of the admin user made on first start.
  - name: SUPERUSER_PASSWORD
    group: Login
    default: ""
    description: >-
      The admin password on first start. Leave it out to use the one made
      for you.
  - name: ALLOWED_HOST
    group: Access
    default: "*"
    description: >-
      The host name you open NetBox at. Only read on first start, into
      configuration.py.
  - name: CSRF_TRUSTED_ORIGINS
    group: Access
    default: ""
    description: >-
      Extra trusted addresses, single quoted and comma separated, like
      'https://netbox.example.com'. Only read on first start.
  - name: BASE_PATH
    group: Access
    default: ""
    description: >-
      Serve NetBox under a path like netbox/. Only read on first start.
  - name: REMOTE_AUTH_ENABLED
    group: Sign-in
    default: "False"
    description: >-
      True to trust a sign-in header from a reverse proxy.
  - name: REMOTE_AUTH_HEADER
    group: Sign-in
    default: "HTTP_REMOTE_USER"
    description: >-
      The header that names the signed-in user.
  - name: REMOTE_AUTH_AUTO_CREATE_USER
    group: Sign-in
    default: "False"
    description: >-
      True to make NetBox users for new proxy sign-ins.
  - name: REMOTE_AUTH_BACKEND
    group: Sign-in
    default: "netbox.authentication.RemoteUserBackend"
    description: >-
      The Django sign-in backend.
  - name: REMOTE_AUTH_DEFAULT_GROUPS
    group: Sign-in
    default: "[]"
    description: >-
      Groups for new proxy users.
  - name: REMOTE_AUTH_DEFAULT_PERMISSIONS
    group: Sign-in
    default: "{}"
    description: >-
      Permissions for new proxy users.
---

# NetBox

NetBox is the source of truth for your network. Write down every device, rack, cable, circuit, IP address, prefix, VLAN and virtual machine in one place, see how they connect, and use its API to drive automation. This app runs NetBox with its PostgreSQL database and Redis inside, so it is one app with one folder.

## Features

- Devices, racks, cables and power
- IP addresses, prefixes, VLANs and VRFs
- Virtual machines and clusters
- A full REST and GraphQL API
- PostgreSQL and Redis built in
- Login made for you on first start

## How to use

1. Wait for the first start to finish (a few minutes) and open the app's logs.
2. Find the box marked CREDENTIALS.
3. Sign in as admin with that password and start adding sites and devices.

## Before you install

The first start sets up the database and can take several minutes. The login is in the app's logs, in the box marked CREDENTIALS. The username is admin. Settings are in /DATA/AppData/netbox/config/configuration.py. Restart the app after you change it.
