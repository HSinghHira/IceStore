---
site: https://busnes.app/manuals/kyyard-server/
source: https://github.com/Busnes-app/KyYard-server
keywords: [docker, kubernetes, containers, control panel, Portainer]
services:
  - { name: Web App, path: /, icon: monitor }
variables:
  - name: KY_DOCKER_SOCKET
    group: Docker
    default: "/var/run/docker.sock"
    description: >-
      The Docker socket KyYard uses for Local Docker. Set it empty to turn
      Local Docker off (also remove the docker.sock volume to take away its
      access).
  - name: KY_CONTAINER_ALLOW_PRIVILEGED
    group: Docker
    default: "false"
    description: >-
      Let organization admins run containers with host-level settings
      (privileged, devices, host networking, system folders). On makes every
      organization admin root on every Docker host.
  - name: KY_REGISTRY_ALLOW_PRIVATE
    group: Docker
    default: "false"
    description: >-
      Let organization admins add an image registry on your own network
      (like 192.168.x.x).
  - name: KY_AGENT_IMAGE
    group: Docker
    default: ""
    description: >-
      The agent image for remote hosts and clusters, pinned by digest
      (ghcr.io/busnes-app/kyyard@sha256:...). Left empty, KyYard finds its
      own image.
  - name: KY_BACKUP_KEEP
    group: Backups
    default: "7"
    description: >-
      How many local backup capsules to keep in the backups folder.
  - name: KY_BACKUP_DEPOSIT_INTERVAL
    group: Backups
    default: "24h"
    description: >-
      How often to make a backup, like 24h or 168h. 0 turns scheduled
      backups off. The Backup page can change it.
  - name: KY_BACKUP_ALLOW_PRIVATE_RECOVERY
    group: Backups
    default: "false"
    description: >-
      Set to true to send backups to a KyRecovery on your own network.
  - name: KY_SSO_ENABLED
    group: Sign-in
    default: "false"
    description: >-
      Set to true to allow single sign-on with KyIdentity (KySignOn) or
      another OpenID Connect server.
  - name: KY_KYSIGNON_ISSUER
    group: Sign-in
    default: ""
    description: >-
      The KyIdentity (KySignOn) address.
  - name: KY_KYSIGNON_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The client ID from KyIdentity.
  - name: KY_KYSIGNON_SECRET
    group: Sign-in
    default: ""
    description: >-
      The client secret from KyIdentity.
  - name: KY_KYSIGNON_HMAC_SECRET
    group: Sign-in
    default: ""
    description: >-
      The HMAC secret from KyIdentity.
  - name: KY_OIDC_ISSUER
    group: Sign-in
    default: ""
    description: >-
      Another OpenID Connect server's address, instead of KyIdentity.
  - name: KY_OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The OpenID Connect client ID.
  - name: KY_OIDC_SECRET
    group: Sign-in
    default: ""
    description: >-
      The OpenID Connect client secret.
  - name: KY_SSO_AUTO_PROVISION
    group: Sign-in
    default: "false"
    description: >-
      Set to true to make an account the first time someone signs in with
      single sign-on.
  - name: KY_CAPTCHA_PROVIDER
    group: Sign-in
    default: "pow"
    description: >-
      The sign-in check: pow (a short puzzle the browser solves, no third
      party) or none.
  - name: KY_COOKIE_DOMAIN
    group: Server
    default: ""
    description: >-
      Set only to share the sign-in cookie across subdomains.
  - name: KY_RETENTION_DISK_BUDGET
    group: Server
    default: "201326592"
    description: >-
      Bytes of database the metrics and inventory may fill (192 MiB). 0
      turns the limit off.
---

# KyYard

KyYard is the container control panel of the Busnes Ky Suite. It shows the containers on this ZimaOS right away (Local Docker), with their logs and resource use, and lets you start, stop, update and back them up. More Docker hosts and Kubernetes clusters can be added. Local accounts with two-step sign-in work on their own; KyIdentity (also in IceStore) sign-in is optional.

## Features

- Containers, images, logs and resource use on one page
- Start, stop, restart, edit and update containers, and compose projects
- More Docker hosts and Kubernetes clusters through an agent
- Organizations, roles, local accounts with two-step sign-in, or KyIdentity and other OpenID Connect sign-in
- Sealed backups of KyYard itself, with KyRecovery
- An MCP link so an AI agent can look at (and, if you allow it, restart) your containers

## How to use

1. Point an https reverse proxy at `http://[ZIMAOS-IP-ADDRESS]:7155` and set `KY_APP_URL` to its address before you install.
2. Open that https address and sign in as `admin` with the password from the app log (CREDENTIALS).
3. Choose a new password and turn on two-step sign-in.
4. Open **Containers**: **Local Docker** shows the containers on this ZimaOS.

## Before you install

**KyYard requires https to sign in. Set `KY_APP_URL` first.** KyYard only allows plain http on localhost. It starts as `https://yard.example.com`: replace that with the https address of your own reverse proxy (such as Nginx Proxy Manager or a Cloudflare tunnel), pointed at `http://[ZIMAOS-IP-ADDRESS]:7155`, and put the proxy's address in `KY_TRUSTED_PROXIES`. Until then KyYard runs on `http://localhost:9273` inside the container and opening `http://[ZIMAOS-IP-ADDRESS]:7155` directly shows the sign-in page, but sign-in fails. Give KyYard its own hostname, not one shared with another Ky app.

**KyYard gets the ZimaOS Docker socket** (`/var/run/docker.sock`), so it can start, stop, change and remove every app on this ZimaOS. That is the same as root on this machine: only give admin and organization admin accounts to people you trust. Remove the socket volume to manage only remote hosts.

When `KY_ADMIN_PASSWORD` is empty, the first password is in the **CREDENTIALS** box in the app logs and in `initial-admin-password` in `/DATA/AppData/kyyard/data` (open it with the Files app). KyYard asks for a new password at the first sign-in; delete the file after. More optional settings are in the Variables tab; add them in the app settings.
