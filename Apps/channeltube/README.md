---
source: https://github.com/TheWicklowWolf/ChannelTube
keywords: [youtube, videos, downloader, channels, youtube archive]
screenshots: [Dark theme, Light theme]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: video_format_id
    group: Formats
    default: "137"
    description: >-
      yt-dlp video format ID (137 is 1080p MP4).
  - name: audio_format_id
    group: Formats
    default: "140"
    description: >-
      yt-dlp audio format ID (140 is M4A).
  - name: fallback_vcodec
    group: Formats
    default: "vp9"
    description: >-
      Video codec to use when the format is missing.
  - name: fallback_acodec
    group: Formats
    default: "mp4a"
    description: >-
      Audio codec to use when the format is missing.
  - name: subtitles
    group: Formats
    default: "none"
    description: >-
      none, embed or external.
  - name: subtitle_languages
    group: Formats
    default: "en"
    description: >-
      Subtitle languages, separated by commas.
  - name: include_id_in_filename
    group: Formats
    default: "false"
    description: >-
      true adds the video ID to file names.
  - name: short_video_cutoff
    group: Filters
    default: "180"
    description: >-
      Videos shorter than this many seconds are skipped.
  - name: defer_hours
    group: Filters
    default: "0"
    description: >-
      Hours to wait after a video is published before downloading
      it.
  - name: thread_limit
    group: Downloads
    default: "1"
    description: >-
      How many downloads run at once.
  - name: ytdlp_update_type
    group: Downloads
    default: "stable"
    description: >-
      stable or nightly yt-dlp updates.
  - name: verbose_logs
    group: Logs
    default: "false"
    description: >-
      true logs more.
---

# ChannelTube

ChannelTube keeps the latest videos (or audio) from YouTube channels you choose, using yt-dlp. Set how many days to keep per channel, and it downloads new uploads on a schedule and removes old ones.

## Features

- A list of channels, each with how many days of videos to keep
- Video or audio-only downloads
- Download on a schedule, clean out old videos by themselves
- Skips shorts below a length you set
- Subtitles embedded or as separate files
- Tells Plex or Jellyfin to scan when new videos arrive

## How to use

1. Open ChannelTube from the ZimaOS dashboard.
2. Add a channel with its link and how many days to keep.
3. Set the sync hours in the settings, or sync now.

## Before you install

- **Where files go:** videos in `/DATA/Media/ChannelTube/Video`, audio in `/DATA/Media/ChannelTube/Audio`. Add them as libraries in Jellyfin or Plex.
- **There is no login.** Keep it on your home network.
- If YouTube asks for a sign-in, put a `cookies.txt` exported from your browser into the `config` folder.
- Set `auto_update_hour` to keep yt-dlp current, since YouTube changes often.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

ChannelTube is at http://[ZIMAOS-IP-ADDRESS]:7128.
