---
site: https://www.printstash.org
source: https://github.com/xiao-villamor/PrintStash
screenshots: [Library, 3D viewer, G-code viewer]
keywords: [3d printing, stl, 3mf, gcode, model library, asset manager, Thingiverse, Printables, Manyfold]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: VAULT_SETUP_ADMIN_USERNAME
    group: Setup
    default: ""
    description: >-
      Make the admin on the first start instead of in the browser. Needs
      VAULT_SETUP_MODE=environment and VAULT_SETUP_ADMIN_PASSWORD.
  - name: VAULT_SETUP_ADMIN_PASSWORD
    group: Setup
    default: ""
    description: >-
      Password for VAULT_SETUP_ADMIN_USERNAME.
  - name: VAULT_SETUP_ALLOWED_HOSTS
    group: Setup
    default: ""
    description: >-
      A host name (like printstash.example.net) allowed to run the first
      setup, when you open it through a reverse proxy.
  - name: VAULT_REMEMBER_ME_DAYS
    group: Sign-in
    default: ""
    description: >-
      How many days "remember me" keeps you signed in.
  - name: VAULT_SESSION_COOKIE_SECURE
    group: Sign-in
    default: "false"
    description: >-
      Set to true when PrintStash is behind an https reverse proxy.
  - name: VAULT_JWT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Your own sign-in signing secret. Without it one is made and kept in
      the database.
  - name: VAULT_MMF_CLIENT_ID
    group: Model sites
    default: ""
    description: >-
      MyMiniFactory OAuth client id, to connect a MyMiniFactory account.
  - name: VAULT_MMF_CLIENT_SECRET
    group: Model sites
    default: ""
    description: >-
      MyMiniFactory OAuth client secret.
  - name: VAULT_CAMERA_ALLOWED_NETWORKS
    group: Cameras
    default: "10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,fc00::/7"
    description: >-
      Networks where printer cameras may be, separated by commas.
---

# PrintStash

PrintStash keeps your 3D printing files in one searchable library. Upload STL, 3MF, STEP and G-code files or index a folder you already have, and it makes previews, reads the print settings and lets you find models by name, tag or look. It can also talk to your printers and cameras.

## Features

- Library for STL, 3MF, OBJ, STEP and G-code files
- Automatic thumbnails, 3D viewer and G-code viewer
- Search, tags, collections and similar-model search
- Index existing folders and NAS shares
- Printer connections, cameras and print history
- Several users, backups and import from model sites

## How to use

1. Open PrintStash and make your admin account.
2. Upload a model, or add a folder under Settings, Library sources.
3. Search, tag and open models in the 3D viewer.

## Before you install

Open `http://[ZIMAOS-IP-ADDRESS]:7464` right after the first start and make your account: **the first account becomes the administrator**, and `VAULT_SETUP_MODE=trusted_network` lets anyone on your home network do it. Change it to `disabled` after setup. To index files you already have, add that folder as a volume in the app settings and add it under Settings, Library sources. More settings are in the Variables tab and are added in the app settings.
