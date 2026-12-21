---
source: https://github.com/manyfold3d/manyfold
keywords: [3d printing, 3d models, stl, model library, Thingiverse, Printables]
screenshots: [Problem finder, Browsing models, Tags]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: MULTIUSER
    group: Users
    default: ""
    description: >-
      enabled turns on log in, sign-ups, roles and permissions.
      Empty keeps single-user mode with no login.
  - name: MIN_PASSWORD_SCORE
    group: Users
    default: "4"
    description: >-
      How strong passwords must be, 0 to 4.
  - name: OIDC_ISSUER
    group: Users
    default: ""
    description: >-
      Your OpenID Connect provider's issuer address, exactly as it
      shows it. Also set PUBLIC_HOSTNAME.
  - name: OIDC_CLIENT_ID
    group: Users
    default: ""
    description: >-
      The client ID from your provider.
  - name: OIDC_CLIENT_SECRET
    group: Users
    default: ""
    description: >-
      The client secret from your provider.
  - name: OIDC_NAME
    group: Users
    default: ""
    description: >-
      The name on the login button, like Authentik.
  - name: FORCE_OIDC
    group: Users
    default: ""
    description: >-
      enabled turns off local logins so everyone uses OpenID
      Connect.
  - name: PUBLIC_HOSTNAME
    group: Address
    default: ""
    description: >-
      Your public host name, used in emails and sign-in links,
      like models.example.com.
  - name: PUBLIC_PORT
    group: Address
    default: ""
    description: >-
      Your public port when it is not 80 or 443, like 7126.
  - name: HTTPS_ONLY
    group: Address
    default: ""
    description: >-
      enabled turns on HTTPS redirects and secure cookies. Hard to
      undo; only behind HTTPS.
  - name: RAILS_RELATIVE_URL_ROOT
    group: Address
    default: ""
    description: >-
      Serve Manyfold under a sub-path, like /manyfold.
  - name: FEDERATION
    group: Sharing
    default: ""
    description: >-
      enabled shares public models on the Fediverse. Needs
      PUBLIC_HOSTNAME and HTTPS.
  - name: SMTP_SERVER
    group: Email
    default: ""
    description: >-
      Your email server for password resets and sign-up emails.
  - name: SMTP_PORT
    group: Email
    default: "25"
    description: >-
      Your email server port.
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      Login for your email server.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Password for your email server.
  - name: SMTP_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      The address emails come from.
  - name: MAX_FILE_UPLOAD_SIZE
    group: Limits
    default: "1073741824"
    description: >-
      The largest file you can upload in bytes (1 GB).
  - name: MAX_FILE_EXTRACT_SIZE
    group: Limits
    default: "1073741824"
    description: >-
      The largest file taken out of an uploaded archive in bytes.
  - name: WEB_CONCURRENCY
    group: Performance
    default: "4"
    description: >-
      How many web workers run. About one per CPU core.
  - name: PERFORMANCE_WORKER_CONCURRENCY
    group: Performance
    default: "1"
    description: >-
      How many heavy jobs (3D analysis and conversion) run at
      once.
  - name: MANYFOLD_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info, warn or error.
---

# Manyfold

Manyfold manages your collection of 3D printing files (STL, 3MF, OBJ and more). It scans your folders, shows every model in 3D in the browser, and lets you tag, sort and share them. This is the all-in-one version with its own database built in.

## Features

- 3D previews of your models in the browser
- Tags, creators, collections and other details for every model
- Upload files or zip archives, or scan folders you already have
- Finds duplicate files and formats that waste space
- Tidies files on disk into folders from tags and names
- Single user by default, or many users with roles and OpenID Connect

## How to use

1. Open Manyfold from the ZimaOS dashboard.
2. Add a library and pick /models as its folder.
3. Wait for the scan, then browse and tag your models.

## Before you install

- **Your files:** add a library with the folder `/models`, which is `/DATA/Media/3D Models` on ZimaOS.
- **No login by default.** Manyfold starts in single-user mode, so anyone who can open the page can change your library. Set `MULTIUSER` to `enabled` (it asks you to set an admin password first) before you share it.
- The IceStore image is upstream's solo image plus a start script that makes `SECRET_KEY_BASE` for this install (upstream needs one set by hand). It is kept in `config/.icestore-secret-key-base`.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

Manyfold is at http://[ZIMAOS-IP-ADDRESS]:7126.
