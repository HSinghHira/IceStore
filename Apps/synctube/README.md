---
site: https://github.com/RblSb/SyncTube
source: https://github.com/RblSb/SyncTube
keywords: [watch party, watch together, sync video, youtube, chat, playlist, cytube, Teleparty, Watch2Gether]
services:
  - { name: SyncTube, path: /, icon: globe }
  - { name: Admin setup, path: /setup, icon: server }
---

# SyncTube

SyncTube is a small watch-party server. Everyone who opens the page sees the same video at the same moment, adds videos to one shared playlist and talks in the chat. The leader controls play, pause and seeking for everybody.

## Features

- YouTube videos, shorts, streams and playlists, Twitch, Vimeo, Streamable, VK, PeerTube, raw mp4 and m3u8 links and iframes
- Leader button to play, pause and seek for everyone at once
- Play a local video while it uploads to the server
- Subtitles (vtt, srt, ass) and an extra audio track
- Chat with emotes and commands like /30 to jump 30 seconds
- Admin accounts that can lock the playlist, clear the chat and ban people

## How to use

1. Open SyncTube from your dashboard. On the first visit you see a setup page: pick an admin name and password.
2. Type a name to join the chat.
3. Paste a video link to add it to the playlist.
4. Send the page address to your friends so they can watch with you.

## Before you install

Nothing needs to be set. The first visit to `http://[ZIMAOS-IP-ADDRESS]:7466` opens the setup page where you make the admin account. Later, sign in as admin by typing that name in the chat login and entering the password.

Settings live in a file, not in variables. To change the channel name, video limits, permissions or emotes, create `config.json` in the app's `user` folder (`/DATA/AppData/synctube/user` in the Files app) with only the keys you want to change, then restart the app. For example:

```json
{
  "channelName": "Movie night",
  "totalVideoLimit": 20
}
```

Every key is listed in upstream's [default-config.json](https://github.com/RblSb/SyncTube/blob/master/default-config.json). You can also replace any page file by putting your own copy under `user/res/` (for example `user/res/css/custom.css`).

The server-side video cache (which uses yt-dlp and ffmpeg) is not part of this image.
