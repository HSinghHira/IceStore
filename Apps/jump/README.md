---
site: https://github.com/daledavies/jump
source: https://github.com/daledavies/jump
screenshots: [Start page]
keywords: [jump, start page, dashboard, homepage, links, bookmarks]
variables:
  - name: OWMAPIKEY
    group: Weather
    default: ""
    description: >-
      An OpenWeatherMap API key for the weather.
  - name: LATLONG
    group: Weather
    default: ""
    description: >-
      Your location as latitude,longitude for the weather.
  - name: PASSWORD
    group: Access
    default: ""
    description: >-
      A password for the page. Leave it blank for none.
---

# Jump

Jump is a self-hosted start page. It shows links to your apps with icons, the time, the weather and a search box, on a background picture of your choice, and can read links from Docker labels.

## Features

- Links with icons and tags
- Search box with your own engines
- Clock and weather
- Background pictures or Unsplash
- Links from Docker labels

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8314.
2. Edit sites.json in /DATA/AppData/jump/sites to add your links.
3. Reload the page.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8314 after installing. Add your links in sites.json in /DATA/AppData/jump/sites.
