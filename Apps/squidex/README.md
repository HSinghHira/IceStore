---
site: https://squidex.io/
source: https://github.com/Squidex/squidex
keywords: [headless CMS, CMS, content API, GraphQL, REST, Contentful, Strapi]
screenshots: [Content list, Content editor]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: IDENTITY__ALLOWPASSWORDAUTH
    group: Sign-in
    default: "true"
    description: >-
      Set to false to allow only Google
  - name: IDENTITY__LOCKAUTOMATICALLY
    group: Sign-in
    default: "false"
    description: >-
      Set to true so new users are locked until an admin unlocks them.
  - name: IDENTITY__GOOGLECLIENT
    group: Sign-in
    default: ""
    description: >-
      Google client ID
  - name: IDENTITY__GOOGLESECRET
    group: Sign-in
    default: ""
    description: >-
      Google client secret.
  - name: IDENTITY__GITHUBCLIENT
    group: Sign-in
    default: ""
    description: >-
      GitHub client ID
  - name: IDENTITY__GITHUBSECRET
    group: Sign-in
    default: ""
    description: >-
      GitHub client secret.
  - name: IDENTITY__MICROSOFTCLIENT
    group: Sign-in
    default: ""
    description: >-
      Microsoft client ID
  - name: IDENTITY__MICROSOFTSECRET
    group: Sign-in
    default: ""
    description: >-
      Microsoft client secret.
  - name: EMAIL__SMTP__SERVER
    group: Email
    default: ""
    description: >-
      Your mail server
  - name: EMAIL__SMTP__PORT
    group: Email
    default: "587"
    description: >-
      The mail server port.
  - name: EMAIL__SMTP__USERNAME
    group: Email
    default: ""
    description: >-
      The user name for your mail server.
  - name: EMAIL__SMTP__PASSWORD
    group: Email
    default: ""
    description: >-
      The password for your mail server.
  - name: EMAIL__SMTP__SENDER
    group: Email
    default: ""
    description: >-
      The sender address for Squidex emails.
  - name: UI__ONLYADMINSCANCREATEAPPS
    group: Apps
    default: "false"
    description: >-
      Set to true so only admins can make new apps.
---

# Squidex

Squidex is an open source headless CMS. Define your content types, let editors fill them in a friendly web app, and read the content from your websites and apps through REST or GraphQL. It has workflows, versions, assets with image resizing, and localization. MongoDB runs inside this one app.

## Features

- Custom content types with many field kinds
- REST and GraphQL APIs for your content
- Assets with image resizing and a CDN-friendly API
- Workflows, versions and scheduled publishing
- Many languages per content item
- Rules that send webhooks and more when content changes

## How to use

1. Open the app and sign in with the admin email and password from the CREDENTIALS box in the app log.
2. Make an app, then a schema for your content.
3. Add content and read it through the API.

## Before you install

Set PUBLIC_URL to http://[ZIMAOS-IP-ADDRESS]:7822 with your ZimaOS IP before you install. The admin email and password are made for you and shown in the CREDENTIALS box in the app log. MongoDB 6 needs a processor with AVX on Intel and AMD machines; some small Celeron, Pentium and Atom chips don't have it.
