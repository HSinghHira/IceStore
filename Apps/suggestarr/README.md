---
site: https://github.com/giuseppe99barchetta/SuggestArr
source: https://github.com/giuseppe99barchetta/SuggestArr
screenshots: [Home, Requests, AI search, Jobs]
keywords: [recommendations, Jellyfin, Plex, Emby, Seerr, Radarr, Sonarr, arr, TMDb]
---

# SuggestArr

SuggestArr looks at what each person watches on Jellyfin, Plex or Emby, finds similar films and shows on TMDb and sends them as requests to Seerr, or straight to Radarr and Sonarr. You can approve suggestions first, run jobs on a schedule, import lists and search with plain words through an AI model.

## Features

- Recommendations from each user's watch history on Jellyfin, Plex or Emby
- Requests to Seerr, or straight to Radarr and Sonarr
- Approval queue before anything is requested
- Scheduled jobs for discovery, recommendations, Trakt and public lists
- AI search in plain words with any OpenAI-compatible model
- SQLite, PostgreSQL or MySQL, with users and roles

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8586 in your browser.
2. Follow the setup wizard and make the admin account.
3. Add your TMDb API key, your media server and Seerr or Radarr and Sonarr.
4. Open Jobs and create your first recommendation job.

## Before you install

You need a free TMDb API key. Get one at https://www.themoviedb.org/settings/api Use your ZimaOS address for the other apps, not localhost.
