---
site: https://bambuddy.cool
source: https://github.com/maziggy/bambuddy
screenshots: [Printers, Archives, Print queue, Projects]
keywords: [3D printing, Bambu Lab, printer farm, print queue, AMS, time-lapse, OrcaSlicer, Bambu Handy]
---

# Bambuddy

Bambuddy is a home for your Bambu Lab 3D printers. It talks to them over your own network in LAN mode, shows each printer with its camera, AMS slots and temperatures, and keeps an archive of every print with its 3MF, photos and time-lapse. Queue and schedule prints, track your spools, and send files from your slicer to Bambuddy as if it were a printer.

## Features

- Live printer cards with camera, AMS slots, temperatures and controls
- Archive of every print with 3MF files, photos and time-lapse videos
- Print queue with scheduling, preheat and smart plug power off
- Projects, spool tracking, statistics and maintenance reminders
- Virtual printer so Bambu Studio and OrcaSlicer send prints to Bambuddy
- MakerWorld import, notifications and optional user accounts

## How to use

1. Turn on LAN mode on your printer and note its IP address, serial number and access code.
2. Open http://[ZIMAOS-IP-ADDRESS]:8602 in your browser.
3. Click Add Printer and type in the IP address, serial number and access code.
4. In Settings, turn on Authentication and make your admin account.

## Before you install

Bambuddy uses the host network so it can find printers and act as a virtual printer. Port 8602 must be free on your ZimaOS. Sign-in is off until you turn on Authentication in Settings. Do that before others on your network find the page.
