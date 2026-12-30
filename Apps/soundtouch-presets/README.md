---
site: https://github.com/AustrianApps/soundtouch-presets
source: https://github.com/AustrianApps/soundtouch-presets
screenshots: [Presets, Station picker]
keywords: [Bose, SoundTouch, internet radio, presets, speaker, radio stations, smart speaker]
variables:
  - name: SPEAKER_HOST
    group: Speakers
    default: ""
    description: >-
      Speaker IP addresses separated by commas if they are not
      found by themselves.
  - name: PUBLIC_URL
    group: Network
    default: ""
    description: >-
      The plain http address the speaker uses to reach this app
      such as http://192.168.1.10:8614
  - name: COUNTRY
    group: Stations
    default: ""
    description: >-
      Two-letter country code for the station picker start page.
---

# SoundTouch Presets

Bose has shut down the cloud behind its SoundTouch speakers, so the six preset buttons stopped playing radio stations. SoundTouch Presets brings them back without the Bose cloud. It finds your speakers on your home network, lets you pick a station for each button from thousands of internet radio stations, and the buttons work again.

## Features

- Finds SoundTouch speakers on your network by itself
- Six preset buttons, each with a station you choose
- Station search by name, genre and country
- Your own stream address for any preset
- Several speakers, switched from the menu
- A QR code to open the page on your phone

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8614 in your browser by the IP address, not a name.
2. Pick your speaker and choose Connect speaker.
3. Hold a preset and pick a radio station for it.
4. Press the preset button on the speaker to play it.

## Before you install

Always open the page by your ZimaOS IP address. The speaker uses that address to reach this app. The page has no login, so keep it inside your home network. More settings are in the Variables tab; add them in the app settings.
