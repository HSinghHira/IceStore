---
site: https://pydio.com/
source: https://github.com/linuxserver/docker-pydio-cells
screenshots: [Home]
keywords: [pydio, file sharing, file sync, collaboration, nextcloud, dropbox, workspaces, cloud storage]
variables:
  - name: SERVER_IP
    group: Access
    default: ""
    description: >-
      Your server IP, for the self-signed certificate. Blank uses the
      address in EXTERNALURL.
---

# Pydio Cells

Pydio Cells is a file sharing and collaboration platform you host yourself. Make workspaces for teams, share files and folders with links, sync with the desktop app, and control who can do what. This app runs Cells with its MariaDB database inside, so it is one app with one folder.

## Features

- Workspaces for teams and people
- Share links with passwords and expiry dates
- Desktop sync and mobile apps
- Fine-grained permissions and an audit log
- MariaDB built in

## How to use

1. Set EXTERNALURL to https://[ZIMAOS-IP-ADDRESS]:8537 with your ZimaOS IP, then install.
2. Open the app's logs and find the box marked CREDENTIALS with the database details.
3. Open https://[ZIMAOS-IP-ADDRESS]:8537, accept the certificate warning, and follow the setup wizard: pick MySQL, type the database details from the box, and make your admin user.

## Before you install

Before you install, replace [ZIMAOS-IP-ADDRESS] in EXTERNALURL with your ZimaOS IP address. The setup wizard asks for a database: the details are in the app's logs, in the box marked CREDENTIALS (host 127.0.0.1, port 3306). Open the https address and accept the warning about the self-signed certificate.
