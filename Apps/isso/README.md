---
site: https://isso-comments.de
source: https://github.com/isso-comments/isso
screenshots: [Comments]
keywords: [comments, comment system, blog, website, Disqus, moderation, Commento, static site]
services:
  - { name: Admin page, path: /admin/, icon: server }
  - { name: Embed script, path: /js/embed.min.js, icon: code }
variables:
  - name: ISSO_NAME
    group: Server
    default: ""
    description: >-
      Name of this site, when one Isso serves several sites.
  - name: ISSO_MAX_AGE
    group: Server
    default: "15m"
    description: >-
      How long visitors can still edit or delete their own comment, like 15m or 1h.
  - name: ISSO_PUBLIC_ENDPOINT
    group: Server
    default: ""
    description: >-
      The public address of Isso when it is behind a reverse proxy, like https://comments.example.com. Used in links in emails.
  - name: ISSO_TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      IP addresses of your reverse proxies, so Isso sees the visitor's real address.
  - name: ISSO_SAMESITE
    group: Server
    default: ""
    description: >-
      SameSite setting of the cookie: None, Lax or Strict. Leave blank to let Isso pick.
  - name: ISSO_ADMIN_PASSWORD
    group: Admin
    default: ""
    description: >-
      Your own admin password. Blank uses the one made on the first start (in the CREDENTIALS box).
  - name: ISSO_MODERATION
    group: Moderation
    default: "false"
    description: >-
      Set to true so new comments wait for your approval.
  - name: ISSO_MODERATION_APPROVE_KNOWN
    group: Moderation
    default: "false"
    description: >-
      Set to true to approve comments from email addresses you approved before.
  - name: ISSO_MODERATION_PURGE_AFTER
    group: Moderation
    default: "30d"
    description: >-
      Delete comments still waiting for approval after this time.
  - name: ISSO_NOTIFY
    group: Email (SMTP)
    default: "stdout"
    description: >-
      Where new comments are reported: stdout (the logs) or smtp (email). Several: comma-separated.
  - name: ISSO_REPLY_NOTIFICATIONS
    group: Email (SMTP)
    default: "false"
    description: >-
      Set to true to let visitors get an email when someone replies.
  - name: ISSO_SMTP_HOST
    group: Email (SMTP)
    default: "localhost"
    description: >-
      Mail server.
  - name: ISSO_SMTP_PORT
    group: Email (SMTP)
    default: "587"
    description: >-
      Mail server port.
  - name: ISSO_SMTP_SECURITY
    group: Email (SMTP)
    default: "starttls"
    description: >-
      none, starttls or ssl.
  - name: ISSO_SMTP_USERNAME
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server user name.
  - name: ISSO_SMTP_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server password.
  - name: ISSO_SMTP_TO
    group: Email (SMTP)
    default: ""
    description: >-
      Your email address, for new comments.
  - name: ISSO_SMTP_FROM
    group: Email (SMTP)
    default: ""
    description: >-
      Sender address of the emails.
  - name: ISSO_GUARD_ENABLED
    group: Spam guard
    default: "true"
    description: >-
      Set to false to turn off the limits below.
  - name: ISSO_GUARD_RATELIMIT
    group: Spam guard
    default: "2"
    description: >-
      Most new comments per minute from one address.
  - name: ISSO_GUARD_REQUIRE_AUTHOR
    group: Spam guard
    default: "false"
    description: >-
      Set to true so every comment needs a name.
  - name: ISSO_GUARD_REQUIRE_EMAIL
    group: Spam guard
    default: "false"
    description: >-
      Set to true so every comment needs an email address.
  - name: ISSO_GUARD_REPLY_TO_SELF
    group: Spam guard
    default: "false"
    description: >-
      Set to true to let people reply to their own comment.
  - name: ISSO_GRAVATAR
    group: Features
    default: "false"
    description: >-
      Set to true to show Gravatar pictures.
  - name: ISSO_LATEST_ENABLED
    group: Features
    default: "false"
    description: >-
      Set to true to turn on the /latest endpoint (the newest comments).
  - name: ISSO_RSS_BASE
    group: Features
    default: ""
    description: >-
      Your site's address, to turn on RSS feeds of comments.
---

# Isso

Isso adds comments to your blog or website without Disqus or any other outside service. You add one script tag to your pages and visitors can write comments, reply and vote, with Markdown. The comments stay on your server in a small SQLite database, and an admin page lets you approve, edit and delete them.

## Features

- Comments with Markdown, replies and votes
- Visitors can edit or delete their own comment for a while
- Optional moderation, with email notifications
- Admin page to approve, edit and delete comments
- Import from Disqus and WordPress
- Small: one SQLite file, no visitor tracking

## How to use

1. Set ISSO_HOST to your site's address.
2. Add Isso's script tag and a section with id isso-thread to your pages.
3. Manage comments on the admin page with the password from the app's logs.

## Before you install

**You must set `ISSO_HOST` first** to the address of the website that shows the comments, like `https://blog.example.com` (several sites: separate them with commas). Browsers refuse the comments on any other site.

Put this in your pages where the comments go:

```html
<script data-isso="http://[ZIMAOS-IP-ADDRESS]:7653/" src="http://[ZIMAOS-IP-ADDRESS]:7653/js/embed.min.js"></script>
<section id="isso-thread"></section>
```

A public website needs Isso at a public HTTPS address too: point a reverse proxy or tunnel with your domain at port 7653, use that address in the script tag and set `ISSO_PUBLIC_ENDPOINT` to it.

The admin page is `http://[ZIMAOS-IP-ADDRESS]:7653/admin/`. Its password is made on the first start and shown in the app's logs, in the box marked CREDENTIALS. IceStore writes `isso.cfg` from the app settings on every start; moderation, email and spam guard settings are in the Variables tab.
