---
site: https://mixpost.app/
source: https://github.com/inovector/mixpost
keywords: [social media, scheduler, Mastodon, Bluesky, Facebook, X, publishing, Buffer, Hootsuite]
screenshots: [Calendar, Post editor, Analytics, Dark mode]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: APP_NAME
    group: Server
    default: "Mixpost"
    description: >-
      The name shown in the app and in emails.
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      Your mail server
  - name: MAIL_PORT
    group: Email
    default: "587"
    description: >-
      The mail server port.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      The user name for your mail server.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      The password for your mail server.
  - name: MAIL_ENCRYPTION
    group: Email
    default: "tls"
    description: >-
      tls
  - name: MAIL_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      The sender address for Mixpost emails.
  - name: MAIL_FROM_NAME
    group: Email
    default: ""
    description: >-
      The sender name for Mixpost emails.
  - name: MIXPOST_DISK
    group: Storage
    default: "public"
    description: >-
      Set to s3 to keep uploads in S3 storage.
  - name: AWS_ACCESS_KEY_ID
    group: Storage
    default: ""
    description: >-
      Your S3 access key.
  - name: AWS_SECRET_ACCESS_KEY
    group: Storage
    default: ""
    description: >-
      Your S3 secret key.
  - name: AWS_DEFAULT_REGION
    group: Storage
    default: ""
    description: >-
      Your S3 region.
  - name: AWS_BUCKET
    group: Storage
    default: ""
    description: >-
      Your S3 bucket.
---

# Mixpost

Mixpost Lite is a self-hosted social media manager. Write posts once, schedule them on a calendar and publish them to Mastodon, Bluesky, Pixelfed, Facebook pages and X, with images and videos. Your posts and accounts stay on your own server. MariaDB and Redis run inside this one app.

## Features

- Schedule posts on a calendar
- Publish to Mastodon, Bluesky, Pixelfed, Facebook pages and X
- Images, videos and a media library
- Post versions per social network
- Simple analytics for your accounts

## How to use

1. Open the app and make the first account. It becomes the admin.
2. Add your social accounts under Accounts.
3. Write a post, pick the accounts and schedule it.

## Before you install

Social networks such as Facebook and X ask for an HTTPS address for their sign-in callbacks. Mastodon works on your home network; for the others, put Mixpost behind a reverse proxy with your domain and set APP_URL to it.
