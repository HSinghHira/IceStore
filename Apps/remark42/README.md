---
site: https://remark42.com/
source: https://github.com/umputun/remark42
keywords: [comments, comment system, website, blog, Disqus]
screenshots: [Comment thread, Moderation tools]
services:
  - { name: Demo page, path: /web, icon: globe }
  - { name: API, path: /api/v1/, icon: code }
variables:
  - name: SITE
    group: General
    default: "remark"
    description: >-
      Your site ID; several sites with commas, like blog,docs.
  - name: ADMIN_SHARED_ID
    group: General
    default: ""
    description: >-
      User IDs of the admins (shown in each user's info), comma
      separated.
  - name: ADMIN_SHARED_EMAIL
    group: General
    default: ""
    description: >-
      Admin email, for notifications.
  - name: AUTH_GITHUB_CID
    group: Sign-in
    default: ""
    description: >-
      GitHub OAuth app client ID.
  - name: AUTH_GITHUB_CSEC
    group: Sign-in
    default: ""
    description: >-
      GitHub OAuth app secret.
  - name: AUTH_GOOGLE_CID
    group: Sign-in
    default: ""
    description: >-
      Google OAuth client ID.
  - name: AUTH_GOOGLE_CSEC
    group: Sign-in
    default: ""
    description: >-
      Google OAuth secret.
  - name: AUTH_FACEBOOK_CID
    group: Sign-in
    default: ""
    description: >-
      Facebook app ID.
  - name: AUTH_FACEBOOK_CSEC
    group: Sign-in
    default: ""
    description: >-
      Facebook app secret.
  - name: AUTH_TELEGRAM
    group: Sign-in
    default: "false"
    description: >-
      Set true for Telegram sign-in (needs TELEGRAM_TOKEN).
  - name: TELEGRAM_TOKEN
    group: Sign-in
    default: ""
    description: >-
      Your Telegram bot token.
  - name: AUTH_EMAIL_ENABLE
    group: Sign-in
    default: "false"
    description: >-
      Set true for sign-in by email link (needs SMTP).
  - name: AUTH_EMAIL_FROM
    group: Sign-in
    default: ""
    description: >-
      Who the sign-in emails come from.
  - name: SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server.
  - name: SMTP_PORT
    group: Email
    default: ""
    description: >-
      Mail server port, like 587.
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: SMTP_STARTTLS
    group: Email
    default: "false"
    description: >-
      Set true for STARTTLS.
  - name: NOTIFY_USERS
    group: Email
    default: ""
    description: >-
      Set email to send reply notifications to users.
  - name: NOTIFY_ADMINS
    group: Email
    default: ""
    description: >-
      Set email or telegram to notify admins of new comments.
  - name: ALLOWED_HOSTS
    group: Security
    default: ""
    description: >-
      Websites allowed to embed the comments, like example.com.
  - name: MAX_COMMENT_SIZE
    group: Comments
    default: "2048"
    description: >-
      Longest comment, in characters.
  - name: EDIT_TIME
    group: Comments
    default: "5m"
    description: >-
      How long people can edit a comment.
  - name: LOW_SCORE
    group: Comments
    default: "-5"
    description: >-
      Comments at or below this score are hidden.
  - name: IMAGE_PROXY_HTTP2HTTPS
    group: Comments
    default: "false"
    description: >-
      Proxy http images through Remark42.
  - name: BACKUP_MAX
    group: Backups
    default: "10"
    description: >-
      How many daily backups to keep.
  - name: SECRET
    group: Advanced
    default: ""
    description: >-
      Empty uses the one made on first start.
---

# Remark42

Remark42 is a comment engine you host yourself, instead of Disqus. Add a small script to your blog or website and readers can comment, reply and vote, with no ads and no tracking. People sign in with GitHub, Google, email, Telegram and more, or comment anonymously if you allow it.

## Features

- Threaded comments with Markdown, voting and pinning
- Sign-in with GitHub, Google, Facebook, Telegram, email and more
- Optional anonymous comments
- Moderation, blocking, read-only posts and email notifications
- Import from Disqus, WordPress and Commento
- Daily backups, no tracking, no ads

## How to use

1. Replace [ZIMAOS-IP-ADDRESS] in REMARK_URL with your ZimaOS IP, or your domain.
2. Open http://[ZIMAOS-IP-ADDRESS]:7073/web to try the demo page.
3. Add Remark42's embed script to your website, pointing at REMARK_URL.

## Before you install

Remark42 runs at the address in REMARK_URL; websites load it from there. For a public website you need a domain with https in front of port 7073 (a reverse proxy or tunnel).

Anonymous comments are on at first so you can try it. Turn AUTH_ANON off and add a sign-in provider before you put it on a public site.

To moderate, sign in once, copy your user ID from your user info and put it in ADMIN_SHARED_ID.
