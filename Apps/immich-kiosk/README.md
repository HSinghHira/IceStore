---
source: https://github.com/damongolding/immich-kiosk
keywords: [slideshow, photo frame, immich, photos, digital frame]
screenshots: [Slideshow with clock, Split view with weather]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: KIOSK_IMMICH_EXTERNAL_URL
    group: Immich
    default: ""
    description: >-
      Immich address used for links and QR codes.
  - name: KIOSK_ALBUMS
    group: Photos
    default: ""
    description: >-
      Album IDs to show, comma separated (empty: random from
      the whole library).
  - name: KIOSK_PEOPLE
    group: Photos
    default: ""
    description: >-
      Person IDs to show.
  - name: KIOSK_TAGS
    group: Photos
    default: ""
    description: >-
      Tags to show.
  - name: KIOSK_MEMORIES
    group: Photos
    default: "false"
    description: >-
      true shows Immich memories.
  - name: KIOSK_DURATION
    group: Slideshow
    default: "60"
    description: >-
      Seconds each photo stays.
  - name: KIOSK_LAYOUT
    group: Slideshow
    default: "single"
    description: >-
      single, splitview, splitview-landscape or portrait.
  - name: KIOSK_TRANSITION
    group: Slideshow
    default: ""
    description: >-
      fade, cross-fade or kenburns.
  - name: KIOSK_SHOW_DATE
    group: Display
    default: "false"
    description: >-
      true shows the date.
  - name: KIOSK_TIME_FORMAT
    group: Display
    default: "24"
    description: >-
      12 or 24.
  - name: KIOSK_SHOW_IMAGE_LOCATION
    group: Display
    default: "false"
    description: >-
      true shows where the photo was taken.
  - name: KIOSK_HIDE_CURSOR
    group: Display
    default: "false"
    description: >-
      true hides the mouse pointer.
  - name: KIOSK_PASSWORD
    group: Security
    default: ""
    description: >-
      A password the page must be opened with (?password=...).
  - name: LANG
    group: Display
    default: "en_GB"
    description: >-
      Language and region for dates.
---

# Immich Kiosk

Immich Kiosk turns any browser into a photo frame for your Immich library. Open its page on a tablet, an old laptop, a smart TV or a Raspberry Pi screen and it shows your photos full-screen, with a clock, date, weather and where each photo was taken. Choose albums, people, dates, tags or memories, and pick layouts like split view and transitions like fade and Ken Burns.

## Features

- Full-screen slideshow from Immich albums, people, tags or dates
- Clock, date and weather
- Split and portrait layouts, blurred backgrounds
- Fade, cross-fade and Ken Burns transitions
- Memories (on this day)
- Settings by URL, so each screen can show something different

## How to use

1. Make an API key in Immich.
2. Set KIOSK_IMMICH_URL and KIOSK_IMMICH_API_KEY.
3. Open the app on the screen you want as a photo frame.

## Before you install

Immich Kiosk needs an Immich server and an API key from it. Set both before you install.
