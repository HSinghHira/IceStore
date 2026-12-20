---
site: https://github.com/Sathvik-Rao/ClipCascade
source: https://github.com/Sathvik-Rao/ClipCascade
keywords: [clipboard, clipboard sync, copy paste, sync]
variables:
  - name: CC_SIGNUP_ENABLED
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true to show a sign-up page so others can make their own account.
  - name: CC_MAX_USER_ACCOUNTS
    group: Sign-up and accounts
    default: "-1"
    description: >-
      Most accounts the server allows. -1 means no limit.
  - name: CC_ACCOUNT_PURGE_TIMEOUT_SECONDS
    group: Sign-up and accounts
    default: "-1"
    description: >-
      Delete accounts not used for this many seconds. -1 keeps them forever.
  - name: CC_SESSION_TIMEOUT
    group: Sign-up and accounts
    default: "525960m"
    description: >-
      How long a sign-in lasts, like 525960m for a year.
  - name: CC_SESSION_PERSISTENCE_ENABLED
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true to keep devices signed in when the server restarts.
  - name: CC_CAPTCHA_DIFFICULTY_PERCENT
    group: Sign-up and accounts
    default: "100"
    description: >-
      How hard the sign-in picture puzzle is, from 0 (easiest) to 100.
  - name: CC_MAX_MESSAGE_SIZE_IN_BYTES
    group: Sync
    default: "0"
    description: >-
      Largest clipboard item in bytes. Above 0, it replaces CC_MAX_MESSAGE_SIZE_IN_MiB.
  - name: CC_P2P_ENABLED
    group: Sync
    default: "false"
    description: >-
      Set to true so devices send items straight to each other, with no size
      limit. Some networks block this.
  - name: CC_P2P_STUN_URL
    group: Sync
    default: "stun:stun.l.google.com:19302"
    description: >-
      The STUN server peer-to-peer mode uses to find each device.
  - name: CC_ALLOWED_ORIGINS
    group: Sync
    default: ""
    description: >-
      Addresses allowed to connect, like https://clip.example.com. Empty allows all.
  - name: CC_MAX_ATTEMPTS_PER_IP
    group: Sign-in protection
    default: "30"
    description: >-
      Failed sign-ins from one address before it is blocked for a while.
  - name: CC_MAX_UNIQUE_IP_ATTEMPTS
    group: Sign-in protection
    default: "15"
    description: >-
      Failed sign-ins to one account, from different addresses, before it is blocked.
  - name: CC_LOCK_TIMEOUT_SECONDS
    group: Sign-in protection
    default: "60"
    description: >-
      Seconds a block lasts. It grows with each new block.
  - name: CC_SERVER_LOGGING_LEVEL
    group: Logs
    default: "INFO"
    description: >-
      TRACE, DEBUG or INFO.
---

# ClipCascade

ClipCascade keeps the clipboard of your computers and phones in step. Copy text, a picture or a file on one device and it is ready to paste on the others. With encryption on, items are locked on your devices before they are sent, so the server can't read them.

## Features

- Syncs text, pictures and files between Windows, macOS, Linux and Android
- End-to-end encryption, set on each device
- Several users, each with their own devices
- Peer-to-peer mode for large files
- Brute-force protection on the sign-in page

## How to use

1. Open the app and sign in with `admin` / `admin123`.
2. Change that password at once in the web page.
3. Install the ClipCascade app on each computer and phone, and sign in with the server address `http://[ZIMAOS-IP-ADDRESS]:7313` and the same account.

## Before you install

ClipCascade starts with a well-known login, `admin` / `admin123`. Sign in at `http://[ZIMAOS-IP-ADDRESS]:7313` right after installing and change the password. The device apps are on the [releases page](https://github.com/Sathvik-Rao/ClipCascade/releases); give each one the server address `http://[ZIMAOS-IP-ADDRESS]:7313`. `CC_MAX_MESSAGE_SIZE_IN_MiB` (1 MiB) limits how big a copied item can be; raise it for pictures and files. Sign-up, peer-to-peer mode and sign-in protection are in the Variables tab and are added in the app settings. The first start takes about half a minute.
