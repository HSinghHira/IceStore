---
site: https://filerise.net
source: https://github.com/error311/FileRise
keywords: [file manager, file sharing, webdav, files, permissions]
screenshots: [Files, Gallery view]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SCAN_ON_START
    group: Start-up
    default: "true"
    description: >-
      Look through the uploads folder on every start, so files added
      outside FileRise show up.
  - name: CHOWN_ON_START
    group: Start-up
    default: "true"
    description: >-
      Fix the owner of every uploaded file on every start. Set false on a
      big library once the owners are right, to start faster.
  - name: FR_PUBLISHED_URL
    group: Address
    default: ""
    description: >-
      The address people use when FileRise is behind a reverse proxy, like
      https://files.example.com. Used for share links.
  - name: FR_BASE_PATH
    group: Address
    default: ""
    description: >-
      A sub path like /files, when your proxy removes it before passing
      requests on.
  - name: FR_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      Proxy addresses to trust, comma separated, like 172.17.0.1.
  - name: FR_IP_HEADER
    group: Address
    default: ""
    description: >-
      The header your trusted proxy puts the visitor's address in, like
      X-Forwarded-For.
  - name: SHARE_URL
    group: Address
    default: ""
    description: >-
      Older way to set the share link address. FR_PUBLISHED_URL is better.
  - name: DATE_TIME_FORMAT
    group: Display
    default: "m/d/y  h:iA"
    description: >-
      How dates are shown, in PHP date format.
  - name: FR_WEBDAV_MAX_UPLOAD_BYTES
    group: WebDAV
    default: "0"
    description: >-
      Biggest WebDAV upload in bytes. 0 means no limit.
  - name: PERSISTENT_TOKENS_KEY
    group: Security
    default: ""
    description: >-
      Key that encrypts saved secrets. Leave blank: FileRise makes one on
      first start and keeps it in the metadata folder. Never change it later.
  - name: FR_ENCRYPTION_MASTER_KEY
    group: Security
    default: ""
    description: >-
      32-byte key (hex or base64:...) for encrypted folders. Leave blank to
      let FileRise make one.
  - name: VIRUS_SCAN_ENABLED
    group: Virus scan
    default: "false"
    description: >-
      Set true to scan uploads with ClamAV.
  - name: VIRUS_SCAN_CMD
    group: Virus scan
    default: "clamscan"
    description: >-
      The scanner command to run.
  - name: VIRUS_SCAN_EXCLUDE_DIRS
    group: Virus scan
    default: ""
    description: >-
      Folders to skip when scanning, comma separated.
  - name: CLAMAV_AUTO_UPDATE
    group: Virus scan
    default: "true"
    description: >-
      Download new virus signatures on every start. Set false to start
      faster when scanning is off.
  - name: LOG_STREAM
    group: Logs
    default: "error"
    description: >-
      Which web server log to show in the app log: error, access, both or
      none.
---

# FileRise

FileRise is a web file manager. Upload, preview, edit, tag and share files from your browser, give each user their own folders and rights, and reach the same files over WebDAV.

## Features

- Drag and drop uploads that resume after a drop
- Previews for images, video, audio and PDFs, and a text editor
- Share links for files and folders, with passwords and expiry
- Users, folder rights, 2FA and OIDC sign-in
- WebDAV, tags, search, trash and zip downloads

## How to use

1. Open FileRise right away and make the admin account.
2. Upload files or make folders.
3. Add users under Admin, Users, and give them folders under Folder Access.

## Before you install

FileRise has no default login: the first visit to http://[ZIMAOS-IP-ADDRESS]:7013 asks you to make the admin account, so do that right after installing. Files live in the app's own uploads folder; FileRise expects only itself to write there, so don't share that folder out over SMB. It makes its own encryption key on first start and keeps it in the metadata folder: back up uploads, users and metadata together. Set SECURE to true only when you reach it over https through a reverse proxy. Sign-in providers (OIDC), WebDAV and ONLYOFFICE are set up in the Admin panel; the rest of the settings are listed under Variables.
