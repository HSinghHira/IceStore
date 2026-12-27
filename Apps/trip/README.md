---
site: https://itskovacs.github.io/trip/
source: https://github.com/itskovacs/trip
screenshots: [Map, Trip plan, Places, Trips]
keywords: [travel, trip planner, map, places, itinerary, points of interest, Wanderlog, Google My Maps]
variables:
  - name: REGISTER_ENABLE
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false so nobody can make a new account.
  - name: BOOTSTRAP_ADMIN_USERNAME
    group: Sign-up and accounts
    default: ""
    description: >-
      Make this existing user an admin on the next start.
  - name: OIDC_DISCOVERY_URL
    group: Sign in with OIDC
    default: ""
    description: >-
      Your OIDC provider's discovery address, ending in /.well-
      known/openid-configuration.
  - name: OIDC_CLIENT_ID
    group: Sign in with OIDC
    default: ""
    description: >-
      The client ID from your OIDC provider.
  - name: OIDC_CLIENT_SECRET
    group: Sign in with OIDC
    default: ""
    description: >-
      The client secret from your OIDC provider.
  - name: OIDC_REDIRECT_URI
    group: Sign in with OIDC
    default: ""
    description: >-
      The callback address you registered with your provider.
  - name: DEFAULT_CURRENCY
    group: Features
    default: "€"
    description: >-
      The money sign used for new trips.
  - name: DEFAULT_TILE
    group: Features
    default: "https://tile.openstreetmap.org/{z}/{x}/{y}.png"
    description: >-
      The map tile server.
  - name: DEFAULT_MAP_LAT
    group: Features
    default: "48.107"
    description: >-
      Where the map opens: latitude.
  - name: DEFAULT_MAP_LNG
    group: Features
    default: "-2.988"
    description: >-
      Where the map opens: longitude.
---

# TRIP

TRIP is a map tracker and trip planner. Save the places you want to visit on a map with categories and pictures, then plan trips day by day with times, costs, checklists and attachments, and share them with your travel friends.

## Features

- Map of your places with categories, filters and pictures
- Day-by-day trip plans with times, prices and routes
- Checklists, attachments and notes per trip
- Share trips with other users and plan together
- Import places from Google Maps lists and KML files
- Optional sign-in with OIDC

## How to use

1. Open TRIP from the your dashboard.
2. Register right away. The first account becomes the admin.
3. Add places on the map, then make your first trip and plan its days.

## Before you install

There is no default login. Register as soon as the app starts: the first account becomes the admin. After that, set `REGISTER_ENABLE` to false in the app settings if you don't want others to make accounts. TRIP makes its own secret key on first start in `config.env` in its data folder. Maps and place search use OpenStreetMap and Photon on the internet. Every optional setting is in the Variables tab. The app starts in a few seconds.
