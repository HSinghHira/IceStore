---
site: https://community.zimaspace.com/t/dashboard-icons-and-iconshelf-docker-app-vibecoded/9728
source: https://github.com/billyj80/icon-shelf
keywords: [icons, dashboard icons, icon library, homelab]
screenshots: [Icon library, Share link and SVG editor, Drag and drop into a collection, Share link as a ZimaOS tile icon]
services:
  - { name: Web App, path: /, icon: monitor }
variables:
  - name: ICON_SHELF_RESCAN_SECONDS
    group: Library
    default: "300"
    description: >-
      How often, in seconds, the whole icons folder is read again to catch
      files you changed by hand. Minimum 30; 0 turns it off. Uploads,
      moves and deletes in Icon Shelf show up straight away anyway.
---

# Icon Shelf

Icon Shelf is a web library for your icons. Keep the SVG and PNG icons for your ZimaOS dashboard tiles in one place, find them fast and copy or share them. Icons stay as plain files in a folder; there is no database. It was made by billyj80 for the ZimaOS community.

## Features

- SVG, PNG, JPEG, WebP, JPEG XL, ICO and EPS files
- Folders become collections, with format and collection filters
- Favorites, recents, search and keyboard shortcuts (`/` search, `G` grid, `L` list)
- Multi-select, move and drag and drop
- Public share links for single icons, to paste as a tile icon URL
- Password sign-in with optional two-factor (2FA)
- Backup and restore of settings and share links

## How to use

1. Open Icon Shelf and sign in as `admin`. The password is in the app log under **CREDENTIALS**.
2. Upload icons, or copy them into `/DATA/AppData/icon-shelf/icons` with the Files app. Each folder there is a collection; files right in `icons/` show under **Unsorted**.
3. Click **Share** on an icon and use its link as the icon URL of a dashboard tile.

## Before you install

Icon Shelf won't start without a password of at least 12 characters, so IceStore makes one for each install. It is printed in the app log under CREDENTIALS and kept in the icons folder as `.icon-shelf-icestore-password`. To use your own, set `ICON_SHELF_PASSWORD` (12+ characters) in the app settings; a shorter one is ignored. `ICON_SHELF_USERNAME` changes the user name (default `admin`).

**Locked out by 2FA?** Stop the app, delete `.icon-shelf-2fa.json` from the icons folder and start it again; password-only sign-in comes back.

Share links (`/s/<token>/...`) open without signing in, but only for the icon you shared. Settings → Access → **No login on local network** lets home-network devices skip sign-in; leave it off if you forward the port to the internet.

IceStore builds this app from a pinned commit of the author's GitHub repo, because upstream only publishes a moving `latest` image. New versions arrive when IceStore moves that pin.
