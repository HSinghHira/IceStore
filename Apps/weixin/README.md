---
site: https://weixin.qq.com/
source: https://github.com/linuxserver/docker-weixin
keywords: [weixin, wechat, chat, messaging, tencent]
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
      The password. Leave it out to use the one made on first start, shown
      in the CREDENTIALS box.
  - name: LC_ALL
    group: Desktop
    default: ""
    description: >-
      The desktop language, like de_DE.UTF-8 or fr_FR.UTF-8.
---

# Weixin

Weixin, also called WeChat, is Tencent's messaging app for chats, calls, groups and payments. This app runs the Linux desktop version of Weixin on your home server and shows it in a browser tab, so you can stay signed in and chat from any computer or tablet.

## Features

- Chats, groups and files
- Stays signed in on your home server
- Sign in by scanning a QR code with your phone
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8517 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Scan the QR code with Weixin on your phone to sign in.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8517` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
