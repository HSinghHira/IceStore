---
site: https://hivepal.app
source: https://github.com/martinhrvn/hive-pal
screenshots: [Equipment planning, Hive analytics, Hive timeline]
keywords: [beekeeping, bees, apiary, hives, inspections, honey, farm, tracker]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server for sign-in links and password resets.
  - name: SMTP_PORT
    group: Email
    default: ""
    description: >-
      Mail server port.
  - name: SMTP_USER
    group: Email
    default: ""
    description: >-
      Mail server user.
  - name: SMTP_PASS
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: SMTP_SECURE
    group: Email
    default: ""
    description: >-
      true for TLS from the start (port 465).
  - name: FROM_EMAIL
    group: Email
    default: ""
    description: >-
      The From address for emails.
  - name: STORAGE_TYPE
    group: Storage
    default: "local"
    description: >-
      local (the data folder) or s3.
  - name: S3_ENDPOINT
    group: Storage
    default: ""
    description: >-
      S3 address for STORAGE_TYPE=s3.
  - name: S3_BUCKET
    group: Storage
    default: ""
    description: >-
      S3 bucket.
  - name: S3_ACCESS_KEY_ID
    group: Storage
    default: ""
    description: >-
      S3 access key.
  - name: S3_SECRET_ACCESS_KEY
    group: Storage
    default: ""
    description: >-
      S3 secret key.
  - name: S3_REGION
    group: Storage
    default: "us-east-1"
    description: >-
      S3 region.
  - name: AUDIO_MAX_FILE_SIZE
    group: Storage
    default: "52428800"
    description: >-
      Largest voice recording in bytes.
  - name: SEED_DEMO_DATA
    group: General
    default: ""
    description: >-
      true fills the admin account with demo apiaries and hives.
  - name: JWT_SECRET
    group: Security
    default: ""
    description: >-
      Made for you when empty.
  - name: BETTER_AUTH_SECRET
    group: Security
    default: ""
    description: >-
      Made for you when empty.
---

# Hive-Pal

Hive-Pal is an open-source beekeeping app. Keep track of your apiaries, hives and their box setup, queens, inspections, feedings, treatments and harvests, with a timeline and health score per hive. Plan your equipment with a shopping list, schedule inspections, and record voice notes at the hive.

## Features

- Apiaries, hives, box configuration and queens
- Inspections with health scores, charts and a timeline
- Feedings, treatments and harvests
- Equipment planning with a shopping list
- Calendar, todos, reports and several users

## How to use

1. Open the app logs and find the box marked CREDENTIALS.
2. Open Hive-Pal at http://[ZIMAOS-IP-ADDRESS]:7935/login and sign in with that email and password.
3. Create your first apiary and add your hives.

## Before you install

Set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7935` with your ZimaOS IP (or your domain) before you start: Hive-Pal only accepts sign-ins from that address. PostgreSQL runs inside the app. The admin account (`ADMIN_EMAIL`, default `admin@example.com`) gets a password made on the first start, shown in the app logs in the box marked CREDENTIALS; set `ADMIN_PASSWORD` to use your own. The home page is Hive-Pal's own landing page; choose **Sign in** or open `/login`. Email (for sign-in links and resets) is optional.
