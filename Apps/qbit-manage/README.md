---
site: https://github.com/StuffAnthings/qbit_manage
source: https://github.com/StuffAnthings/qbit_manage
keywords: [qbit_manage, qbittorrent, torrents, automation, seeding, cleanup]
variables:
  - name: QBT_SCHEDULE
    group: Schedule
    default: "1440"
    description: >-
      Minutes between runs.
  - name: QBT_CAT_UPDATE
    group: Commands
    default: "false"
    description: >-
      Update categories.
  - name: QBT_TAG_UPDATE
    group: Commands
    default: "false"
    description: >-
      Tag torrents by tracker.
  - name: QBT_REM_UNREGISTERED
    group: Commands
    default: "false"
    description: >-
      Remove unregistered torrents.
  - name: QBT_REM_ORPHANED
    group: Commands
    default: "false"
    description: >-
      Remove files no torrent uses.
  - name: QBT_SHARE_LIMITS
    group: Commands
    default: "false"
    description: >-
      Apply share limits.
---

# qbit_manage

qbit_manage keeps a qBittorrent client tidy. It tags torrents by tracker, sets share limits, removes unregistered and orphaned torrents, moves finished ones to a recycle bin and more, on a schedule. Its web page lets you edit the config and run commands.

## Features

- Tags torrents by tracker
- Share limits by tag or category
- Removes unregistered and orphaned torrents
- Recycle bin for removed files
- Web page to edit the config and run commands

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8197.
2. Edit the config: set your qBittorrent address, username and password.
3. Run the commands you want, or let the schedule run them.

## Before you install

Start the installation. It is ready in a few seconds. In the web page, set your qBittorrent address and login in the config. It starts in dry-run mode, so it changes nothing until you turn dry run off.
