---
site: https://docs.safebucket.io
source: https://github.com/safebucket/safebucket
screenshots: [Bucket file list]
keywords: [file sharing, share links, team files, upload, reverse share, s3, Dropbox, WeTransfer, Google Drive]
services:
  - { name: Safebucket, path: /, icon: globe }
variables:
  - name: APP__MAX_UPLOAD_SIZE
    group: Files
    default: "53687091200"
    description: >-
      Largest file people can upload, in bytes. The default is 50 GB.
  - name: APP__TRASH_RETENTION_DAYS
    group: Files
    default: "7"
    description: >-
      Days deleted files stay in the trash (1 to 365).
  - name: APP__MAX_FILE_VERSIONS
    group: Files
    default: "5"
    description: >-
      Old versions kept for each file (1 to 100).
  - name: APP__ALLOW_CUSTOM_SHARE_IDS
    group: Files
    default: "true"
    description: >-
      Set to false so share links always get a random name.
  - name: APP__ACCESS_TOKEN_EXPIRY
    group: Sign-in
    default: "60"
    description: >-
      Minutes a sign-in token is valid before it is renewed (1 to 1440).
  - name: APP__REFRESH_TOKEN_EXPIRY
    group: Sign-in
    default: "600"
    description: >-
      Minutes someone stays signed in without using the app (1 to 720).
  - name: APP__COOKIE_SECURE_FORCE
    group: Sign-in
    default: "false"
    description: >-
      Set to true behind an https reverse proxy so sign-in cookies are always secure.
  - name: NOTIFIER__TYPE
    group: Email (SMTP)
    default: "filesystem"
    description: >-
      Set to smtp to send invites and share emails. The default writes them to
      /data/app/notifications instead.
  - name: NOTIFIER__SMTP__HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server, like smtp.example.com.
  - name: NOTIFIER__SMTP__PORT
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server port, like 587.
  - name: NOTIFIER__SMTP__USERNAME
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server user name.
  - name: NOTIFIER__SMTP__PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server password.
  - name: NOTIFIER__SMTP__SENDER
    group: Email (SMTP)
    default: ""
    description: >-
      Sender address, like safebucket@example.com.
  - name: NOTIFIER__SMTP__TLS_MODE
    group: Email (SMTP)
    default: "starttls"
    description: >-
      starttls, ssl or none.
  - name: APP__LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info, warn or error.
---

# Safebucket

Safebucket is file sharing for teams on your own hardware. Put files in buckets, invite people with roles, and share single files or folders with public links that can have a password, an expiry date and a download limit. This all-in-one image has Silo S3 storage and SQLite inside.

## Features

- Buckets with members and roles (owner, contributor, viewer)
- Public share links with password, expiry, view and download limits
- Reverse shares: let someone upload files to you
- File versions, comments, trash with retention and activity logs
- Two-factor sign-in (TOTP) and an admin dashboard

## How to use

1. Set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7526` with your ZimaOS IP before you install.
2. Open Safebucket and sign in with `APP__ADMIN_EMAIL` and the password from the CREDENTIALS box in the logs.
3. Create a bucket, upload files and invite people or share links.

## Before you install

**You must set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7526`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7526`, or use your own https address behind a reverse proxy. Safebucket only accepts sign-ins and file transfers at exactly that address. Set `APP__ADMIN_EMAIL` to your email; leave `APP__ADMIN_PASSWORD` empty and a random one is made and shown in the app's logs, in the box marked CREDENTIALS. Safebucket sets the admin to that email and password on every start, so change the password in the app settings, not in Safebucket. The first start takes about a minute. More settings are in the Variables tab and are added in the app settings.
