---
site: https://getarcane.app
source: https://github.com/getarcaneapp/arcane
keywords: [docker, containers, compose, docker management, images, Portainer]
screenshots: [Dashboard]
variables:
  - name: ARCANE_DEFAULT_ADMIN_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Your own first admin password, used only when the admin account is made. At least 12 characters with upper and lower case letters, a number and a symbol. Leave it out to get a random one in the CREDENTIALS box.
  - name: ARCANE_DEFAULT_ADMIN_USERNAME
    group: Sign-in
    default: "arcane"
    description: >-
      The first admin's user name.
  - name: ARCANE_ENCRYPTION_KEY
    group: Sign-in
    default: ""
    description: >-
      The key that encrypts saved registry and Git passwords. It is made on first start; only set it to bring back a key from an older install, and never change it afterwards.
  - name: ARCANE_APP_URL
    group: Server
    default: ""
    description: >-
      Arcane's own address, like https://arcane.example.com, for links and OpenID sign-in.
  - name: ARCANE_TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      Addresses of reverse proxies whose client IP headers Arcane trusts.
  - name: ARCANE_ANALYTICS_ENABLED
    group: Server
    default: "true"
    description: >-
      Set to false to stop the daily anonymous heartbeat to Arcane's developers.
  - name: ARCANE_UI_CONFIGURATION_DISABLED
    group: Server
    default: "false"
    description: >-
      Set to true to lock the settings pages, so settings only come from variables.
  - name: ARCANE_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info, warn or error.
---

# Arcane

Arcane is a clean, modern dashboard for Docker. See and control your containers, images, networks and volumes, write and deploy compose projects, and get told when images have updates.

## Features

- Containers: start, stop, logs, stats and a terminal
- Compose projects with an editor, Git sync and templates
- Images, networks and volumes, with clean-up of unused ones
- Image update checks and automatic updates
- Users, roles, OpenID sign-in and API keys
- Manage more Docker hosts with Arcane agents

## How to use

1. Open the app's logs and copy the admin login from the box marked CREDENTIALS.
2. Open Arcane, sign in and change the password.
3. Manage your containers, or create a project to deploy a compose file.

## Before you install

Arcane talks to Docker through its socket, so it can start, stop and delete any container on your server; only share the login with people you trust. Nothing has to be set first: on the first start the app makes its own encryption key and a random admin password and keeps them in `/DATA/AppData/arcane/data/.icestore`. The login (user `arcane`) is printed in the app's logs, in the box marked CREDENTIALS; sign in at `http://[ZIMAOS-IP-ADDRESS]:7302` and change the password. Projects are kept in `/DATA/AppData/arcane/projects`, at the same path inside the app as on the server, so relative paths in your compose files work; leave `ARCANE_PROJECTS_DIRECTORY` as it is. Projects are ordinary Docker compose projects and don't appear as ZimaOS apps. The app is ready about 20 seconds after it starts.
