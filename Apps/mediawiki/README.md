---
site: https://www.mediawiki.org
source: https://github.com/wikimedia/mediawiki
screenshots: [Editing a page, Main page]
keywords: [wiki, knowledge base, documentation, Wikipedia, pages, Confluence]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: WIKI_NAME
    group: First start
    default: "My Wiki"
    description: >-
      The name of the wiki. Only used on the very first start.
  - name: WIKI_LANG
    group: First start
    default: "en"
    description: >-
      The language code of the wiki, like de or fr. Only used on the very
      first start.
  - name: ADMIN_USER
    group: First start
    default: "Admin"
    description: >-
      The user name of the first admin.
  - name: ADMIN_PASSWORD
    group: First start
    default: ""
    description: >-
      The first admin password, at least 10 characters. Empty: one is made
      and shown in the log.
---

# MediaWiki

MediaWiki is the free wiki software behind Wikipedia. Write pages together with full history, talk pages, categories, templates and file uploads. This build sets the wiki up on first start, with no installer to click through.

## Features

- Pages with full history and diffs
- The visual editor and the source editor
- Talk pages, categories and templates
- File and picture uploads
- Users, groups and page protection
- Thousands of extensions and skins

## How to use

1. Open the MediaWiki log in the ZimaOS app settings and copy the Admin password.
2. Open your wiki and click Log in.
3. Sign in as Admin and edit the Main Page.

## Before you install

The wiki installs itself on first start with SQLite; the admin password is shown in the log. To change settings, add PHP lines to `/data/extra.php` (in the app data folder); the generated `LocalSettings.php` loads it.
