---
site: https://github.com/Tanq16/local-content-share
source: https://github.com/Tanq16/local-content-share
screenshots: [Dark mode, Light mode]
keywords: [share, clipboard, files, snippets, LAN, notepad, AirDrop, Snapdrop, PairDrop]
services:
  - { name: Web page, path: /, icon: globe }
---

# Local Content Share

Local Content Share is a simple place to move things between your phone, laptop and other devices at home. Paste a snippet of text, drop files, save links or write in a shared Markdown notepad, then open the same page on another device to pick them up. Items can expire on their own after an hour, a few hours or a day. It is a small Go program with no database and no accounts.

## Features

- Share text snippets, links and files between devices
- Drag and drop several files at once
- A shared Markdown notepad with preview
- Items that expire on their own
- Light and dark mode, works on phones and as an installable web app
- No database and no accounts

## How to use

1. Open Local Content Share on one device and paste text, add a link or drop files.
2. Open the same address on another device to copy or download them.
3. Pick an expiry time if you want an item to disappear later.

## Before you install

Local Content Share has **no sign-in**: everyone who can reach port 7942 can see, download and delete what is shared there. Use it only on your home network.
