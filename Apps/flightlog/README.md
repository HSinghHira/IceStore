---
source: https://github.com/perdian/flightlog
screenshots: [Overview]
keywords: [flight log, travel, flights, airports, travel map, statistics, Flighty, myFlightradar24]
variables:
  - name: FLIGHTLOG_AUTHENTICATION_FIXED_DEFAULT_EMAIL_ADDRESS
    group: Sign-in
    default: "example@example.com"
    description: >-
      The email of the one user when sign-in is off.
  - name: FLIGHTLOG_AUTHENTICATION_TYPE
    group: Sign-in
    default: ""
    description: >-
      Set to oauth2 to make people sign in with Google or another
      OAuth2 provider.
  - name: FLIGHTLOG_AUTHENTICATION_OAUTH2_GOOGLE_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The client ID from the Google Cloud console.
  - name: FLIGHTLOG_AUTHENTICATION_OAUTH2_GOOGLE_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      The client secret from the Google Cloud console.
  - name: FLIGHTLOG_AUTHENTICATION_OAUTH2_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The client ID from your own OAuth2 provider
  - name: FLIGHTLOG_AUTHENTICATION_OAUTH2_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      The client secret from your own OAuth2 provider.
  - name: FLIGHTLOG_AUTHENTICATION_OAUTH2_AUTHORIZATION_URI
    group: Sign-in
    default: ""
    description: >-
      Your provider's authorize address.
  - name: FLIGHTLOG_AUTHENTICATION_OAUTH2_TOKEN_URI
    group: Sign-in
    default: ""
    description: >-
      Your provider's token address.
  - name: FLIGHTLOG_DB_URL
    group: Database
    default: ""
    description: >-
      A JDBC address to use PostgreSQL or MySQL instead of the
      built-in database.
  - name: FLIGHTLOG_DB_USERNAME
    group: Database
    default: "sa"
    description: >-
      The database user.
  - name: FLIGHTLOG_DB_PASSWORD
    group: Database
    default: ""
    description: >-
      The database password.
---

# Flightlog

Flightlog is a bookkeeping tool for the flights you take. Log each flight with its airline, aircraft, seat and cabin class, then see your totals, distances, a map of every route and statistics by airport, country and reason.

## Features

- Log flights with airline, aircraft, registration, seat and class
- World map of every route you have flown
- Totals for distance, time, airports, countries and airlines
- Filters by year, airline, airport and more
- Import and export, and optional sign-in with Google or any OAuth2 provider

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8566 in your browser.
2. Click Add flight and fill in your first flight.
3. Open Overview to see your statistics and map.

## Before you install

Flightlog has no login by default. Everyone on your network shares one log, as example@example.com. Sign-in with Google or another OAuth2 provider can be set up with the variables on the Flightlog page. More settings are in the Variables tab; add them in the app settings.
