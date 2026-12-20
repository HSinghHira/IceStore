---
source: https://github.com/LycheeOrg/Lychee
keywords: [photos, photo gallery, albums, gallery, Flickr, Google Photos]
screenshots: [Album view]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: LYCHEE_ADMIN_USER
    group: Sign-in
    default: "admin"
    description: >-
      Name of the admin made on the first start.
  - name: LYCHEE_ADMIN_PASSWORD
    group: Sign-in
    default: "(made for you)"
    description: >-
      Password for that admin. Only used on the very first
      start. Blank means one is made and printed in the log.
  - name: APP_NAME
    group: Look
    default: "Lychee"
    description: >-
      Name shown in the browser tab.
  - name: APP_FORCE_HTTPS
    group: Network
    default: "false"
    description: >-
      true when Lychee is behind an HTTPS reverse proxy.
  - name: APP_KEY
    group: Advanced
    default: "(made for you)"
    description: >-
      Encryption key (base64:...). Blank means one is made and
      kept. Never change it later.
---

# Lychee

Lychee is a free photo-management tool for your own server. Upload photos, sort them into albums and tags, see their EXIF data and location on a map, and share single photos or whole albums with a link or with other users. It has a clean, fast gallery, full-screen slideshows, smart albums, watermarks and several gallery layouts.

## Features

- Albums, sub-albums, tags and smart albums
- Share albums by link, password or user
- EXIF data and map view
- Several gallery layouts and slideshows
- Import from a folder or URL
- Several users with their own rights

## How to use

1. Open the app and sign in as admin with the password from the app log.
2. Upload photos with the + button.
3. Share an album from its menu.

## Before you install


