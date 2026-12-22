---
screenshots: [Home, Stack, Security scan, Restic backup]
site: https://github.com/Aerya/Dockge-Enhanced
source: https://github.com/Aerya/Dockge-Enhanced
keywords: [docker, compose, stacks, containers, docker management, backup, restic, container updates, Dockge, Portainer]
variables:
  - name: DOCKGE_IMAGE_AUTO_UPDATE_MODE
    group: Updates
    default: "off"
    description: >-
      How image updates run for all stacks: off (you start them), immediate
      or scheduled. Per-image exceptions set in the web page stay as they are.
  - name: DOCKGE_IMAGE_AUTO_UPDATE_TIME
    group: Updates
    default: "02:00"
    description: >-
      The time of day (HH:MM) for scheduled updates.
  - name: COMPOSE_FILENAME
    group: Stacks
    default: compose.yaml
    description: >-
      The file name for new stacks: compose.yaml, compose.yml,
      docker-compose.yaml or docker-compose.yml.
  - name: DOCKGE_DEFAULT_SHELL
    group: Stacks
    default: sh
    description: >-
      The shell the web terminal opens inside containers, like bash.
  - name: DOCKGE_DISABLE_VOLUME_USAGE
    group: Stacks
    default: "0"
    description: >-
      Set to 1 to stop measuring the size of volumes and bind folders.
  - name: DOCKGE_FILE_MANAGER_ROOT
    group: Stacks
    default: ""
    description: >-
      A folder inside the app that the file manager may open. Off when empty.
  - name: DOCKGE_PUBLIC_URL
    group: Server
    default: ""
    description: >-
      The address you open Dockge Enhanced at, like
      http://[ZIMAOS-IP-ADDRESS]:7336. Only used for links in Discord
      notifications.
  - name: DOCKER_API_VERSION
    group: Server
    default: ""
    description: >-
      Fixes the Docker API version, for older Docker installs that refuse the
      newest one.
  - name: DOCKGE_USAGE_COUNT
    group: Server
    default: "true"
    description: >-
      Set to false to stop the anonymous weekly install count.
  - name: DOCKGE_AUTH_MODE
    group: Sign-in
    default: ""
    description: >-
      local (accounts), disabled (no sign-in) or trusted-proxy. Empty keeps
      the normal accounts and the "Disable authentication" setting.
  - name: DOCKGE_AUTH_PROXY_HEADER
    group: Sign-in
    default: x-forwarded-user
    description: >-
      The header that holds the signed-in user in trusted-proxy mode.
  - name: DOCKGE_AUTH_PROXY_TRUSTED_NETWORKS
    group: Sign-in
    default: ""
    description: >-
      The proxy addresses allowed to send that header, like 172.17.0.0/16.
      Needed in trusted-proxy mode.
  - name: DOCKGE_AUTH_PROXY_ADMIN_USERS
    group: Sign-in
    default: ""
    description: >-
      Comma-separated proxy users that become administrators on first sign-in.
  - name: DOCKGE_BOOTSTRAP_USERNAME
    group: Sign-in
    default: ""
    description: >-
      Makes the first administrator with this name on the very first start,
      instead of the setup page.
  - name: DOCKGE_BOOTSTRAP_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The password for that first administrator.
  - name: DOCKGE_OIDC_ISSUER
    group: OIDC / SSO
    default: ""
    description: >-
      Your sign-in provider's address, like https://id.example.com. Turns on
      SSO sign-in next to local accounts.
  - name: DOCKGE_OIDC_CLIENT_ID
    group: OIDC / SSO
    default: ""
    description: >-
      The client ID from your sign-in provider.
  - name: DOCKGE_OIDC_CLIENT_SECRET
    group: OIDC / SSO
    default: ""
    description: >-
      The client secret. Leave empty for a public client.
  - name: DOCKGE_OIDC_REDIRECT_URI
    group: OIDC / SSO
    default: ""
    description: >-
      The callback address, ending in /api/auth/oidc/callback, like
      https://dockge.example.com/api/auth/oidc/callback.
  - name: DOCKGE_OIDC_SCOPES
    group: OIDC / SSO
    default: openid profile email
    description: >-
      The scopes to ask for. Add groups when you use admin groups.
  - name: DOCKGE_OIDC_USERNAME_CLAIM
    group: OIDC / SSO
    default: preferred_username
    description: >-
      The claim used as the user name.
  - name: DOCKGE_OIDC_ADMIN_USERS
    group: OIDC / SSO
    default: ""
    description: >-
      Comma-separated SSO user names that become administrators.
  - name: DOCKGE_OIDC_ADMIN_GROUPS
    group: OIDC / SSO
    default: ""
    description: >-
      Comma-separated groups whose members are administrators.
  - name: DOCKGE_OIDC_LINK_EXISTING
    group: OIDC / SSO
    default: "false"
    description: >-
      Set to true so the first SSO sign-in links a local account with the
      same name.
  - name: DOCKGE_OIDC_DISABLE_LOCAL_LOGIN
    group: OIDC / SSO
    default: "false"
    description: >-
      Set to true to hide the password form and allow only SSO.
  - name: DOCKGE_OIDC_BUTTON_LABEL
    group: OIDC / SSO
    default: Sign in with SSO
    description: >-
      The text on the SSO button.
  - name: DOCKGE_OIDC_ALLOW_HTTP
    group: OIDC / SSO
    default: "false"
    description: >-
      Set to true to allow http:// addresses for the provider and callback.
      For tests only.
---

# Dockge Enhanced

Dockge Enhanced is an actively maintained fork of [Dockge](https://github.com/louislam/dockge), the web page for Docker compose stacks. It keeps Dockge's simple compose editor and adds backups, image updates with rollback, monitoring, security checks and control of several servers from one page.

## Features

- Create, edit, start, stop and update compose stacks, with `.env` and override editors
- Restic backups of stacks, bind mounts and volumes, with selective restore
- Image update checks, scheduled or automatic updates with rollback
- CPU, RAM and disk monitoring, crash-loop detection and healthcheck auto-heal
- Several Dockge Enhanced servers linked together, with stack moves and replicas between them
- Restricted accounts, two-factor sign-in, OIDC sign-in and Trivy vulnerability scans
- Docker cleanup for images, volumes, networks and build cache, with previews

## How to use

1. Open Dockge Enhanced at `http://[ZIMAOS-IP-ADDRESS]:7336` and create your admin account.
2. Click "Compose", paste or write a compose file and give the stack a name.
3. Click "Deploy" and watch it start.
4. Open Monitoring, Backup and the Enhanced page for updates, scans and schedules.

## Before you install

Dockge Enhanced talks to Docker through its socket, so it can start, stop, update and delete any container on your server; only share the login with people you trust. There is no default login: the first page asks you to create the admin account. Stacks are kept in `/DATA/AppData/dockge-enhanced/stacks`, one folder each, at the same path inside the app as on the server so relative paths in your compose files work. Leave `DOCKGE_STACKS_DIR` as it is. For local Restic backups, pick `/backup` as the destination; it is kept in `/DATA/AppData/dockge-enhanced/backup`. Stacks you make here are ordinary Docker compose projects and don't appear as ZimaOS apps. It can run next to the plain Dockge app; each keeps its own stacks folder. More settings, like scheduled updates and OIDC sign-in, are in the Variables tab; add them in the app settings.
