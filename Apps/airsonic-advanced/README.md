---
site: https://github.com/airsonic-advanced/airsonic-advanced
source: https://github.com/linuxserver/docker-airsonic-advanced
screenshots: [Library]
keywords: [airsonic, subsonic, music server, music streaming, podcasts, spotify]
variables:
  - name: CONTEXT_PATH
    group: Web
    default: ""
    description: >-
      A sub-path to serve Airsonic under, like /airsonic, for a reverse
      proxy.
  - name: JAVA_OPTS
    group: Advanced
    default: ""
    description: >-
      Extra Java options, like -Xmx700m to change the memory limit.
---

# Airsonic-Advanced

Airsonic-Advanced is a free music streaming server. It reads your music folder, shows it by artist and album in a web player, and streams to phones through any Subsonic app, with podcasts, playlists and many users.

## Features

- Web player for your music library
- Works with Subsonic apps on phones
- Playlists, podcasts and internet radio
- Many users with their own rights
- Transcodes on the fly

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8239.
2. Sign in as admin with password admin, then change the password straight away.
3. Add /music as a music folder in Settings.
4. Put your music in /DATA/Media/Music.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8239 right after installing. Sign in as admin with the password admin. Change that password at once in Settings, Users. Put your music in /DATA/Media/Music.
