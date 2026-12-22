---
name: VeraCrypt
site: https://community.zimaspace.com/t/veracrypt-docker-with-files-intergation/9871
source: https://github.com/billyj80/veracrypt
screenshots: [Mounting a volume, The mounted volume in Files]
keywords: [encryption, encrypted volume, disk encryption, privacy, vault, TrueCrypt, BitLocker]
services:
  - { name: Volume manager, path: /, icon: globe }
variables:
  - name: VC_EXTRA
    group: VeraCrypt
    default: ""
    description: >-
      Extra options passed to VeraCrypt when it mounts a volume. Set it to
      -m=nokernelcrypto if mounting fails with loop device or mapper errors
      (slower).
  - name: ALLOW_HTTP
    group: Security
    default: "false"
    description: >-
      Set to true if you turned on Block HTTP in Settings and locked yourself
      out. It lets plain http in again until you set it back.
---

# VeraCrypt

The VeraCrypt console with a small, password-protected web page to mount and unmount encrypted VeraCrypt volume files on your box. A mounted volume shows up in the Files app under `vera-drives`, so you can use it like any other folder, and it is locked again when you unmount it or stop the app.

## Features

- Lists the volume files in `/DATA/vera-vaults`
- Mount a volume with its password and PIM, read-only if you like, and unmount it again
- Mounted volumes show in the Files app under `vera-drives`
- Works with ext4, exFAT and NTFS volumes
- Two-factor sign-in with an authenticator app, plus recovery codes
- **Block HTTP** switch, so the page only works through HTTPS (for example Tailscale Serve)
- Every volume is unmounted when the app stops

## How to use

1. Copy your VeraCrypt volume files into `/DATA/vera-vaults` with the Files app.
2. Open the app from your dashboard, or go to `http://[ZIMAOS-IP-ADDRESS]:7331`.
3. Sign in as `admin` (or your `UI_USERNAME`). The password is in `/DATA/AppData/veracrypt/data/password.txt` (open it with the Files app) and in the app log, unless you typed your own in `UI_PASSWORD`.
4. Pick a volume, type its password and mount it.
5. Open the Files app and go to `vera-drives`. Unmount when you are done.

## Before you install

The app runs privileged with your box's `/dev`, which is root-level access to your NAS: use it on your home network only and never open port 7331 to the internet. Leave `UI_PASSWORD` blank and the app makes its own random password on first start, saved in `password.txt` in the app's `data` folder and shown in the app log. Volume files go in `/DATA/vera-vaults`; unlocked volumes are mounted in `/DATA/vera-drives`, and anyone who can open that folder can read them while they are mounted. Only volume files work: whole encrypted drives and keyfiles are not supported. If mounted volumes don't show in Files, ZimaOS may have dropped the shared mount (the log says so); check it over SSH with `findmnt -T /DATA/vera-drives -o TARGET,PROPAGATION` and see upstream's SSH install. If you lose your phone and recovery codes, delete `settings.json` from the `data` folder and restart the app. It runs on amd64 (Intel/AMD) only, because upstream publishes no arm64 image. Two more settings are in the Variables tab and are added in the app settings.
