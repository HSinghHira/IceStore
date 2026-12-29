---
source: https://github.com/misterunknown/ifm
screenshots: [Files, Upload]
keywords: [file manager, files, upload, file explorer, archive, web file manager, File Browser, Tiny File Manager]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: IFM_AUTH
    group: Sign-in
    default: "1"
    description: >-
      Set to 0 to turn sign-in off. Then anyone who can reach the port
      can change your files.
  - name: IFM_AUTH_SOURCE
    group: Sign-in
    default: ""
    description: >-
      Your own sign-in source instead of the made password, like
      inline;user:<bcrypt hash>, file;/config/htpasswd or an ldap; line
      (see the IFM wiki).
  - name: PUID
    group: Server
    default: "0"
    description: >-
      Run IFM as this user id instead of root, so new files belong to
      that user. Only files that user may change can be changed.
  - name: PGID
    group: Server
    default: "0"
    description: >-
      The group id to go with PUID.
  - name: IFM_LANGUAGE
    group: Look
    default: "en"
    description: >-
      Language of the page, like de, fr, es or zh.
  - name: IFM_SHOWHIDDENFILES
    group: Look
    default: "1"
    description: >-
      Set to 0 to hide files whose names start with a dot.
  - name: IFM_SHOWLASTMODIFIED
    group: Look
    default: "0"
    description: >-
      Set to 1 to show when each file was last changed.
  - name: IFM_SHOWOWNER
    group: Look
    default: "1"
    description: >-
      Set to 0 to hide the owner column.
  - name: IFM_SHOWPERMISSIONS
    group: Look
    default: "2"
    description: >-
      0 hides permissions, 1 shows them as numbers, 2 as letters.
  - name: IFM_PAGING
    group: Look
    default: "0"
    description: >-
      Set to 1 to split long folders into pages (see IFM_PAGELENGTH).
  - name: IFM_PAGELENGTH
    group: Look
    default: "50"
    description: >-
      Files per page when IFM_PAGING is 1.
  - name: IFM_UPLOAD
    group: Allowed actions
    default: "1"
    description: >-
      Set to 0 to turn off uploads.
  - name: IFM_REMOTEUPLOAD
    group: Allowed actions
    default: "1"
    description: >-
      Set to 0 to turn off downloads from a web address into a folder.
  - name: IFM_DELETE
    group: Allowed actions
    default: "1"
    description: >-
      Set to 0 so files can't be deleted.
  - name: IFM_EDIT
    group: Allowed actions
    default: "1"
    description: >-
      Set to 0 so files can't be edited in the browser.
  - name: IFM_RENAME
    group: Allowed actions
    default: "1"
    description: >-
      Set to 0 so files can't be renamed.
  - name: IFM_CHMOD
    group: Allowed actions
    default: "1"
    description: >-
      Set to 0 so permissions can't be changed.
  - name: IFM_EXTRACT
    group: Allowed actions
    default: "1"
    description: >-
      Set to 0 so archives can't be unpacked.
---

# IFM

IFM (Improved File Manager) is a light file manager for the web. Browse, upload, edit, move and zip the files on your server from any browser. It is one PHP file with no database. Here it shows your `/DATA` folder and asks for a password made for this install.

## Features

- Upload with drag and drop, and upload from a web address
- Copy, move, rename, delete and change permissions
- Edit text files in the browser
- Make and unpack zip, tar and tar.gz archives
- Download folders as zip
- Search, image preview and many languages

## How to use

1. Open IFM and sign in as `admin` with the password from the app log.
2. Click a folder to open it, or drop files on the page to upload.
3. Right-click a file for more actions.

## Before you install

The sign-in password is made on the first start and shown in the app log, in the box marked CREDENTIALS; set `ADMIN_PASSWORD` to pick your own. IFM runs as root and can change every file in `/DATA`; to show less, point the `/var/www` folder at another host folder in the app settings. More settings are in the Variables tab and are added in the app settings.
