---
site: https://wordpress.org/
source: https://github.com/WordPress/WordPress
keywords: [blog, website, cms, website builder, Squarespace, Wix]
screenshots: [Block editor, Default theme]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: WORDPRESS_TABLE_PREFIX
    group: Database
    default: "wp_"
    description: >-
      Table name prefix. Only change it before the first start.
  - name: WORDPRESS_DEBUG
    group: Advanced
    default: ""
    description: >-
      Set 1 to show PHP errors (for troubleshooting only).
  - name: WORDPRESS_CONFIG_EXTRA
    group: Advanced
    default: ""
    description: >-
      Extra PHP lines for wp-config.php, like
      define('WP_MEMORY_LIMIT', '256M');
---

# WordPress

WordPress is the world's most popular way to build a website or blog. Write posts and pages in the block editor, pick a theme, and add features with thousands of plugins. MariaDB is built in, so it is one container with nothing else to set up.

## Features

- Block editor for posts, pages and full site design
- Thousands of themes and plugins
- Media library, comments, menus and users with roles
- Built-in updates for WordPress, themes and plugins
- REST API and RSS feeds

## How to use

1. Open WordPress right away and pick your language.
2. Enter your site title and make the admin account.
3. Sign in at /wp-admin and write your first post.

## Before you install

The first visit runs the WordPress installer; make your admin account right away. The database is already connected.

WordPress remembers the address you set it up at. To move to a domain later, change the WordPress Address and Site Address under Settings, General.

Your site files and uploads are in /DATA/AppData/wordpress/html, the database in /DATA/AppData/wordpress/icestore. Back up both.
