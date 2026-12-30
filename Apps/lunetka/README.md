---
site: https://lunetka.com
source: https://github.com/oskar-stierand/lunetka
screenshots: [Network map, Device details, Network review, Weekly summary]
keywords: [network map, topology, monitoring, Tailscale, uptime, homelab, ping, LibreNMS]
variables:
  - name: HA_URL
    group: Home Assistant
    default: ""
    description: >-
      Home Assistant address. You can also set it in Settings.
  - name: HA_TOKEN
    group: Home Assistant
    default: ""
    description: >-
      Home Assistant long-lived access token.
  - name: TRUENAS_URL
    group: TrueNAS
    default: ""
    description: >-
      TrueNAS address.
  - name: TRUENAS_KEY
    group: TrueNAS
    default: ""
    description: >-
      TrueNAS API key.
  - name: LUNETKA_ALLOWED_HOSTS
    group: Network
    default: ""
    description: >-
      Host names allowed behind a reverse proxy separated by
      commas.
---

# LuNetka

LuNetka draws your network as a tree, from the internet line through your router, switches and access points to every device, with the link type and speed on each line. It checks every device on a schedule and shows online, down or unknown, its history and its open ports. Devices on your Tailscale tailnet appear in their own group, and a weekly summary tells you in plain words what went wrong.

## Features

- Network map drawn as a tree with cable, fiber, Wi-Fi and Tailscale links
- Live checks by ping, HTTP, Tailscale, Home Assistant or TrueNAS
- Device search on your network and in your tailnet
- History, measured speeds and open ports for each device
- Network review and weekly summary in plain words, with alerts
- Setup wizard in 12 languages and a YAML file you can back up

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8607 in your browser.
2. Pick your language, name your network and choose the admin password.
3. Choose Find devices to scan your network, or add devices by hand.
4. Place each device under the router or switch it is plugged into.

## Before you install

LuNetka uses the host network so it can scan your home network. Port 8607 must be free on your ZimaOS. Forgot the password? Choose Forgot password and read the reset code in the app's log. More settings are in the Variables tab; add them in the app settings.
