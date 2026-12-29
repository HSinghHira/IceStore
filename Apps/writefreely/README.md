---
site: https://writefreely.org
source: https://github.com/writefreely/writefreely
screenshots: [Reader, Blog post]
keywords: [blog, blogging, writing, publishing, markdown, fediverse, activitypub, Medium, Ghost, WordPress]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: WF_SITE_NAME
    group: Instance (first start)
    default: "WriteFreely"
    description: >-
      The name of the site. Used on the first start; later change it in
      Admin, Settings.
  - name: WF_SINGLE_USER
    group: Instance (first start)
    default: "false"
    description: >-
      Set to true for one blog only, with your blog on the home page.
      Used on the first start.
  - name: WF_OPEN_REGISTRATION
    group: Instance (first start)
    default: "false"
    description: >-
      Set to true so anyone can sign up. Used on the first start; later
      change it in Admin, Settings.
  - name: WF_USER_INVITES
    group: Instance (first start)
    default: "admin"
    description: >-
      Who may send invites: admin, user or empty for nobody. Used on the
      first start.
  - name: WF_MAX_BLOGS
    group: Instance (first start)
    default: "1"
    description: >-
      How many blogs each user may have. Used on the first start.
  - name: WF_FEDERATION
    group: Instance (first start)
    default: "true"
    description: >-
      Set to false to turn off ActivityPub (following from Mastodon).
      Used on the first start.
  - name: WF_PRIVATE
    group: Instance (first start)
    default: "false"
    description: >-
      Set to true so only signed-in users can read anything. Used on the
      first start.
  - name: WF_LOCAL_TIMELINE
    group: Instance (first start)
    default: "false"
    description: >-
      Set to true to show a Reader page with posts from every blog. Used
      on the first start.
  - name: SMTP_HOST
    group: Email (SMTP, first start)
    default: ""
    description: >-
      Mail server for password resets and email subscriptions.
  - name: SMTP_PORT
    group: Email (SMTP, first start)
    default: "587"
    description: >-
      Mail server port.
  - name: SMTP_USERNAME
    group: Email (SMTP, first start)
    default: ""
    description: >-
      Mail server user name.
  - name: SMTP_PASSWORD
    group: Email (SMTP, first start)
    default: ""
    description: >-
      Mail server password.
  - name: SMTP_ENABLE_START_TLS
    group: Email (SMTP, first start)
    default: "true"
    description: >-
      Set to false for a mail server without STARTTLS.
---

# WriteFreely

WriteFreely is a clean, minimalist publishing platform made for writers. Start a blog, share knowledge with your family or team, or build a small writing community. Posts are written in Markdown in a quiet editor that saves as you type, and blogs can be followed from Mastodon and the rest of the fediverse.

## Features

- Distraction-free Markdown editor that saves as you type
- One or many blogs, public, unlisted or private
- ActivityPub: follow blogs from Mastodon
- Several users, invites and an admin dashboard
- RSS feeds, custom CSS and themes
- SQLite built in, no extra database

## How to use

1. Open WriteFreely and log in as `admin` with the password from the app log.
2. Click New post and start writing.
3. Open Admin to change the site name, sign-ups and invites.

## Before you install

**You must set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7461`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7461`. The admin password is made on the first start and shown in the app log, in the box marked CREDENTIALS. The instance settings in the Variables tab are written to `config.ini` on the first start only; after that, change them in Admin, Settings (or in `config.ini` in the app folder). For federation with Mastodon, WriteFreely must be reachable over https at a domain; set `PUBLIC_URL` to that address.
