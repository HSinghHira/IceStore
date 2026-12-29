---
source: https://github.com/mumble-voip/mumble
screenshots: [Client, Settings]
keywords: [voice chat, voip, gaming, team speak, TeamSpeak, Discord]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: MUMBLE_SUPERUSER_PASSWORD
    group: Admin
    default: ""
    description: >-
      Sets the SuperUser password on every start. Empty keeps
      the one made on the first start.
  - name: MUMBLE_CONFIG_WELCOMETEXT
    group: General
    default: ""
    description: >-
      Message shown when someone connects.
  - name: MUMBLE_CONFIG_USERS
    group: General
    default: "100"
    description: >-
      Most people online at once.
  - name: MUMBLE_CONFIG_BANDWIDTH
    group: General
    default: "558000"
    description: >-
      Most bandwidth per person, in bits per second.
  - name: MUMBLE_CONFIG_REGISTERNAME
    group: General
    default: ""
    description: >-
      Name of the root channel.
  - name: MUMBLE_CONFIG_OPUSTHRESHOLD
    group: Audio
    default: "0"
    description: >-
      Percent of people who must support Opus before it is
      used.
  - name: MUMBLE_CONFIG_ALLOWHTML
    group: General
    default: "true"
    description: >-
      false stops HTML in messages and comments.
  - name: MUMBLE_CONFIG_SENDVERSION
    group: Privacy
    default: "true"
    description: >-
      false hides the server version from clients.
  - name: MUMBLE_VERBOSE
    group: Advanced
    default: "false"
    description: >-
      true logs more detail.
---

# Mumble Server

Mumble is an open-source voice chat program with very low latency and clear sound, popular with gamers, clubs and teams. This is the server (Murmur): run it on your ZimaOS and connect with the free Mumble app on Windows, macOS, Linux, Android (Mumla) or iOS. Make channels, set who may speak where, and keep every conversation on your own server, encrypted.

## Features

- Very low latency, high-quality Opus voice
- Channels, sub-channels and links
- Access control lists and groups
- Encrypted connections with certificates
- Positional audio for games
- Free clients for every platform

## How to use

1. Open the app's logs and copy the SuperUser password (line Password for 'SuperUser' set to).
2. In the Mumble app, add a server: address = your ZimaOS IP, port 7200.
3. Connect as SuperUser to make channels, or as any name to chat.

## Before you install

The SuperUser (admin) password is printed in the logs on the first start. Copy it then, or set MUMBLE_SUPERUSER_PASSWORD.

There is no web page: connect with the Mumble app to your ZimaOS IP on port 7200.
