---
site: https://github.com/rikhuijzer/bloglite
source: https://github.com/rikhuijzer/bloglite
keywords: [blog, microblog, markdown, rss, writing, twitter, mastodon]
variables:
  - name: BLOGLITE_USERNAME
    group: Login
    default: "admin"
    description: >-
      Admin user name.
  - name: BLOGLITE_PASSWORD
    group: Login
    default: ""
    description: >-
      Your own admin password. Blank uses the one made on the first start.
  - name: BLOGLITE_HTML_LANG
    group: Site
    default: "en"
    description: >-
      Language code of the site.
  - name: BLOGLITE_LOG_LEVEL
    group: Site
    default: "info"
    description: >-
      Log level.
---

# bloglite

bloglite is a small microblogging service written in Rust. You write short posts and longer articles in Markdown from its admin page, and it serves them as a fast, plain website with an RSS feed. Everything is kept in one SQLite file, and it uses only a few megabytes of memory.

## Features

- Short posts and longer Markdown articles
- Fast, plain HTML pages
- RSS feed for readers
- Single admin login
- One SQLite file
- Optional trigger for a static site rebuild

## How to use

1. Set BLOGLITE_DOMAIN to your blog domain (or your ZimaOS IP), then start the app.
2. Open the app and sign in with the login from the CREDENTIALS box in the app log.
3. Write your first post.
4. Point a domain with https at port 8429 to share the blog.

## Before you install

Set BLOGLITE_DOMAIN before you install. The admin login is in the CREDENTIALS box of the app log.
