---
source: https://github.com/TheWicklowWolf/Lidify
keywords: [music discovery, recommendations, lidarr, last.fm, artists]
screenshots: [Start page]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: last_fm_api_key
    group: Last.fm
    default: ""
    description: >-
      Your Last.fm API key.
  - name: last_fm_api_secret
    group: Last.fm
    default: ""
    description: >-
      Your Last.fm API secret.
  - name: lidarr_address
    group: Lidarr
    default: ""
    description: >-
      Lidarr's address, like http://[ZIMAOS-IP-ADDRESS]:6829. Also
      settable in the app.
  - name: lidarr_api_key
    group: Lidarr
    default: ""
    description: >-
      Lidarr's API key. Also settable in the app.
  - name: root_folder_path
    group: Lidarr
    default: "/data/media/music/"
    description: >-
      The music root folder as Lidarr sees it.
  - name: quality_profile_id
    group: Lidarr
    default: "1"
    description: >-
      Lidarr quality profile for added artists.
  - name: metadata_profile_id
    group: Lidarr
    default: "1"
    description: >-
      Lidarr metadata profile for added artists.
  - name: search_for_missing_albums
    group: Lidarr
    default: "False"
    description: >-
      True makes Lidarr search for albums when an artist is added.
  - name: lidarr_api_timeout
    group: Lidarr
    default: "120"
    description: >-
      Seconds to wait for Lidarr.
  - name: fallback_to_top_result
    group: Matching
    default: "False"
    description: >-
      True uses the top result when no exact match is found.
  - name: dry_run_adding_to_lidarr
    group: Matching
    default: "False"
    description: >-
      True shows what would be added without adding it.
  - name: auto_start
    group: Schedule
    default: "False"
    description: >-
      True starts finding suggestions when the app starts.
  - name: auto_start_delay
    group: Schedule
    default: "60"
    description: >-
      Seconds to wait before an automatic start.
---

# Lidify

Lidify suggests new music. Pick artists from your Lidarr library and it finds similar artists on Last.fm, with pictures and short bios, and adds the ones you choose to Lidarr in one click.

## Features

- Suggestions based on the artists already in Lidarr
- Similar artists from Last.fm with genres, pictures and bios
- Add an artist to Lidarr in one click, optionally searching for albums
- Light and dark theme

## How to use

1. Make a free Last.fm API account and put the key and secret in the app settings.
2. Open Lidify, enter your Lidarr address and API key in its settings.
3. Pick artists, press Start and add the suggestions you like.

## Before you install

- **You need a Last.fm API key and secret** (free, from last.fm/api/account/create). Add them in the app settings as `last_fm_api_key` and `last_fm_api_secret`.
- **Lidarr:** enter its address (Lidarr from IceStore is http://[ZIMAOS-IP-ADDRESS]:6829) and API key in Lidify's settings, or set `lidarr_address` and `lidarr_api_key`.
- **There is no login.** Anyone who can open the page can add artists to Lidarr; keep it on your home network.
- Spotify no longer works (upstream note); Lidify uses Last.fm.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

Lidify is at http://[ZIMAOS-IP-ADDRESS]:7127.
