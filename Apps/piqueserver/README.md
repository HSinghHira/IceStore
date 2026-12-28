---
site: https://piqueserver.org/
source: https://github.com/piqueserver/piqueserver
screenshots: [Playing on a piqueserver map, Building in the game, Server settings in config.toml]
keywords: [ace of spades, openspades, game server, voxel, fps, multiplayer, betterspades]
variables:
  - name: ADMIN_PASSWORD
    group: Server
    default: ""
    description: >-
      Admin password for /login. Blank uses the one made on the first start.
---

# piqueserver

piqueserver is an open-source Python server for the voxel shooter Ace of Spades 0.75, played today with OpenSpades and BetterSpades. Host your own matches with capture the flag, team deathmatch or babel, your own maps and scripts, and a status page that shows the live map and players.

## Features

- Capture the flag, TDM, babel and more game modes
- Your own maps and Python scripts
- Status page with the map and player list
- Admin, moderator and guard roles
- Optional listing on the public master server
- Map rotation and voting

## How to use

1. Open the app to see the status page with the server address.
2. Start OpenSpades or BetterSpades and join aos://[ZIMAOS-IP-ADDRESS]:8413 (or use the link on the status page).
3. Type /login and the password from the CREDENTIALS box in the chat to become admin.
4. Change maps, modes and the server name in /DATA/AppData/piqueserver/data/config/config.toml and restart the app.

## Before you install

The admin password is in the CREDENTIALS box of the app log. The game uses UDP port 8413, so forward that port on your router to let friends outside your home join.
