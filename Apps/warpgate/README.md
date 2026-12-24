---
site: https://warpgate.null.page/
source: https://github.com/warp-tech/warpgate
screenshots: [SSH through Warpgate]
keywords: [bastion, ssh, jump host, pam, session recording, zero trust, Teleport, Boundary]
services:
  - { name: Web page, path: /@warpgate, icon: globe }
variables:
  - name: WARPGATE_ADMIN_PASSWORD
    group: First start
    default: ""
    description: >-
      Password for the admin account, used on the first start only. Leave
      it out to get a random one in the logs.
---

# Warpgate

Warpgate sits between people and your servers. Everyone signs in to Warpgate, with two-factor or SSO if you like, and Warpgate opens the connection to the SSH server, web app or database they are allowed to reach, and records the session.

## Features

- SSH, HTTPS, MySQL and PostgreSQL targets
- Works with normal clients, nothing to install
- Users, roles, two-factor and OpenID Connect sign-in
- Session recording and replay in the browser
- Web admin page

## How to use

1. Open Warpgate from the your dashboard and accept the certificate warning.
2. Sign in as admin with the password from the app's logs.
3. Add targets and users, then connect with ssh admin:target@[ZIMAOS-IP-ADDRESS] -p 7720.

## Before you install

Warpgate sets itself up on the first start. The admin password is in the app's logs, in the box marked CREDENTIALS, and in `/DATA/AppData/warpgate/data/.admin-password`; to choose your own, set `WARPGATE_ADMIN_PASSWORD` before the first start. The web page is https with its own certificate, so accept the browser warning. SSH connections go to port 7720.
