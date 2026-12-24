---
site: https://automad.org
source: https://github.com/marcantondahmen/automad
screenshots: [Page settings, Dark mode]
keywords: [cms, website, blog, flat-file, block editor, WordPress, Grav, Kirby]
services:
  - { name: Website, path: /, icon: globe }
  - { name: Dashboard, path: /dashboard, icon: monitor }
---

# Automad

Automad is a flat-file content management system. Pages, files and settings are plain files on disk, so there is no database to run or back up. You write pages in a block editor in the browser dashboard and pick a theme, or build your own with its template language.

## Features

- Block editor for pages, with images, galleries, buttons and more
- No database: everything is stored as files
- Themes, plus a template language and snippets for your own
- Drafts, page history and private pages
- Built-in search, tags and pagination
- Several dashboard users

## How to use

1. Open Automad from your dashboard to see your new site.
2. Add /dashboard to the address and sign in with the account from the app's logs.
3. Create pages in the block editor and pick a theme in Settings.

## Before you install

On first start the container downloads Automad from the internet and makes a dashboard user. The user name and password are printed in the app's logs. Sign in at `http://[ZIMAOS-IP-ADDRESS]:7550/dashboard` and change the password. Your whole site, including Automad's own files, lives in `/DATA/AppData/automad/app`; updates of Automad itself are done from the dashboard.
