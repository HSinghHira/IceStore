---
source: https://github.com/ad-aures/castopod
keywords: [podcast, podcast hosting, fediverse, audio, Anchor, Buzzsprout]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: CP_MEDIA_BASEURL
    group: Web
    default: "CP_BASEURL"
    description: >-
      Address media files are served from, if different.
  - name: CP_ADMIN_GATEWAY
    group: Web
    default: "cp-admin"
    description: >-
      Path of the admin area.
  - name: CP_AUTH_GATEWAY
    group: Web
    default: "cp-auth"
    description: >-
      Path of the sign-in pages.
  - name: CP_DISABLE_HTTPS
    group: Web
    default: "1 for an http address"
    description: >-
      Set to 1 to turn off the https redirect. Fediverse
      features need https.
  - name: CP_ENABLE_2FA
    group: Sign-in
    default: ""
    description: >-
      Set to true to offer two-factor sign-in.
  - name: CP_EMAIL_SMTP_HOST
    group: Email
    default: ""
    description: >-
      Mail server for password resets and invites.
  - name: CP_EMAIL_SMTP_PORT
    group: Email
    default: "25"
    description: >-
      Mail server port.
  - name: CP_EMAIL_SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: CP_EMAIL_SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: CP_EMAIL_SMTP_CRYPTO
    group: Email
    default: "tls"
    description: >-
      tls or ssl.
  - name: CP_EMAIL_FROM
    group: Email
    default: ""
    description: >-
      From address for emails.
  - name: CP_MEDIA_FILE_MANAGER
    group: Storage
    default: ""
    description: >-
      Set to s3 to keep media in S3 storage.
  - name: CP_MEDIA_S3_ENDPOINT
    group: Storage
    default: ""
    description: >-
      S3 address.
  - name: CP_MEDIA_S3_KEY
    group: Storage
    default: ""
    description: >-
      S3 access key.
  - name: CP_MEDIA_S3_SECRET
    group: Storage
    default: ""
    description: >-
      S3 secret key.
  - name: CP_MEDIA_S3_REGION
    group: Storage
    default: ""
    description: >-
      S3 region.
  - name: CP_MEDIA_S3_BUCKET
    group: Storage
    default: ""
    description: >-
      S3 bucket.
  - name: CP_ANALYTICS_SALT
    group: Advanced
    default: "(made for you)"
    description: >-
      Salt for listener numbers. Blank means one is made and
      kept.
---

# Castopod

Castopod is a free podcast hosting platform for people who make podcasts. Upload episodes with show notes, chapters and transcripts, publish an RSS feed for Apple Podcasts, Spotify and other apps, and see listening numbers that respect listeners' privacy. Each podcast also gets its own fediverse account, so people on Mastodon can follow, comment and share. This IceStore version runs MariaDB inside the same container.

## Features

- Podcast hosting with an RSS feed for every podcast app
- Episodes with chapters, transcripts and soundbites
- Privacy-friendly listening numbers
- Fediverse account for each podcast
- Video clips from your episodes
- Several podcasts and team members in one place

## How to use

1. Set CP_BASEURL to the address you open Castopod at.
2. Open the setup page shown in the app log and create the first admin.
3. Create a podcast, upload episodes and share its feed.

## Before you install

Set CP_BASEURL to the address you will open Castopod at. Castopod does not start while it still holds [ZIMAOS-IP-ADDRESS].

The fediverse features and podcast apps outside your home need a public https address through a reverse proxy.
