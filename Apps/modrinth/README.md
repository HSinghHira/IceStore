---
site: https://modrinth.com/app
source: https://github.com/linuxserver/docker-modrinth
screenshots: [Home, Instance]
keywords: [modrinth, minecraft, launcher, mods, modpacks, game]
variables:
  - name: CUSTOM_USER
    group: Login
    default: "zima"
    description: >-
      The username for the web desktop.
  - name: PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first start,
      shown in the CREDENTIALS box.
  - name: LC_ALL
    group: Desktop
    default: ""
    description: >-
      The desktop language, like de_DE.UTF-8 or fr_FR.UTF-8.
---

# Modrinth App

The Modrinth App is an open-source Minecraft launcher. It installs and updates mods, modpacks, resource packs and shaders from Modrinth and keeps each setup in its own instance. This app runs it on your home server, shown in a browser tab.

## Features

- Install mods and modpacks from Modrinth
- Separate instances for each setup
- Keeps mods up to date
- Fabric, Forge, Quilt and NeoForge
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8173 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Sign in with your Microsoft account, pick a modpack and play.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8173` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
