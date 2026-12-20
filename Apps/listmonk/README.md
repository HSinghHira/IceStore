---
site: https://listmonk.app/
source: https://github.com/knadh/listmonk
keywords: [newsletter, mailing list, email marketing, campaigns, Mailchimp, Substack]
screenshots: [Dashboard, Campaign editor, Lists]
services:
  - { name: Admin, path: /admin/, icon: monitor }
  - { name: Public pages, path: /subscription/form, icon: globe }
  - { name: API, path: /api/, icon: code }
variables:
  - name: LISTMONK_app__check_updates
    group: General
    default: "true"
    description: >-
      Set false to stop listmonk checking for new versions.
  - name: LISTMONK_db__max_open
    group: Database
    default: "25"
    description: >-
      Most database connections at once.
  - name: LISTMONK_db__max_idle
    group: Database
    default: "25"
    description: >-
      Idle database connections kept open.
  - name: LISTMONK_db__max_lifetime
    group: Database
    default: "300s"
    description: >-
      How long a database connection is reused.
---

# listmonk

listmonk is a fast newsletter and mailing list manager. Import your subscribers, write campaigns with a rich editor or Markdown, send them through your own mail server or a service like Amazon SES, and see opens and clicks. PostgreSQL is built in, so it is one container with nothing else to set up.

## Features

- Lists, subscribers with custom fields, and segment queries
- Campaigns with a visual, rich text, Markdown or HTML editor
- Templates, test sends, scheduling and A/B archives
- Several SMTP servers at once, with rate limits
- Open and click tracking, bounces and analytics
- Public subscription forms and an archive page

## How to use

1. Open the app's logs and find the box marked CREDENTIALS.
2. Sign in to listmonk with that user name and password.
3. Under Settings, set the Root URL and add your SMTP mail server.
4. Import subscribers and send your first campaign.

## Before you install

Every install makes its own admin password on first start, unless you set LISTMONK_ADMIN_PASSWORD. It is in the app's logs (the box marked CREDENTIALS) and in /DATA/AppData/listmonk/data/.admin_password.

Almost every setting (Root URL, SMTP servers, bounces, privacy, media) lives in listmonk under Settings, not in the app settings. Set Root URL first, or links in your emails point to localhost.

To use the uploads folder, set Settings, Media to /listmonk/uploads.
