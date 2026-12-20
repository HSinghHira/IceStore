---
site: https://serpbear.com
source: https://github.com/towfiqi/serpbear
keywords: [seo, rank tracker, google rankings, keywords, serp, Ahrefs, Semrush]
screenshots: [Domains, Keyword tracking, Add keywords]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SESSION_DURATION
    group: Sign-in
    default: "24"
    description: >-
      How long you stay signed in, in hours.
  - name: SECRET
    group: Security
    default: ""
    description: >-
      Key that signs sign-ins. Leave blank: one is made on first start and
      kept in the data folder.
  - name: APIKEY
    group: Security
    default: ""
    description: >-
      Key for SerpBear's API. Leave blank: one is made on first start and
      shown in the app log under CREDENTIALS.
  - name: NEXT_PUBLIC_APP_URL
    group: Address
    default: ""
    description: >-
      The address you open SerpBear at, like http://[ZIMAOS-IP-ADDRESS]:7017.
      Used for links in email reports.
  - name: SEARCH_CONSOLE_CLIENT_EMAIL
    group: Google Search Console
    default: ""
    description: >-
      The service account email for Search Console data. You can also add
      it per domain in the app.
  - name: SEARCH_CONSOLE_PRIVATE_KEY
    group: Google Search Console
    default: ""
    description: >-
      That service account's private key.
---

# SerpBear

SerpBear tracks where your websites rank on Google for the keywords you care about. Add your domains and keywords, and it checks their positions every day and shows how they move.

## Features

- Unlimited domains and keywords
- Daily position checks, with history charts
- Email reports of position changes
- Google Search Console visits and impressions per keyword
- Keyword ideas with Google Ads, and a built-in API

## How to use

1. Open the app log and find the password under CREDENTIALS.
2. Sign in, then in Settings pick a scraper and add its API key.
3. Add your domain and your keywords.

## Before you install

SerpBear has one login. The user name is admin and the password is made on first start: it is in the app log, in the CREDENTIALS box, with the API key. To pick your own, set PASSWORD in the app settings. SerpBear can't search Google by itself; it needs a scraping service (ScrapingRobot has a free plan, others are paid) or your own proxies, set in Settings, Scraper. Email reports, Search Console and Google Ads are also set up in the app. Its sign-in cookie is called token; if another app on the same ZimaOS uses the same name you may get signed out, so sign in again or open SerpBear in its own browser profile.
