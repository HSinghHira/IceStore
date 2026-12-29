---
site: https://emanuelef.github.io/daily-stars-explorer/
source: https://github.com/emanuelef/daily-stars-explorer
screenshots: [Star history, Dark mode]
keywords: [github stars, star history, repository stats, analytics, charts, open source trends, star-history]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: PAT2
    group: GitHub
    default: ""
    description: >-
      A second GitHub personal access token, used when the first one runs out of requests.
  - name: YOUTUBE_API_KEY
    group: Feeds
    default: ""
    description: >-
      A YouTube Data API key, to show YouTube videos that mention a repo.
  - name: REDDIT_CLIENT_ID
    group: Feeds
    default: ""
    description: >-
      Reddit app client id, to show Reddit posts about a repo.
  - name: REDDIT_CLIENT_SECRET
    group: Feeds
    default: ""
    description: >-
      Reddit app client secret.
  - name: REDDIT_USER_AGENT
    group: Feeds
    default: ""
    description: >-
      The user agent text your Reddit app uses.
  - name: REDDIT_USERNAME
    group: Feeds
    default: ""
    description: >-
      The Reddit account the app signs in as.
  - name: REDDIT_PASSWORD
    group: Feeds
    default: ""
    description: >-
      The password of that Reddit account.
---

# Daily Stars Explorer

Daily Stars Explorer shows the full star history of any GitHub repository, day by day, with no 40,000-star limit. Compare repos, see trends and moving averages, and look at commits, issues, pull requests, forks and contributors over time, plus mentions on Hacker News, Reddit and YouTube.

## Features

- Daily and total star charts for any public repo, from its first star
- Compare two repos on one chart
- Trend lines, moving averages and peak days
- Commits, issues, pull requests, forks and contributors timelines
- Hacker News, Reddit and YouTube mentions
- Export the data as CSV or JSON

## How to use

1. Open Daily Stars Explorer from your dashboard.
2. Type a repo like `owner/name` and press Fetch.
3. Wait for the history to load, then use the tabs for other charts.

## Before you install

Star charts work without any setup (about 60 GitHub requests an hour). For more requests and for the commits, issues, pull requests, forks and contributors charts, make a GitHub personal access token with no extra access at https://github.com/settings/tokens and put it in `PAT`. Data is kept in memory only. Reddit and YouTube feeds need their own keys; they are in the Variables tab, added in the app settings.
