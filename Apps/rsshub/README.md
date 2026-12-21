---
site: https://rsshub.app
source: https://github.com/DIYgod/RSSHub
keywords: [rss, feeds, rss generator, websites, social media]
variables:
  - name: CACHE_EXPIRE
    group: Cache
    default: "300"
    description: >-
      Seconds a feed is kept before RSSHub fetches the site again.
  - name: CACHE_CONTENT_EXPIRE
    group: Cache
    default: "3600"
    description: >-
      Seconds article content that rarely changes is kept.
  - name: CACHE_TYPE
    group: Cache
    default: "memory"
    description: >-
      memory, or redis together with REDIS_URL.
  - name: REDIS_URL
    group: Cache
    default: "redis://localhost:6379/"
    description: >-
      Your Redis server, when CACHE_TYPE is redis.
  - name: PROXY_URI
    group: Network
    default: ""
    description: >-
      A proxy for fetching sites, like socks5h://192.168.1.20:1080.
  - name: REQUEST_TIMEOUT
    group: Network
    default: "30000"
    description: >-
      Milliseconds to wait for a site before giving up.
  - name: REQUEST_RETRY
    group: Network
    default: "2"
    description: >-
      How many times a failed request is tried again.
  - name: UA
    group: Network
    default: ""
    description: >-
      Your own browser user agent for requests. Empty uses a random one.
  - name: PLAYWRIGHT_WS_ENDPOINT
    group: Network
    default: ""
    description: >-
      A remote browser (like browserless) for the routes that need one, like ws://192.168.1.20:3000.
  - name: TITLE_LENGTH_LIMIT
    group: Feeds
    default: "150"
    description: >-
      Longest item title, in characters.
  - name: DISABLE_NSFW
    group: Feeds
    default: "false"
    description: >-
      Set to true to turn off routes marked adult.
  - name: DISALLOW_ROBOT
    group: Feeds
    default: "false"
    description: >-
      Set to true to ask search engines not to index your feeds.
  - name: HOTLINK_TEMPLATE
    group: Feeds
    default: ""
    description: >-
      Rewrites image addresses in feeds through your own image proxy, like https://images.weserv.nl/?url=${href}.
  - name: GITHUB_ACCESS_TOKEN
    group: Site keys
    default: ""
    description: >-
      A GitHub token, for GitHub routes with higher limits.
  - name: YOUTUBE_KEY
    group: Site keys
    default: ""
    description: >-
      A YouTube Data API key, for YouTube routes.
  - name: TWITTER_AUTH_TOKEN
    group: Site keys
    default: ""
    description: >-
      The auth_token cookie of an X (Twitter) account, for X routes.
  - name: TELEGRAM_TOKEN
    group: Site keys
    default: ""
    description: >-
      A Telegram bot token, for some Telegram routes.
  - name: OPENAI_API_KEY
    group: AI
    default: ""
    description: >-
      An OpenAI-style API key for AI summaries of articles.
  - name: LOGGER_LEVEL
    group: Logs
    default: "info"
    description: >-
      error, warn, info, verbose or debug.
---

# RSSHub

RSSHub turns websites, social networks and apps into RSS feeds you can read in any feed reader. It knows thousands of sites, from GitHub and YouTube to news sites and forums, and you add them with a simple address.

## Features

- Thousands of ready-made routes for sites without feeds
- RSS, Atom and JSON Feed output
- Filters, limits and full-text options on every feed
- Works with Miniflux, FreshRSS, Feedly and any other reader
- Optional access key so only you can read your feeds

## How to use

1. Find a route in the docs at https://docs.rsshub.app/routes/, like `/github/issue/DIYgod/RSSHub`.
2. Put your address in front of it: `http://[ZIMAOS-IP-ADDRESS]:7282/github/issue/DIYgod/RSSHub`.
3. Add that address to your feed reader.

## Before you install

Nothing has to be set first. RSSHub keeps no data: feeds are cached in memory for a few minutes. Set `ACCESS_KEY` if you want your feeds private; every feed address then needs `?key=<your key>` at the end. Routes that need a login cookie or an API key (X, YouTube, GitHub and many more; the route's page in the docs says which) read it from a variable, and the common ones are in the Variables tab. Routes that need a real browser work when you add `PLAYWRIGHT_WS_ENDPOINT` with a browserless server. The app is ready about 15 seconds after it starts.
