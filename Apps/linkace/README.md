---
site: https://www.linkace.org
source: https://github.com/Kovah/LinkAce
screenshots: [Dashboard, Links]
keywords: [bookmarks, links, archive, tags, read later, Pinboard, Raindrop, Linkding]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: APP_URL
    group: Web
    default: "http://localhost"
    description: >-
      The public address of LinkAce, for links in emails.
  - name: TRUSTED_HOSTS
    group: Web
    default: ".+"
    description: >-
      The host names LinkAce answers to, comma separated. The default
      allows any.
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      Your mail server. Set MAIL_PORT, MAIL_USERNAME, MAIL_PASSWORD,
      MAIL_ENCRYPTION and MAIL_FROM_ADDRESS too.
---

# LinkAce

LinkAce is a self-hosted archive for your bookmarks. Save links with titles, descriptions, tags and lists, search everything, share lists, and keep copies on the Internet Archive.

## Features

- Save links with tags, lists and notes
- Full-text search and filters
- Private and public links and lists
- Link checks that flag broken links
- Internet Archive backups of your links
- Browser bookmarklet, import and export
- Several users with their own links
- RSS feeds and an API

## How to use

1. Open LinkAce and follow the setup. The SQLite database is already filled in.
2. Create your account on the last setup step.
3. Save your first link with the bookmarklet or Quick Add.

## Before you install

Follow LinkAce's setup on the first visit: keep the SQLite path it shows, then create your account. The app key is made for each install.
