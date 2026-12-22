---
name: Boot Stack Manager
site: https://github.com/billyj80/boot-stack-manager
source: https://github.com/billyj80/boot-stack-manager
keywords: [boot delay, startup order, systemd, timers, docker compose, health check, auto restart]
services:
  - { name: Dashboard, path: /, icon: globe }
variables:
  - name: SESSION_SECRET
    group: Security
    default: ""
    description: >-
      The secret that keeps you signed in. It is made on first start and saved
      as .session_secret in the data folder. Only set it if you want your own
      (at least 32 characters). Changing it signs everyone out.
  - name: COOKIE_SECURE
    group: Security
    default: "false"
    description: >-
      Set to true only when you open the app through HTTPS (a reverse proxy).
      With true, sign-in won't work over plain http.
  - name: ALLOW_HTTP
    group: Security
    default: "false"
    description: >-
      Set to true if you turned on Block HTTP in Settings and locked yourself
      out. It lets plain http in again until you set it back.
  - name: DOCKER_BIN
    group: Host
    default: /usr/bin/docker
    description: >-
      Where docker is on your ZimaOS box. It is written into each boot unit.
      Check it with which docker over SSH.
  - name: SCAN_DIRS
    group: Host
    default: /DATA/.casaos/apps,/DATA/AppData
    description: >-
      Folders on your box, separated by commas, that Browse searches (three
      levels deep) for compose files.
  - name: UNIT_PREFIX
    group: Host
    default: bootstack-
    description: >-
      The start of every unit name the app writes, so it never overwrites your
      own units.
  - name: UNIT_DIR
    group: Host
    default: /etc/systemd/system
    description: >-
      The folder on your box where the .service and .timer files are written.
---

# Boot Stack Manager

A small, password-protected web page that replaces hand-written systemd boot scripts. For each Docker Compose stack it makes a `.service` and `.timer` pair on your box, so the stack starts a set number of minutes after boot. Handy when an app needs a disk, a network share or another app to be ready first.

## Features

- Add a stack: **Browse** for its compose file (it looks in `/DATA/.casaos/apps` and `/DATA/AppData`) or type the path, then set the project name and the delay in minutes
- Per stack: **Start now**, **Stop**, **Logs**, turn the boot timer on or off, change the delay, **Remove**
- **Found on this host** lists boot timers you wrote by hand and imports them, turning the old timer off so the stack is not started twice
- Health check (off until you set it): every few minutes, if a container is not healthy, restart the ones it needs first (like a database and Redis), then restart it. It runs on the box as its own timer, so it keeps working when this app is stopped
- Drag cards to change their order
- Two-factor sign-in with an authenticator app, recovery codes, a block after repeated failed sign-ins and an HTTPS-only switch

## How to use

1. Open the app from your dashboard, or go to `http://[ZIMAOS-IP-ADDRESS]:7333`.
2. Sign in as `admin` (or your `MANAGER_USER`). The password is in `/DATA/AppData/boot-stack-manager/data/password.txt` (open it with the Files app) and in the app log, unless you typed your own in `MANAGER_PASSWORD`.
3. Click **Add**, **Browse** to an app's `docker-compose.yml`, and set the delay in minutes.
4. Reboot, or click **Start now**, and open **Logs** to see it run.
5. Turn on two-factor sign-in in Settings.

The timer is set for the next boot, not started at once. Changing the delay applies from the next boot. **Remove** deletes the unit files but leaves the containers alone.

## Before you install

This app needs full access to your box: it runs privileged with the host's process list (`pid: host`) and uses `nsenter` to run `systemctl`, `journalctl` and `docker` on the box itself. That is root on your ZimaOS box, so use it on your home network only and never open port 7333 to the internet. Leave `MANAGER_PASSWORD` blank and the app makes its own random password on first start, saved in `password.txt` in the app's `data` folder and shown in the app log; the session secret is made for you too. It writes units named `bootstack-<name>.service` and `.timer` to `/etc/systemd/system`, so it never overwrites your own. Seven more settings are in the Variables tab and are added in the app settings.
