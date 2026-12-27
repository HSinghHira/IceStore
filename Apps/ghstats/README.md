---
source: https://github.com/vladkens/ghstats
screenshots: [A repository's traffic and stars]
keywords: [github, statistics, traffic, views, clones, stars, analytics, badges]
variables:
  - name: GHS_INCLUDE_PRIVATE
    group: Repos
    default: "false"
    description: >-
      Set to true to collect private repos too. The token needs the repo
      scope.
  - name: GHS_FILTER
    group: Repos
    default: ""
    description: >-
      Which repos to collect, like vladkens/* or !fork !archived. See
      upstream's README for the rules.
  - name: GHS_SHOW
    group: Repos
    default: ""
    description: >-
      Which collected repos to show on the pages, like stars:>=25 OR
      age:<3m.
  - name: GHS_CRON_SCHEDULE
    group: Sync
    default: "0 59 * * * *"
    description: >-
      When to sync, in six-field cron format. The default is minute 59 of
      every hour.
  - name: GHS_SORT
    group: Display
    default: "views_count"
    description: >-
      The home page's sort column: stars, forks, issues, prs, views_count,
      clones_count or downloads.
  - name: GHS_CUSTOM_LINKS
    group: Display
    default: ""
    description: >-
      Links for the header, like
      Blog|https://example.com,GitHub|https://github.com/you.
  - name: GHS_API_TOKEN
    group: API
    default: ""
    description: >-
      A token of your choice that turns on the API (/api/repos), sent in
      the x-api-token header.
  - name: GHS_DISABLE_VERSION_CHECK
    group: Sync
    default: "false"
    description: >-
      Set to true to stop checking GitHub for new ghstats releases.
---

# ghstats

ghstats saves the views, clones, stars and downloads of your GitHub repositories every hour, so the history GitHub drops after 14 days stays with you. Browse it on a dashboard with charts per repo, or show it off with badges.

## Features

- Hourly sync of views, clones, referrers, popular paths, stars and forks
- Release download counts and star history
- Charts for 7 days, 30 days, 90 days, a year or all time
- Filters to pick which repos are collected and which are shown
- SVG badges and cards for your READMEs and website
- One small app with a single SQLite database

## How to use

1. On GitHub, open Settings, Developer settings, Personal access tokens, Tokens (classic) and make a token with the public_repo scope.
2. Put it in GITHUB_TOKEN in the app settings and start ghstats.
3. Open ghstats from the your dashboard. The first sync runs at start, then every hour.

## Before you install

ghstats needs a GitHub personal access token: make a classic token with the `public_repo` scope (or `repo` for private repos too) and paste it into `GITHUB_TOKEN` before you install, or the app won't start. The dashboard has no sign-in, so anyone who can reach it can see your stats. The app starts in a few seconds.
