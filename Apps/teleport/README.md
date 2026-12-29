---
site: https://goteleport.com
source: https://github.com/gravitational/teleport
screenshots: [Users, Edit user]
keywords: [SSH, zero trust, access, bastion, Kubernetes, audit, certificates, VPN]
variables:
  - name: TELEPORT_CLUSTER_NAME
    group: Cluster
    default: "icestore"
    description: >-
      Name of the cluster. Set it before the first start; it cannot change later.
  - name: TELEPORT_ADMIN
    group: Cluster
    default: "admin"
    description: >-
      User name of the first admin, made on the first start.
  - name: TELEPORT_LOG_LEVEL
    group: Logging
    default: "INFO"
    description: >-
      Log level (DEBUG, INFO, WARN, ERROR).
---

# Teleport

Teleport is an access platform that replaces shared SSH keys, VPNs and database passwords with short-lived certificates tied to a user. Add your Linux servers, Kubernetes clusters, databases, Windows desktops and internal web apps to one cluster, sign in once with a password and second factor, and reach them from the browser or the tsh command line. Every session is recorded and every action goes into an audit log, with roles and access requests deciding who can reach what.

## Features

- SSH, Kubernetes, database, desktop and web app access
- Short-lived certificates instead of shared keys
- Session recording and audit log
- Roles, access requests and just-in-time access
- Web terminal and the tsh command line
- One port for everything with TLS routing

## How to use

1. Copy the admin invite link from the app's log (or admin-invite.txt in the data folder) and open it within an hour.
2. Accept the browser warning (the certificate is self-signed), set a password and add the one-time-code app.
3. Add a server or app from Enroll New Resource; agents connect to [ZIMAOS-IP-ADDRESS]:8466.

## Before you install

Replace [ZIMAOS-IP-ADDRESS] in PUBLIC_ADDR with your ZimaOS IP address before you install. Agents, tsh and invite links use that address. Open https://[ZIMAOS-IP-ADDRESS]:8466 (https, not http). The certificate is self-signed, so the browser warns once. On the first start the log shows an invite link for the admin user, valid one hour. It is also saved as admin-invite.txt in the data folder. If it expired, run tctl users reset admin in the container's terminal.
