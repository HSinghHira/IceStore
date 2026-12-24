---
site: https://misskey-hub.net
source: https://github.com/misskey-dev/misskey
keywords: [social network, microblog, Fediverse, ActivityPub, decentralized, Twitter, Mastodon, X]
services:
  - { name: Web page, path: /, icon: globe }
---

# Misskey

Misskey is a social network you run yourself. Post notes with pictures, polls and custom emoji, react to posts, follow people in timelines and chat. It can join the Fediverse to follow people on Mastodon and other servers. PostgreSQL and Redis run inside the app.

## Features

- Notes with pictures, polls, content warnings and custom emoji
- Emoji reactions, timelines, lists and antennas
- Drive for your uploaded files
- Pages, channels, clips and chat
- Talks to Mastodon and the rest of the Fediverse

## How to use

1. Set PUBLIC_URL to your ZimaOS address before you install.
2. Open Misskey right away and make the first account, which becomes the admin.
3. Open the control panel to name your server and choose who can sign up.

## Before you install

**You must set `PUBLIC_URL` first, and it cannot change later.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7793`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7793`. Open Misskey right away and make the first account, which becomes the admin. To follow people on other servers, use your own https domain behind a reverse proxy as `PUBLIC_URL` from the start.
