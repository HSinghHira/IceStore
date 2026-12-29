---
site: https://immichframe.online/
source: https://github.com/immichframe/ImmichFrame
screenshots: [Photo frame, Clock]
keywords: [immichframe, immich, photo frame, slideshow, digital frame, photos]
variables:
  - name: Albums
    group: Photos
    default: ""
    description: >-
      Album ids to show, comma separated.
  - name: People
    group: Photos
    default: ""
    description: >-
      Person ids to show, comma separated.
  - name: ShowMemories
    group: Photos
    default: "false"
    description: >-
      Show On this day memories.
  - name: Interval
    group: Display
    default: "45"
    description: >-
      Seconds per photo.
  - name: WeatherApiKey
    group: Display
    default: ""
    description: >-
      An OpenWeatherMap key for the weather.
  - name: AuthenticationSecret
    group: Login
    default: ""
    description: >-
      A secret the page must send, to keep others out.
---

# ImmichFrame

ImmichFrame turns a screen into a digital photo frame for your Immich library. Open its page on a tablet or old screen and it shows your photos as a slideshow with the time, weather and photo details.

## Features

- Slideshow of your Immich photos
- Albums, people and memories
- Clock, date and weather
- Photo details and location
- Apps for Android, Frame TV and more

## How to use

1. Set ImmichServerUrl and ApiKey in the app settings.
2. Open http://[ZIMAOS-IP-ADDRESS]:8206 on the screen you use as a frame.
3. Pick albums or people in the settings.

## Before you install

Before you install, set ImmichServerUrl to your Immich address, like http://192.168.1.20:2283, and ApiKey to an Immich API key. Open http://[ZIMAOS-IP-ADDRESS]:8206 on your frame screen.
