---
site: https://feed.lovergne.dev/
source: https://github.com/TheBigRoomXXL/tinyfeed
screenshots: [The newest posts from all your feeds, The list of feeds at the bottom of the page]
keywords: [rss, atom, feed reader, news, aggregator, planet, static page]
variables:
  - name: TINYFEED_DESCRIPTION
    group: Page
    default: ""
    description: >-
      A line of text under the title.
  - name: TINYFEED_LIMIT
    group: Page
    default: ""
    description: >-
      How many posts to show in total. Default 256.
  - name: TINYFEED_LIMIT_PER_FEED
    group: Page
    default: ""
    description: >-
      How many posts to show from each feed. Default 256.
  - name: TINYFEED_ORDER_BY
    group: Page
    default: ""
    description: >-
      How to order posts: publication-date, update-date, feed-name or
      author. Default publication-date.
  - name: TINYFEED_STYLESHEET
    group: Page
    default: ""
    description: >-
      Link to your own CSS file to restyle the page.
---

# tinyfeed

tinyfeed reads a list of RSS, Atom and JSON feeds and turns the latest posts into one fast, plain web page, refreshed on a timer. No accounts, no database and no tracking: just a page with everything you follow, newest first, that works on any device.

## Features

- One page with the newest posts from all your feeds
- Reads RSS, Atom and JSON Feed
- Refreshes on its own every hour, or as often as you like
- Light and dark mode, works well on phones
- No database, no accounts, no JavaScript needed

## How to use

1. Open /DATA/AppData/tinyfeed/data/feeds.txt in the Files app.
2. Replace the example feeds with your own, one URL per line.
3. Restart the app, then open tinyfeed from the your dashboard.

## Before you install

tinyfeed starts with a few example feeds. Put your own in `/DATA/AppData/tinyfeed/data/feeds.txt`, one URL per line, then restart the app. The image is for amd64 (x86) machines only, as upstream's is.
