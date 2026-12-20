---
site: https://github.com/RouHim/this-week-in-past
source: https://github.com/RouHim/this-week-in-past
keywords: [photos, slideshow, memories, photo frame, on this day]
screenshots: [Slideshow]
variables:
  - name: REFRESH_INTERVAL
    group: Slideshow
    default: "360"
    description: >-
      Minutes before the page reloads and picks a new set of photos.
  - name: RANDOM_SLIDESHOW
    group: Slideshow
    default: "false"
    description: >-
      Set to true to show random photos instead of this week in past years.
  - name: SHOW_HIDE_BUTTON
    group: Slideshow
    default: "false"
    description: >-
      Set to true to show a button that hides a photo for good.
  - name: PRELOAD_IMAGES
    group: Slideshow
    default: "false"
    description: >-
      Set to true to load the next photo early, for slow screens.
  - name: DATE_FORMAT
    group: Slideshow
    default: "%d.%m.%Y"
    description: >-
      How the date is shown, like %m/%d/%Y for US style.
  - name: HOME_COUNTRY
    group: Slideshow
    default: ""
    description: >-
      Your country code, like US or DE, so places at home show without the
      country name.
  - name: IGNORE_FOLDER_MARKER_FILES
    group: Photos
    default: ".ignore"
    description: >-
      Folders holding a file with one of these names are skipped. Separate names with commas.
  - name: IGNORE_FOLDER_REGEX
    group: Photos
    default: ""
    description: >-
      Folders whose names match this pattern are skipped.
  - name: RESOURCE_PATHS
    group: Photos
    default: "/resources"
    description: >-
      Photo folders inside the container, separated by commas, if you add more
      folders in the app settings.
  - name: WEATHER_ENABLED
    group: Weather
    default: "false"
    description: >-
      Set to true to show the weather on the slideshow.
  - name: OPEN_WEATHER_MAP_API_KEY
    group: Weather
    default: ""
    description: >-
      Your OpenWeatherMap API key.
  - name: WEATHER_LOCATION
    group: Weather
    default: "Berlin"
    description: >-
      The city for the weather.
  - name: WEATHER_LANGUAGE
    group: Weather
    default: "en"
    description: >-
      Two-letter language code for the weather text.
  - name: WEATHER_UNIT
    group: Weather
    default: "metric"
    description: >-
      metric or imperial.
  - name: HOME_ASSISTANT_BASE_URL
    group: Weather
    default: ""
    description: >-
      Your Home Assistant address, like http://192.168.1.20:8123, to read the
      temperature from it instead.
  - name: HOME_ASSISTANT_ENTITY_ID
    group: Weather
    default: ""
    description: >-
      The Home Assistant sensor to show, like sensor.outside_temperature.
  - name: HOME_ASSISTANT_API_TOKEN
    group: Weather
    default: ""
    description: >-
      A Home Assistant long-lived access token.
---

# This Week in Past

This Week in Past looks through your photo folders and shows a slideshow of the pictures you took in this calendar week in earlier years, like the memories feature of Google Photos. It is made for a tablet or an old screen on the wall.

## Features

- Photos from this week in past years, or random ones when there are none
- The date and the place each photo was taken, with no online service
- Optional weather from OpenWeatherMap or Home Assistant
- Tap left, middle or right to go back, pause or skip
- An optional hide button for photos you don't want to see again

## How to use

1. Put your photos in `/DATA/Gallery` (or point the app at your photo folder).
2. Open the app. The slideshow starts by itself.
3. Open it full screen on a tablet or spare screen.

## Before you install

The app reads your photos from `/DATA/Gallery`, read only. If they are somewhere else, change the `/resources` folder in the app settings. It reads every photo's date and place on each start, which takes from a few seconds to a few minutes for a big library. Open `http://[ZIMAOS-IP-ADDRESS]:7319` for the slideshow; there is no sign-in, so anyone on your network can see the photos. Several settings can also go in the address, like `http://[ZIMAOS-IP-ADDRESS]:7319/?SLIDESHOW_INTERVAL=10`. Weather, the date format and folder rules are in the Variables tab and are added in the app settings. HEIC photos are not shown.
