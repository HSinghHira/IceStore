---
source: https://github.com/EzekielTheMad/healthtrack
screenshots: [Dashboard, Vitals and wearables, Medications, Fitness]
keywords: [health, lab results, medical records, vitals, Oura, medications, PHR, wellness]
variables:
  - name: SIGNUPS_ENABLED
    group: Sign-in
    default: ""
    description: >-
      Leave empty: the first account is free, then the admin
      decides. true or false to force it.
  - name: OURA_CLIENT_ID
    group: Oura
    default: ""
    description: >-
      Oura OAuth client ID, for Oura Ring sync.
  - name: OURA_CLIENT_SECRET
    group: Oura
    default: ""
    description: >-
      Oura OAuth client secret.
  - name: OURA_SYNC_INTERVAL_HOURS
    group: Oura
    default: "4"
    description: >-
      Hours between Oura syncs.
  - name: GOOGLE_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Google OAuth client ID for Sign in with Google. Needs https.
  - name: GOOGLE_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Google OAuth client secret.
---

# HealthTrack

HealthTrack is a personal health record for your home server. Upload lab report PDFs and keep every result with its range and history chart, log vitals, symptoms, medications and supplements, and sync sleep, heart rate and activity from an Oura Ring. An optional AI helper, with your own API key, can read lab reports and explain trends.

## Features

- Lab results with ranges and history charts
- Upload lab report PDFs
- Vitals, symptoms, medications and supplements
- Oura Ring sync
- Optional AI helper with your own key
- More than one account

## How to use

1. Set APP_URL in the app settings to http://[ZIMAOS-IP-ADDRESS]:8718 with your own IP address.
2. Open http://[ZIMAOS-IP-ADDRESS]:8718 and register. The first account becomes the admin.
3. Upload a lab report or add your first values.

## Before you install

Before you install: set APP_URL to the address you open the app at, with your ZimaOS IP in place of [ZIMAOS-IP-ADDRESS]. Sign-in fails without it. The first account you register becomes the admin. After that new sign-ups need the admin. More settings are in the Variables tab; add them in the app settings.
