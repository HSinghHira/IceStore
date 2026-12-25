---
site: https://open-meteo.com
source: https://github.com/open-meteo/open-meteo
keywords: [weather, forecast, API, weather API, Home Assistant, OpenWeatherMap]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: LOG_LEVEL
    group: Server
    default: "info"
    description: >-
      How much is written to the log.
---

# Open-Meteo

Open-Meteo is the free, open source weather API behind open-meteo.com. Run it on your ZimaOS and your apps, scripts and smart home can ask for forecasts without an account, an API key or a rate limit. Weather data is fetched on demand from Open-Meteo's open data on AWS and kept in a local cache.

## Features

- The same API as open-meteo.com, no API key
- Forecasts from many weather models (ECMWF, ICON, GFS and more)
- Hourly and daily forecasts for any place on Earth
- Fetches only the data you ask for, with a local cache
- Works with Home Assistant and any app that supports Open-Meteo

## How to use

1. Open the app; it shows a sample forecast for Berlin as JSON.
2. Change latitude and longitude in the address to your own place.
3. Point your app or smart home at your ZimaOS address with port 7805 instead of api.open-meteo.com.

## Before you install

There is no web page: Open-Meteo is a weather API. Opening the app shows a sample forecast as JSON. The data comes from Open-Meteo's open data on AWS, so ZimaOS needs internet access. Weather data is CC-BY-4.0: mention Open-Meteo where you show it.
