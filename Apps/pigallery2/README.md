---
name: PiGallery 2
site: https://bpatrik.github.io/pigallery2/
source: https://github.com/bpatrik/pigallery2
keywords: [photos, photo gallery, gallery, folders, albums]
screenshots: [Gallery]
---

# PiGallery 2

PiGallery 2 is a quick, read-only photo gallery for the folders you already have. Point it at your photos and browse them by folder, date, place or person, with no importing and nothing changed on disk.

## Features

- Browses your folder structure as it is, read only
- Fast search by name, date, place, keyword and person
- Map view from GPS data, and photo and video playback
- Albums, saved searches and share links
- Users with roles, and runs well on a Raspberry Pi
- Faces and keywords read from your photos' metadata

## How to use

1. Copy photos into `/DATA/Gallery`, or change the photo folder in the volume settings.
2. Sign in with `admin` / `admin` and change the password at once.
3. Browse your folders; the index fills in as you go.

## Before you install

Photos are read, never changed, from `/DATA/Gallery`; point that volume at your own photo folder before you install if they live elsewhere. The app starts with its well-known login, `admin` / `admin`, made on the first start; sign in at `http://[ZIMAOS-IP-ADDRESS]:7303` and change the password under Settings > Users right away. Every other setting (indexing, thumbnails, map, sharing) is on the Settings page and saved in `/DATA/AppData/pigallery2/config/config.json`. The app is ready about 20 seconds after it starts; big libraries take a while to index.
