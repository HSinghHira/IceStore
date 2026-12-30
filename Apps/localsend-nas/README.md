---
source: https://github.com/alexindigo/localsend-nas
keywords: [LocalSend, AirDrop, file sharing, transfer, send files, LAN, Snapdrop, PairDrop]
variables:
  - name: LOCALSEND_NAS_READ_ONLY
    group: Receiving
    default: "0"
    description: >-
      Set 1 to only send and never receive files.
---

# LocalSend NAS

LocalSend NAS makes your server a LocalSend device. Browse your folders in the web page, pick files, choose a phone or computer that runs LocalSend and the server sends them straight there, with no laptop in between. Others can send files to the server too, and you accept them into a folder of your choice.

## Features

- Shows up on LocalSend devices
- Send files from your folders
- Receive files into a folder
- Accept or decline each transfer
- Drop box for automatic receiving
- No cloud, all on your network

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8762.
2. Pick files, then a LocalSend device found on your network.
3. Send them, or accept files others send to ZimaOS.

## Before you install

It uses the host network so other LocalSend devices can find it, and port 53317 on ZimaOS must be free. The page has no sign-in and can read and write all of /DATA. Keep it on your home network. More settings are in the Variables tab; add them in the app settings.
