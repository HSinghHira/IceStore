---
site: https://rodzalendo.github.io/hivedock/
source: https://github.com/rodzalendo/hivedock
screenshots: [Start page, Stack, Themes]
keywords: [docker, compose, stacks, containers, updates, rollback, dashboard, Dockge, Portainer, Watchtower]
variables:
  - name: PUBLIC_HOST
    group: Server
    default: ""
    description: >-
      The address used for links on the start page, like 192.168.1.20:7859. Leave it out to use the address in your browser.
  - name: CHECK_INTERVAL
    group: Updates
    default: "30m"
    description: >-
      How often HiveDock looks for new versions, like 30m or 6h. Set to off to stop looking.
  - name: ADMIN_USER
    group: Sign-in
    default: ""
    description: >-
      Make the account with this name on first start, without the setup token. Use it with ADMIN_PASSWORD_FILE.
  - name: ADMIN_PASSWORD_FILE
    group: Sign-in
    default: ""
    description: >-
      Path inside the app to a file holding the first account's password, like /app/data/admin-password.
  - name: AUTH_TRUSTED_HEADER
    group: Sign-in
    default: ""
    description: >-
      Header that holds the signed-in user from Authelia, authentik or Caddy. Needs AUTH_TRUSTED_PROXY_CIDRS too.
  - name: AUTH_TRUSTED_PROXY_CIDRS
    group: Sign-in
    default: ""
    description: >-
      The networks your sign-in proxy sits in, like 172.17.0.0/16. Needed with AUTH_TRUSTED_HEADER.
  - name: AGENT_TOKEN
    group: More machines
    default: ""
    description: >-
      Shared token for HiveDock agents on other machines. You can also make one in Settings, Hosts.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much goes in the logs: debug, info, warn or error.
---

# HiveDock

HiveDock runs your Docker compose stacks from one web page. It finds new versions, shows the exact line it will change, updates only when you click, checks the app came back, and can put the old version back with one click. Your compose files stay plain files on your disk.

## Features

- Update checks with live progress and a health check after each update
- One-click undo of an update for 7 days, even for `latest`, or automatic undo
- A start page with icons and links for your apps, built from your stacks
- Edit compose and `.env` files, deploy and watch the output live
- Start, stop, restart, logs and a shell for each container
- Turns a `docker run` command into a compose file
- Two-step login, an activity log and six themes
- Manage more machines with a small HiveDock agent

## How to use

1. Open the app's logs and copy the `setup_token`.
2. Open HiveDock at `http://[ZIMAOS-IP-ADDRESS]:7859`, paste the token and create your account.
3. Add a stack, or put stack folders in `/DATA/AppData/hivedock/stacks`, and click Save and Deploy.

## Before you install

HiveDock talks to Docker through its socket, so it can start, stop, update and delete any container on your server; only share the login with people you trust. There is no default login: on first start HiveDock prints a one-time `setup_token` in its logs, and the first page asks for it before you create your account. Stacks are kept in `/DATA/AppData/hivedock/stacks`, one folder each, at the same path inside the app as on the server so relative paths in your compose files work. Leave `STACKS_DIR` as it is. Stacks you make in HiveDock are ordinary Docker compose projects and don't appear as ZimaOS apps; ZimaOS apps show up read-only. Undo brings back the old image, not the app's data, so keep backups of apps whose database changes on update. The app is ready about 10 seconds after it starts.
