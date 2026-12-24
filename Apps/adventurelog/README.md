---
site: https://adventurelog.app/
source: https://github.com/seanmorley15/AdventureLog
screenshots: [Dashboard, Map, Trip planner, World travel]
keywords: [travel, trip planner, travel log, maps, itinerary, places, Polarsteps, Google Maps, TripIt]
services:
  - { name: Web UI, path: /, icon: globe }
variables:
  - name: DJANGO_ADMIN_USERNAME
    group: Sign-up and accounts
    default: "admin"
    description: >-
      The first admin's user name.
  - name: DISABLE_REGISTRATION
    group: Sign-up and accounts
    default: "False"
    description: >-
      Set True so only the admin can add people.
  - name: DISABLE_REGISTRATION_MESSAGE
    group: Sign-up and accounts
    default: ""
    description: >-
      The message shown when sign-up is off.
  - name: ALLOW_PUBLIC_ACCESS
    group: Sign-up and accounts
    default: "True"
    description: >-
      Set False so only signed-in people see anything: no public links,
      profiles or guest links.
  - name: SOCIALACCOUNT_ALLOW_SIGNUP
    group: Sign-up and accounts
    default: "False"
    description: >-
      Set True to let new people sign up with a social or OIDC account.
  - name: ACCOUNT_EMAIL_VERIFICATION
    group: Sign-up and accounts
    default: "none"
    description: >-
      none, optional or mandatory. mandatory needs email set up.
  - name: EMAIL_BACKEND
    group: Email (SMTP)
    default: ""
    description: >-
      Set email to send email through the server below.
  - name: EMAIL_HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Your email server, like smtp.gmail.com.
  - name: EMAIL_PORT
    group: Email (SMTP)
    default: "587"
    description: >-
      Your email server port.
  - name: EMAIL_USE_TLS
    group: Email (SMTP)
    default: "True"
    description: >-
      True for port 587.
  - name: EMAIL_USE_SSL
    group: Email (SMTP)
    default: "False"
    description: >-
      True for port 465.
  - name: EMAIL_HOST_USER
    group: Email (SMTP)
    default: ""
    description: >-
      The user name for your email server.
  - name: EMAIL_HOST_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      The password for your email server.
  - name: DEFAULT_FROM_EMAIL
    group: Email (SMTP)
    default: ""
    description: >-
      Who emails come from, like travel@example.com.
  - name: GOOGLE_MAPS_API_KEY
    group: Maps and integrations
    default: ""
    description: >-
      A Google Maps key for better place search and directions.
  - name: PUBLIC_CARTO_BASEMAP_API_KEY
    group: Maps and integrations
    default: ""
    description: >-
      A free CARTO key for more map styles.
  - name: STRAVA_CLIENT_ID
    group: Maps and integrations
    default: ""
    description: >-
      Your Strava app's client ID, to import activities.
  - name: STRAVA_CLIENT_SECRET
    group: Maps and integrations
    default: ""
    description: >-
      Your Strava app's client secret.
  - name: BODY_SIZE_LIMIT
    group: Server
    default: "100M"
    description: >-
      The biggest upload, like 100M or 1G.
  - name: GUNICORN_WORKERS
    group: Server
    default: "2"
    description: >-
      How many backend workers run. Use 1 on small machines.
  - name: SKIP_WORLD_DATA
    group: Server
    default: ""
    description: >-
      Set 1 to skip downloading country and city data on start (saves memory
      and time).
  - name: SECRET_KEY
    group: Server
    default: ""
    description: >-
      The key that signs sign-ins. It is made on first start and kept in the
      media folder. Only set it to use your own.
---

# AdventureLog

AdventureLog is a travel log and trip planner. Save the places you went and want to go, with photos, notes, ratings and dates, and see them on a world map. Plan trips with day-by-day itineraries, lodging and transport, share them with friends, and track which countries, regions and cities you have visited. PostgreSQL with PostGIS is built in, so it is one container with nothing else to set up.

## Features

- Locations with photos, notes, ratings, links and visit dates
- A world map of everywhere you went and want to go
- Trips (collections) with itineraries, lodging, transport, notes and checklists
- Country, region and city tracking with a world travel map
- Share trips with friends or with a public link
- Import from Google Maps, Immich photos and Strava activities
- Several users, social sign-in and dark mode

## How to use

1. Set SITE_URL to your ZimaOS address before you install.
2. Wait for the first start: it downloads world data and takes several minutes.
3. Sign in with the admin user name and the password from the app's logs (the box marked CREDENTIALS).
4. Add your first location, then make a trip.

## Before you install

**Set `SITE_URL` to `http://[ZIMAOS-IP-ADDRESS]:7572` with your ZimaOS IP before you install.** AdventureLog only accepts sign-ins from that exact address. The first start downloads world data (countries, regions and cities); it takes several minutes and needs about 2 GB of free memory. The admin user name and password are in the app's logs, in the box marked CREDENTIALS.
