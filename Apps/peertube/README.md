---
site: https://joinpeertube.org
source: https://github.com/Chocobozzz/PeerTube
screenshots: [Video page]
keywords: [video, video hosting, streaming, live streaming, fediverse, activitypub, federation, YouTube, Vimeo, Twitch]
services:
  - { name: Web App, path: /, icon: globe }
  - { name: Administration, path: /admin, icon: server }
variables:
  - name: PEERTUBE_SECRET
    group: Server
    default: ""
    description: >-
      PeerTube's secret. Leave it out: each install makes its own on first
      start and keeps it in /db/secrets.env. Don't change it afterwards.
  - name: PT_INITIAL_ROOT_PASSWORD
    group: Server
    default: ""
    description: >-
      The root password to use on the very first start. Leave it out and one
      is made for you and printed in the log.
  - name: PEERTUBE_TRUST_PROXY
    group: Server
    default: '["loopback", "linklocal", "uniquelocal"]'
    description: >-
      The reverse proxies whose client address PeerTube believes, as a JSON
      list.
  - name: PEERTUBE_LOG_LEVEL
    group: Server
    default: info
    description: >-
      How much the log says: debug, info, warn or error.
  - name: PEERTUBE_INSTANCE_NAME
    group: Instance
    default: PeerTube
    description: >-
      The name of your PeerTube, shown in the header and in emails.
  - name: PEERTUBE_INSTANCE_SHORT_DESCRIPTION
    group: Instance
    default: ""
    description: >-
      One line about your PeerTube.
  - name: PEERTUBE_SIGNUP_ENABLED
    group: Sign-up and users
    default: "false"
    description: >-
      Set to true to let people make their own accounts.
  - name: PEERTUBE_SIGNUP_LIMIT
    group: Sign-up and users
    default: "10"
    description: >-
      The most accounts people may make themselves; -1 for no limit.
  - name: PEERTUBE_SIGNUP_REQUIRES_APPROVAL
    group: Sign-up and users
    default: "true"
    description: >-
      Set to false so new accounts work without a moderator's approval.
  - name: PEERTUBE_SIGNUP_REQUIRES_EMAIL_VERIFICATION
    group: Sign-up and users
    default: "false"
    description: >-
      Set to true so new users must confirm their email (needs SMTP).
  - name: PEERTUBE_USER_VIDEO_QUOTA
    group: Sign-up and users
    default: "-1"
    description: >-
      How much each new user may upload, in bytes, like 10737418240 for
      10 GB. -1 means no limit.
  - name: PEERTUBE_TRANSCODING_ENABLED
    group: Videos
    default: "true"
    description: >-
      Set to false to keep only the uploaded file, without other sizes.
  - name: PEERTUBE_TRANSCODING_THREADS
    group: Videos
    default: "1"
    description: >-
      How many CPU threads each transcoding job may use.
  - name: PEERTUBE_TRANSCODING_ORIGINAL_FILE_KEEP
    group: Videos
    default: "false"
    description: >-
      Set to true to keep the original upload next to the transcoded files.
  - name: PEERTUBE_IMPORT_VIDEOS_HTTP
    group: Videos
    default: "false"
    description: >-
      Set to true to let users import videos from a link.
  - name: PEERTUBE_IMPORT_VIDEOS_TORRENT
    group: Videos
    default: "false"
    description: >-
      Set to true to let users import videos from a torrent or magnet link.
  - name: PEERTUBE_LIVE_ENABLED
    group: Live
    default: "false"
    description: >-
      Set to true to allow live streams. OBS then streams to
      rtmp://[ZIMAOS-IP-ADDRESS]:7339/live.
  - name: PEERTUBE_LIVE_ALLOW_REPLAY
    group: Live
    default: "true"
    description: >-
      Set to false so live streams are not saved as videos afterwards.
  - name: PEERTUBE_LIVE_RTMP_PUBLIC_HOSTNAME
    group: Live
    default: ""
    description: >-
      The host name streamers use for RTMP, if it is not PUBLIC_URL's.
  - name: PEERTUBE_SMTP_HOSTNAME
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server, like smtp.example.com. Without it PeerTube sends no
      email (password resets, notifications).
  - name: PEERTUBE_SMTP_PORT
    group: Email (SMTP)
    default: "465"
    description: >-
      The mail server port.
  - name: PEERTUBE_SMTP_USERNAME
    group: Email (SMTP)
    default: ""
    description: >-
      The mail server user name.
  - name: PEERTUBE_SMTP_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      The mail server password.
  - name: PEERTUBE_SMTP_TLS
    group: Email (SMTP)
    default: "true"
    description: >-
      Set to false for a mail server without TLS on connect (port 587 or 25).
  - name: PEERTUBE_SMTP_DISABLE_STARTTLS
    group: Email (SMTP)
    default: "false"
    description: >-
      Set to true to turn off STARTTLS.
  - name: PEERTUBE_SMTP_FROM
    group: Email (SMTP)
    default: ""
    description: >-
      The sender address, like peertube@example.com.
  - name: PEERTUBE_FEDERATION_ENABLED
    group: Federation
    default: "true"
    description: >-
      Set to false to keep your PeerTube to itself, with no links to other
      servers.
  - name: PEERTUBE_FOLLOWERS_INSTANCE_MANUAL_APPROVAL
    group: Federation
    default: "false"
    description: >-
      Set to true to approve each server that wants to follow yours.
  - name: PEERTUBE_OBJECT_STORAGE_ENABLED
    group: Object storage
    default: "false"
    description: >-
      Set to true to keep videos in S3-compatible storage. See upstream's
      docs for the bucket settings (PEERTUBE_OBJECT_STORAGE_*).
---

# PeerTube

PeerTube is a free video platform you host yourself, made by the French non-profit Framasoft. Upload and share videos, run live streams and build channels and playlists, without ads or tracking. With a domain and https, your PeerTube can follow other PeerTube servers and share videos with them and with Mastodon across the fediverse.

This IceStore version runs PeerTube with PostgreSQL 17 and Redis inside, in one container.

## Features

- Upload videos; PeerTube makes every size and HLS streams for smooth playback
- Live streaming from OBS or other apps on the RTMP port, with replays
- Channels, playlists, comments, subtitles, chapters and storyboards
- Import videos from a link (yt-dlp) or a torrent, once turned on
- Users, upload quotas, moderation, blocklists and plugins
- Follow other PeerTube servers, and be followed from Mastodon

## How to use

1. Before the first start, set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7338` with your ZimaOS IP filled in.
2. Open the app's log and copy the root password from the CREDENTIALS box.
3. Open your `PUBLIC_URL` and sign in as `root`.
4. Go to Administration, Configuration to name your instance and choose who may sign up.
5. Click Publish to upload your first video.

## Before you install

**Set `PUBLIC_URL` first.** PeerTube saves its address with every account, channel and video, so it must be the address people open it at: `http://[ZIMAOS-IP-ADDRESS]:7338` with your real ZimaOS IP, or `https://video.example.com` when a reverse proxy with your domain points at port 7338. Until it is set, the app shows a page that asks for it and PeerTube doesn't start. If you change it later, the app moves your accounts and videos to the new address on the next start (upstream's `update-host` script; this works only while your PeerTube follows no other servers).

The root password is made on the first start and shown in the app's log in a CREDENTIALS box; it is also saved in `/DATA/AppData/peertube/db/.root_password`. Each install also makes its own PeerTube secret and database password in `/DATA/AppData/peertube/db/secrets.env`. Back up both `db` and `data`.

Federation with other servers needs a domain with https; on plain http with an IP, PeerTube works on your home network only. Email (password resets, notifications) needs an SMTP server: add the `PEERTUBE_SMTP_*` settings. Live streaming is off until you turn it on in Administration (or with `PEERTUBE_LIVE_ENABLED`); OBS streams to `rtmp://[ZIMAOS-IP-ADDRESS]:7339/live` with the stream key from the live video's page. Transcoding uses a lot of CPU; the app may use up to 4 GB of memory. PeerTube has over 400 settings: the Variables tab lists the common ones, upstream's [list](https://github.com/Chocobozzz/PeerTube/blob/develop/support/docker/production/config/custom-environment-variables.yaml) has the rest. A setting given as a variable can't be changed in Administration, Configuration; leave it out to change it there.
