---
site: https://trac.streamboard.tv/oscam
source: https://github.com/linuxserver/docker-oscam
keywords: [oscam, softcam, smart card, conditional access, tvheadend, satellite tv]
---

# OSCam

OSCam is a softcam: it reads your own TV subscription smart card in a card reader and lets TV software on your network such as Tvheadend use it. You set it up in its web page.

## Features

- Reads smart cards in USB readers
- Serves Tvheadend and other clients
- Web page for setup and status
- Many protocols
- Detailed logs

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8245.
2. Pass your card reader to the container in the app settings.
3. Set up readers and users in the web page.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8245 after installing. The web page has no password at first. Set httpuser and httppwd in oscam.conf, in /DATA/AppData/oscam/config. Pass your card reader to the container in the app settings (devices: /dev/ttyUSB0).
