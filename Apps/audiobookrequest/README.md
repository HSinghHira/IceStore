---
site: https://markbeep.github.io/AudioBookRequest/
source: https://github.com/markbeep/AudioBookRequest
screenshots: [Search]
keywords: [audiobookrequest, audiobooks, requests, audible, prowlarr, overseerr, audiobookshelf]
variables:
  - name: ABR_APP__BASE_URL
    group: Server
    default: ""
    description: >-
      A path to serve under, like /abr, behind a reverse proxy.
  - name: ABR_APP__DEFAULT_REGION
    group: Server
    default: "us"
    description: >-
      Audible region for searches, like uk, de or au.
---

# AudioBookRequest

AudioBookRequest is a request and wish-list page for audiobooks, like Overseerr for Plex. Users search Audible's catalogue and ask for books, and admins approve them and send them to Prowlarr, Chaptarr or a download client.

## Features

- Search Audible's catalogue
- Users ask for audiobooks
- Admins approve requests
- Downloads through Prowlarr or Chaptarr
- Notifications

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8200.
2. Create the admin account on the first page.
3. Set up Prowlarr in the settings and start taking requests.

## Before you install

Start the installation. It is ready in a few seconds. The first page asks you to make the admin account, so open it soon after installing.
