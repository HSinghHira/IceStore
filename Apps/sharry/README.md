---
site: https://eikek.github.io/sharry/
source: https://github.com/eikek/sharry
screenshots: [Create a share, Share link, Share files]
keywords: [file sharing, file transfer, upload, share links, large files, WeTransfer, Dropbox Transfer, Firefox Send]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: SHARRY_ADMIN_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Password of the admin account. Leave it out to use the one made on the first start.
  - name: SHARRY_SIGNUP_MODE
    group: Sign-in
    default: "invite"
    description: >-
      open lets anyone make an account, invite needs an invite key, closed turns sign-up off.
  - name: SHARRY_MAX_SIZE
    group: Uploads
    default: "1.5G"
    description: >-
      Largest size of one share, like 500M or 10G.
  - name: SHARRY_DEFAULT_VALIDITY
    group: Uploads
    default: "7 days"
    description: >-
      How long a new share stays available.
---

# Sharry

Sharry lets you share files with a link that can expire or need a password, and make alias pages where other people can upload files to you without an account. Uploads are resumable, so big files work too.

## Features

- Share files with a link, a password and an expiry date
- Alias pages so others can send you files
- Resumable uploads for big files
- Invite-only sign-up and an admin account
- Notifications by email when someone uploads

## How to use

1. Open Sharry from your dashboard.
2. Sign in as admin with the password from the app's logs.
3. Upload files and share the link, or make an alias page for others to upload to.

## Before you install

Change `localhost` in `PUBLIC_URL` to your ZimaOS IP so share links work on other devices. Sign in as **admin** with the password from the CREDENTIALS box in the app's logs. Sign-up needs an invite key, which the admin makes with the invite password from the same box.
