---
site: https://github.com/redlib-org/redlib
source: https://github.com/redlib-org/redlib
screenshots: [Subreddit]
keywords: [reddit, privacy, front-end, alternative front-end, libreddit, Teddit, Reddit]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: REDLIB_SFW_ONLY
    group: Instance
    default: "off"
    description: >-
      Set to on to hide all NSFW content on this server.
  - name: REDLIB_BANNER
    group: Instance
    default: ""
    description: >-
      Text shown on the instance info page.
  - name: REDLIB_ROBOTS_DISABLE_INDEXING
    group: Instance
    default: "off"
    description: >-
      Set to on to ask search engines not to index it.
  - name: REDLIB_ENABLE_RSS
    group: Instance
    default: "off"
    description: >-
      Set to on to make RSS feeds.
  - name: REDLIB_FULL_URL
    group: Instance
    default: ""
    description: >-
      The address people use, like http://192.168.1.20:7559. Needed for RSS
      links.
  - name: REDLIB_PUSHSHIFT_FRONTEND
    group: Instance
    default: "undelete.pullpush.io"
    description: >-
      Site used to show removed posts.
  - name: REDLIB_DEFAULT_THEME
    group: Default user settings
    default: "system"
    description: >-
      Theme for new visitors: system, light, dark, black, dracula, nord,
      gold, tokyoNight and more.
  - name: REDLIB_DEFAULT_FRONT_PAGE
    group: Default user settings
    default: "default"
    description: >-
      Front page feed: default, popular or all.
  - name: REDLIB_DEFAULT_LAYOUT
    group: Default user settings
    default: "card"
    description: >-
      Post layout: card, clean or compact.
  - name: REDLIB_DEFAULT_WIDE
    group: Default user settings
    default: "off"
    description: >-
      Set to on to use the full width of the screen.
  - name: REDLIB_DEFAULT_POST_SORT
    group: Default user settings
    default: "hot"
    description: >-
      Post order: hot, new, top, rising or controversial.
  - name: REDLIB_DEFAULT_COMMENT_SORT
    group: Default user settings
    default: "confidence"
    description: >-
      Comment order: confidence, top, new, controversial or old.
  - name: REDLIB_DEFAULT_SHOW_NSFW
    group: Default user settings
    default: "off"
    description: >-
      Set to on to show NSFW posts.
  - name: REDLIB_DEFAULT_BLUR_NSFW
    group: Default user settings
    default: "off"
    description: >-
      Set to on to blur NSFW pictures.
  - name: REDLIB_DEFAULT_BLUR_SPOILER
    group: Default user settings
    default: "off"
    description: >-
      Set to on to blur spoiler pictures.
  - name: REDLIB_DEFAULT_USE_HLS
    group: Default user settings
    default: "off"
    description: >-
      Set to on to play videos with HLS (better quality, needs JavaScript).
  - name: REDLIB_DEFAULT_AUTOPLAY_VIDEOS
    group: Default user settings
    default: "off"
    description: >-
      Set to on to start videos by themselves.
  - name: REDLIB_DEFAULT_SUBSCRIPTIONS
    group: Default user settings
    default: ""
    description: >-
      Subreddits to follow by default, joined with +, like linux+selfhosted.
  - name: REDLIB_DEFAULT_HIDE_SCORE
    group: Default user settings
    default: "off"
    description: >-
      Set to on to hide post and comment scores.
  - name: REDLIB_DEFAULT_HIDE_AWARDS
    group: Default user settings
    default: "off"
    description: >-
      Set to on to hide awards.
  - name: REDLIB_DEFAULT_FIXED_NAVBAR
    group: Default user settings
    default: "on"
    description: >-
      Set to off so the top bar scrolls away.
  - name: REDLIB_DEFAULT_REMOVE_DEFAULT_FEEDS
    group: Default user settings
    default: "off"
    description: >-
      Set to on to hide the default Popular and All feeds.
---

# Redlib

Redlib lets you read Reddit without ads, tracking or JavaScript. Your server fetches the posts, so Reddit never sees your browser, and your subscriptions and settings stay in your own browser's cookies.

## Features

- Browse subreddits, posts, comments and user pages
- No ads, no tracking, works without JavaScript
- Follow subreddits without a Reddit account
- Many themes and layouts
- Videos with optional HLS playback
- RSS feeds for subreddits and users (optional)

## How to use

1. Open Redlib from your dashboard.
2. Search for a subreddit, or open one with /r/<name>.
3. Open Settings to pick a theme and to follow subreddits.

## Before you install

Redlib needs no setup and keeps no data on the server: each person's settings and followed subreddits are saved in their own browser. Open `http://[ZIMAOS-IP-ADDRESS]:7559`. Reddit sometimes limits how much one server can fetch; if pages fail to load, wait a while and try again. Default settings for new visitors (theme, layout, followed subreddits) are optional and listed in the Variables tab.
