---
site: https://www.filestash.app
source: https://github.com/mickael-kerjean/filestash
keywords: [file manager, s3, sftp, webdav, ftp, cloud storage, Dropbox]
screenshots: [Files and photo viewer, Admin page]
services:
  - { name: Files, path: /, icon: globe }
  - { name: Admin page, path: /admin, icon: server }
variables:
  - name: ADMIN_PASSWORD
    group: Admin
    default: ""
    description: >-
      Set the admin password from the app settings instead of the first page. It must be a bcrypt hash of the password, not the password itself.
  - name: LOCAL_BACKEND_SECRET
    group: Admin
    default: ""
    description: >-
      A separate password for the Local storage type, so people can open your ZimaOS files without the admin password.
  - name: OFFICE_URL
    group: Office
    default: ""
    description: >-
      The address of your Collabora Online server, like http://192.168.1.20:9980, to edit Office documents in the browser.
  - name: OFFICE_FILESTASH_URL
    group: Office
    default: ""
    description: >-
      The address Collabora uses to reach Filestash, like http://192.168.1.20:7267.
  - name: OFFICE_REWRITE_URL
    group: Office
    default: ""
    description: >-
      The address your browser uses to reach Collabora, when it is not the same as OFFICE_URL.
  - name: ONLYOFFICE_URL
    group: Office
    default: ""
    description: >-
      The address of your OnlyOffice Docs server, to edit Office documents with OnlyOffice instead.
  - name: GDRIVE_CLIENT_ID
    group: Cloud storage
    default: ""
    description: >-
      Your Google OAuth client ID, to connect to Google Drive.
  - name: GDRIVE_CLIENT_SECRET
    group: Cloud storage
    default: ""
    description: >-
      Your Google OAuth client secret, to connect to Google Drive.
  - name: DROPBOX_CLIENT_ID
    group: Cloud storage
    default: ""
    description: >-
      Your Dropbox app key, to connect to Dropbox.
---

# Filestash

Filestash is a web file manager that opens almost any storage in one place: your disks, S3 buckets, SFTP and FTP servers, WebDAV, Samba shares, Git repos, Dropbox and Google Drive. Browse, upload, preview and share files from any browser.

## Features

- Connect to S3, SFTP, FTP, WebDAV, Samba, NFS, Git, LDAP, Dropbox, Google Drive and more
- Photo and video previews, with video streaming in the browser
- Open PDFs, Office documents and code in the browser
- Share links with passwords and expiry dates
- Sign-in with LDAP, SAML, OpenID, htpasswd or a password
- Admin page to pick which storage types people can use

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:7267` and pick your admin password on the first page.
2. On the admin page, choose which storage types to show on the login page.
3. Go back to `http://[ZIMAOS-IP-ADDRESS]:7267` and connect to a storage. For your own files, pick Local, type the admin password and a path like `/DATA`.

## Before you install

Nothing needs to be set first. Open `http://[ZIMAOS-IP-ADDRESS]:7267` right after the install and pick the admin password, because the first person to open the page sets it. Filestash makes its own encryption key and keeps it, with the rest of its settings, in `/DATA/AppData/filestash/state/config.json`. The app sees all of `/DATA` for the Local storage type and runs as root so it can change those files; to share less, point the `/DATA` folder at a smaller one. Office editing and Google Drive or Dropbox need the extra settings in the Variables tab, added in the app settings. The app is ready a few seconds after it starts.
