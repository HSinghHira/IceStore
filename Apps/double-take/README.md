---
site: https://github.com/jakowenko/double-take
source: https://github.com/jakowenko/double-take
screenshots: [Matches]
keywords: [double take, face recognition, frigate, compreface, home assistant, cameras]
---

# Double Take

Double Take adds face recognition to your camera system. It takes snapshots from Frigate events, sends them to a detector such as CompreFace, DeepStack or CodeProject.AI, and tells Home Assistant through MQTT who it saw.

## Features

- Works with Frigate events
- CompreFace, DeepStack and CodeProject.AI detectors
- Train faces from the web page
- MQTT for Home Assistant
- Notifications with snapshots

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8300.
2. Edit the config in the web page with your Frigate, MQTT and detector addresses.
3. Train faces with a few photos of each person.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8300 after installing and fill in the config there. You need Frigate and a face detector such as CodeProject.AI or CompreFace.
