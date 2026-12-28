---
site: https://github.com/neon-mmd/websurfx
source: https://github.com/neon-mmd/websurfx
screenshots: [Home page, Search results]
keywords: [search engine, meta search, privacy, searx, SearXNG, DuckDuckGo, Google]
---

# Websurfx

Websurfx is a meta search engine: it sends your search to DuckDuckGo, Wikipedia, Brave, Mojeek and others, merges the results and shows them on one clean page without ads or tracking. It is written in Rust, keeps results in a memory cache, and comes with themes, colour schemes and safe search levels.

## Features

- Results from several search engines on one page
- No ads, no tracking and no accounts
- Memory cache for repeat searches
- Themes, colour schemes and animations
- Safe search levels and block or allow lists
- Fast Rust server with a rate limiter

## How to use

1. Open the app and search.
2. Set it as your browser search engine with http://[ZIMAOS-IP-ADDRESS]:8414/search?q=%s
3. Pick engines, theme and safe search in /DATA/AppData/websurfx/config/config.lua, then restart the app.

## Before you install

Only DuckDuckGo and Wikipedia are on at first. Turn on more engines in config.lua in the app config folder.
