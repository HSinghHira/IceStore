---
site: https://pellu.co/home-server/linux
source: https://github.com/yonikrispil/pellu-home
screenshots: [Media folders, Network, Computer]
keywords: [video, media server, phone, TV, streaming, Infuse, subtitles, home videos]
variables:
  - name: PELLU_ADVERTISE_ADDRESS
    group: Network
    default: ""
    description: >-
      The address and port the apps should use if they can not
      find the server.
---

# Pellu Home Server

Pellu Home Server shares the films and shows in the folders you choose with the Pellu apps on your phones, tablets and TV at home. Files play as they are, with seeking and subtitles, or are made smaller on the server when you watch away from home. The apps find it on your network by themselves and nothing is uploaded to Pellu. It needs a free Pellu account.

## Features

- Your video folders in the Pellu apps for phones, tablets and TV
- Plays files as they are, with seeking and subtitles
- Smaller copies on the fly for slow connections
- Found on your home network through Bonjour
- Videos sent from phones saved to a folder you choose
- A settings page with a password and 30 languages

## How to use

1. Open the app's log in ZimaOS and copy the setup code.
2. Open http://[ZIMAOS-IP-ADDRESS]:8627/admin and type the setup code, then choose a password.
3. Add your video folders from /media.
4. Choose Link to account and type the code shown in your account at pellu.co.

## Before you install

Pellu uses the host network so the apps can find it. Port 8627 must be free on your ZimaOS. Your /DATA/Media folder appears as /media/video, read only. More settings are in the Variables tab; add them in the app settings.
