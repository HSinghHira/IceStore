---
site: https://pixelfed.org/
source: https://github.com/pixelfed/pixelfed
screenshots: [Home feed, Dark mode]
keywords: [photo sharing, social network, fediverse, ActivityPub, stories, Instagram, Mastodon]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: APP_NAME
    group: General
    default: "Pixelfed"
    description: >-
      The name of your site.
  - name: ADMIN_EMAIL
    group: Admin
    default: "admin@example.com"
    description: >-
      The email of the first admin. Only used on the first start.
  - name: OPEN_REGISTRATION
    group: Access
    default: "false"
    description: >-
      Set to true so anyone can sign up.
  - name: ENFORCE_EMAIL_VERIFICATION
    group: Access
    default: "false"
    description: >-
      Set to true to make new users confirm their email. Needs email settings.
  - name: PF_MAX_USERS
    group: Access
    default: "1000"
    description: >-
      The most accounts your site allows.
  - name: ACTIVITY_PUB
    group: Federation
    default: "false"
    description: >-
      Set to true to federate with Mastodon and others. Needs a public HTTPS domain in PUBLIC_URL.
  - name: AP_REMOTE_FOLLOW
    group: Federation
    default: "false"
    description: >-
      Set to true to allow following people on other servers.
  - name: AP_INBOX
    group: Federation
    default: "false"
    description: >-
      Set to true to receive posts from other servers.
  - name: AP_OUTBOX
    group: Federation
    default: "false"
    description: >-
      Set to true to share posts with other servers.
  - name: AP_SHAREDINBOX
    group: Federation
    default: "false"
    description: >-
      Set to true to use a shared inbox for federation.
  - name: MAX_PHOTO_SIZE
    group: Media
    default: "15000"
    description: >-
      The biggest photo upload in KB.
  - name: MAX_ALBUM_LENGTH
    group: Media
    default: "4"
    description: >-
      The most photos in one post.
  - name: MAX_CAPTION_LENGTH
    group: Media
    default: "500"
    description: >-
      The longest caption.
  - name: IMAGE_QUALITY
    group: Media
    default: "80"
    description: >-
      The quality of resized photos
  - name: PF_OPTIMIZE_IMAGES
    group: Media
    default: "true"
    description: >-
      Set to false to keep photos as uploaded.
  - name: MAIL_DRIVER
    group: Email
    default: "log"
    description: >-
      Set to smtp to send email.
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      Your SMTP server.
  - name: MAIL_PORT
    group: Email
    default: "587"
    description: >-
      Your SMTP port.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      Your SMTP user name.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      Your SMTP password.
  - name: MAIL_ENCRYPTION
    group: Email
    default: "tls"
    description: >-
      tls, ssl or null.
  - name: MAIL_FROM_ADDRESS
    group: Email
    default: "pixelfed@example.com"
    description: >-
      The address email comes from.
  - name: MAIL_FROM_NAME
    group: Email
    default: "Pixelfed"
    description: >-
      The name email comes from.
---

# Pixelfed

Pixelfed is a free photo-sharing platform, like Instagram but yours. Post photos, albums, videos and stories, follow people, like and comment, and send direct messages. It speaks ActivityPub, so it can follow and be followed by Mastodon and other fediverse servers when it runs on a public domain with HTTPS. PostgreSQL and Redis run inside this one app.

## Features

- Photo posts, albums, videos and stories
- Likes, comments, follows and direct messages
- Collections, hashtags and a discover page
- ActivityPub federation with Mastodon and others (on a public HTTPS domain)
- An admin dashboard with reports and moderation
- Mastodon-compatible API for phone apps

## How to use

1. Set PUBLIC_URL to the address you open Pixelfed on before you install.
2. Open the app log. The CREDENTIALS box shows the admin email and password.
3. Sign in, post your first photo, and open the admin dashboard from the menu.

## Before you install

Pixelfed only answers on the address in PUBLIC_URL, so set it to http://[ZIMAOS-IP-ADDRESS]:7834 with your ZimaOS IP address (or your own domain) before you install. The admin password is made on the first start and shown in the CREDENTIALS box in the app log. Federation with other servers needs a public HTTPS domain; point a reverse proxy or tunnel at the port and set PUBLIC_URL to https://your.domain.
