---
site: https://filegator.io
source: https://github.com/filegator/filegator
screenshots: [Files, Read only view]
keywords: [file manager, files, file sharing, users, ftp]
variables:
  - name: FILEGATOR_ADMIN_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Sets the admin account's password on the next start, instead of admin123. Remove it again once you have signed in.
---

# FileGator

FileGator is a light web file manager. Browse, upload, download, move and zip files in your browser, and give each person their own account and home folder with the rights you choose.

## Features

- Upload by drag and drop, with big files sent in pieces
- Copy, move, rename, delete, zip and unzip
- Preview images and play audio and video
- Users with their own home folder and permissions
- Guest access, if you want it
- One small program, no database

## How to use

1. Sign in with `admin` / `admin123` and change the password at once.
2. Add a user for each person under Users and pick their home folder.
3. Browse, upload and share files from any browser.

## Before you install

FileGator starts with its well-known login, `admin` / `admin123`, and shows your whole `/DATA` folder, so change the password right after installing (Users > edit admin), or add `FILEGATOR_ADMIN_PASSWORD` in the app settings before the first start. To share less, point the `/data/repository` volume at a smaller folder before you install. Accounts and settings are kept in `/DATA/AppData/filegator/private`; back it up. The app is ready a few seconds after it starts.
