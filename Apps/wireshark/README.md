---
site: https://www.wireshark.org/
source: https://github.com/linuxserver/docker-wireshark
screenshots: [Packet capture]
keywords: [wireshark, packet capture, network analyser, pcap, sniffer, tcpdump]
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

# Wireshark

Wireshark captures network traffic and shows every packet, with filters and decoders for hundreds of protocols. This app runs Wireshark in a small Linux desktop on your home server and shows it in your browser tab. It runs on the host network with the capture rights it needs, so it sees the server's own traffic.

## Features

- Live capture from the server's network cards
- Decoders for hundreds of protocols
- Display and capture filters
- Open and save pcap files
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8238 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Pick a network card and start a capture.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the username and password. Open https://[ZIMAOS-IP-ADDRESS]:8238 and accept the browser's warning about the self-signed certificate. Plain http does not work. Files you save stay in /DATA/AppData/wireshark/config.
