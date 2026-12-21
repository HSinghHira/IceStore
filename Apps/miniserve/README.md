---
source: https://github.com/svenstaro/miniserve
keywords: [file sharing, file server, http, folders, uploads]
screenshots: [Folder listing]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: MINISERVE_ENABLE_ZIP
    group: Downloads
    default: "false"
    description: >-
      Set true to let people download a folder as a zip.
  - name: MINISERVE_QRCODE
    group: Listing
    default: "false"
    description: >-
      Set true to show a QR code for each page.
  - name: MINISERVE_AUTH
    group: Sign-in
    default: ""
    description: >-
      A login like me:mypassword. Not set means no password.
  - name: MINISERVE_ALLOWED_UPLOAD_DIR
    group: Uploads
    default: ""
    description: >-
      Folders where uploads are allowed, like / for everywhere.
      Empty means no uploads.
  - name: MINISERVE_MKDIR_ENABLED
    group: Uploads
    default: "false"
    description: >-
      Set true to let people make folders where uploads are allowed.
  - name: MINISERVE_ALLOWED_RM_DIR
    group: Uploads
    default: ""
    description: >-
      Folders where deleting is allowed.
  - name: MINISERVE_ON_DUPLICATE_FILES
    group: Uploads
    default: "error"
    description: >-
      error, overwrite or rename when an uploaded file already
      exists.
  - name: MINISERVE_ENABLE_TAR_GZ
    group: Downloads
    default: "false"
    description: >-
      Set true to allow folder downloads as tar.gz.
  - name: MINISERVE_ENABLE_WEBDAV
    group: Downloads
    default: "false"
    description: >-
      Set true to serve the folder over WebDAV (read only).
  - name: MINISERVE_HIDDEN
    group: Listing
    default: "false"
    description: >-
      Set true to show hidden files.
  - name: MINISERVE_DIRS_FIRST
    group: Listing
    default: "false"
    description: >-
      Set true to list folders before files.
  - name: MINISERVE_TITLE
    group: Listing
    default: ""
    description: >-
      The page title.
  - name: MINISERVE_README
    group: Listing
    default: "false"
    description: >-
      Set true to show a folder's README.md under the list.
  - name: MINISERVE_COLOR_SCHEME
    group: Listing
    default: "squirrel"
    description: >-
      squirrel, archlinux, zenburn or monokai.
  - name: MINISERVE_COLOR_SCHEME_DARK
    group: Listing
    default: "archlinux"
    description: >-
      The theme in dark mode.
---

# miniserve

miniserve shows a folder on your ZimaOS as a simple web page. Open it from any browser to download files or whole folders as a zip, scan a QR code to get a file on your phone, and, if you turn it on, upload files and make folders.

## Features

- Clean file listing with sorting and a dark theme
- Download folders as zip or tar.gz
- QR codes for quick downloads to a phone
- Optional uploads, new folders and a password
- WebDAV for file managers (optional)

## How to use

1. Put files in /DATA/AppData/miniserve/share with the Files app.
2. Open miniserve to see and download them.
3. To allow uploads, set MINISERVE_ALLOWED_UPLOAD_DIR to / and a password in MINISERVE_AUTH.

## Before you install

miniserve shares /DATA/AppData/miniserve/share with no password at first, and only for downloading. Set MINISERVE_AUTH (like me:mypassword) before you share anything private.

Uploads stay off until you set MINISERVE_ALLOWED_UPLOAD_DIR.
