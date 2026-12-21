---
source: https://github.com/cshum/imagor-studio
keywords: [image gallery, image editor, photos, gallery, editor]
screenshots: [Gallery, Layered image editor]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: APP_TITLE
    group: Look
    default: "Imagor Studio"
    description: >-
      Name shown in the app.
  - name: APP_URL
    group: Look
    default: ""
    description: >-
      Public address of the app, when you use one.
  - name: JWT_EXPIRATION
    group: Sign-in
    default: "168h"
    description: >-
      How long a sign-in lasts.
  - name: ALLOW_GUEST_MODE
    group: Sign-in
    default: "false"
    description: >-
      true lets people browse without an account.
  - name: FILE_STORAGE_WRITE_PERMISSIONS
    group: Files
    default: "0644"
    description: >-
      Permissions for files it writes.
  - name: VIPS_CACHE_SIZE
    group: Advanced
    default: ""
    description: >-
      Image cache size for the libvips engine.
---

# Imagor Studio

Imagor Studio is a self-hosted image gallery with editing built in. It browses folders with thousands of photos at once, with no indexing, and lets you upload, move and organize them by drag and drop. Its editor crops, resizes, adjusts colors, adds effects and stacks several images as layers, without changing the originals: every edit is a URL processed on the fly by the imagor engine. Save edits as reusable templates.

## Features

- Fast gallery for big folders, no indexing
- Upload, move and organize by drag and drop
- Crop, resize, color and effects editor
- Layers and blend modes
- Reusable templates
- Non-destructive: originals stay untouched

## How to use

1. Open the app and make the administrator account on the setup page.
2. Browse your /DATA/Gallery folders.
3. Open a photo and choose Edit.

## Before you install

Open the app soon after installing: the first visitor makes the administrator account.
