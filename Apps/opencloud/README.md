---
site: https://opencloud.eu
source: https://github.com/opencloud-eu/opencloud
keywords: [file sync, cloud storage, file sharing, webdav, spaces, Nextcloud, ownCloud, Dropbox, Seafile]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: IDM_ADMIN_PASSWORD
    group: General
    default: ""
    description: >-
      Admin password for the first start. Leave empty for a random one,
      printed in the app's logs.
  - name: PROXY_TLS
    group: General
    default: "true"
    description: >-
      Serve https with a self-signed certificate. Set false behind a
      reverse proxy that does https.
  - name: OC_LOG_LEVEL
    group: Logs
    default: "error"
    description: >-
      debug, info, warn or error.
  - name: NOTIFICATIONS_SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server for share notifications.
  - name: NOTIFICATIONS_SMTP_PORT
    group: Email
    default: ""
    description: >-
      Port of the mail server.
  - name: NOTIFICATIONS_SMTP_SENDER
    group: Email
    default: ""
    description: >-
      Sender, like OpenCloud <cloud@example.com>.
  - name: NOTIFICATIONS_SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      User name for the mail server.
  - name: NOTIFICATIONS_SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Password for the mail server.
---

# OpenCloud

OpenCloud keeps your files on your own server and syncs them to your computers and phones. Share files and folders with links or with other users, work together in project spaces, and find everything with search. It stores files on disk, with no database to run.

## Features

- Sync clients for Windows, macOS, Linux, Android and iOS
- Project spaces for teams, with their own members
- Share links with passwords and expiry dates
- Versions and a trash bin for every file
- Full text search and previews

## How to use

1. Open OpenCloud from the your dashboard and accept the self-signed certificate.
2. Sign in as admin with the password printed in the app's logs on the first start.
3. Add users in the admin settings and install the desktop or phone app.

## Before you install

OpenCloud only answers at the address in `OC_URL`, so it must be `https://` and your ZimaOS IP with port 7732, or a domain that points to it. The admin password is made on the first start and printed in the app's logs; change it later in OpenCloud. The certificate is self-signed, so your browser and the apps ask you to accept it.
