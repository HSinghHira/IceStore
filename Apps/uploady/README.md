---
source: https://github.com/farisc0de/Uploady
screenshots: [Upload page, My files, Download page, Admin dashboard]
keywords: [file sharing, file upload, share link, file hosting, transfer, WeTransfer, Dropbox Transfer, Send]
services:
  - { name: Web page, path: /, icon: globe }
  - { name: Admin panel, path: /admin, icon: server }
variables:
  - name: UPLOADY_SITE_URL
    group: Server
    default: "auto"
    description: >-
      The address of your site. auto follows the address in the browser; set a fixed one, like https://files.example.com, behind a reverse proxy.
  - name: UPLOADY_MAX_SIZE
    group: Uploads
    default: "1 GB"
    description: >-
      The upload limit shown to guests. The real limits per role are in the admin panel.
  - name: UPLOADY_HASH_FILENAMES
    group: Uploads
    default: "true"
    description: >-
      Set to false to keep the original file names in direct links.
  - name: UPLOADY_UPLOAD_FOLDER
    group: Uploads
    default: "uploads"
    description: >-
      The folder for uploaded files. Leave it, or uploads land outside the data folder.
  - name: UPLOADY_CLAMAV_SOCKET
    group: Uploads
    default: "/var/run/clamav/clamd.sock"
    description: >-
      Address of a ClamAV server to scan uploads, like tcp://192.168.1.20:3310.
---

# Uploady

Uploady is a file sharing site you host yourself. Upload a file, copy its link and send it to anyone. Links can expire after some days or downloads and can have a password; images, videos and music get a preview on the download page. People can make accounts to see and manage their files, and the admin panel sets roles, storage limits, pages and languages. MariaDB is inside the app.

## Features

- Share files with a link, a QR code and a SHA-256 check
- Links that expire after days or downloads, with an optional password
- Previews for images, video and music
- Accounts with roles, storage limits and two-factor sign-in
- Admin panel with stats, reports, pages and languages
- Custom logo, colors, CSS and JavaScript

## How to use

1. Open Uploady from your dashboard. The installer opens on the first visit.
2. Choose your admin user name, email and password.
3. Sign in and upload your first file, then copy its link.

## Before you install

Uploady starts with its installer: open the app right after you install it and choose your admin user name, email and password. The site follows the address in your browser, so it works from any device on your network. MariaDB runs inside the app; the database and every uploaded file are in the data folder. Size limits per role are set in the admin panel at `/admin`. The image is amd64 only.
