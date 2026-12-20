---
source: https://github.com/ihexxa/quickshare
keywords: [file sharing, files, uploads, share links]
screenshots: [Files, Light and dark themes]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: DEFAULTADMIN
    group: Sign-in
    default: "admin"
    description: >-
      Admin user name, set when the database is first made.
  - name: DEFAULTADMINPWD
    group: Sign-in
    default: "(made for you)"
    description: >-
      Admin password, set when the database is first made.
      Blank means one is made and printed in the log.
  - name: TOKENSECRET
    group: Advanced
    default: "(made for you)"
    description: >-
      Key that signs sign-ins. Blank means one is made and
      kept.
---

# Quickshare

Quickshare is a small file sharing server for your home. Upload files and folders from the browser, resume big uploads that were cut off, and share a folder with a link. Each user gets a home folder and a space limit, and admins can make users and roles. It also searches file names and can be themed with your own background.

## Features

- Upload files and whole folders
- Resumable uploads
- Share folders with a link
- Users with home folders and space limits
- Search by file name
- Themes and custom background

## How to use

1. Open the app and sign in with the user and password from the app log.
2. Upload files or folders to your home folder.
3. Share a folder from its menu.

## Before you install


