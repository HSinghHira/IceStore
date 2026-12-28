---
site: https://www.wireguard.com/
source: https://github.com/linuxserver/docker-wireguard
keywords: [wireguard, vpn, remote access, vpn server, privacy, network]
variables:
  - name: INTERNAL_SUBNET
    group: Network
    default: "10.13.13.0"
    description: >-
      The VPN network. Change it only if it clashes with yours.
  - name: ALLOWEDIPS
    group: Network
    default: "0.0.0.0/0, ::/0"
    description: >-
      What devices send through the VPN. 0.0.0.0/0 sends everything; your
      home range, like 192.168.1.0/24, sends only home traffic.
  - name: PEERDNS
    group: Network
    default: "auto"
    description: >-
      The DNS server for devices, like your AdGuard Home address. auto
      uses the one in the container.
  - name: PERSISTENTKEEPALIVE_PEERS
    group: Network
    default: ""
    description: >-
      all, or a list of devices, to keep their connection open.
  - name: LOG_CONFS
    group: Logs
    default: "true"
    description: >-
      Show the QR codes in the app logs.
---

# WireGuard

WireGuard is a fast, simple and modern VPN. This app runs a WireGuard server on your home server and makes a config and QR code for each device, so your phone and laptop can reach your home network, and browse through it, from anywhere.

## Features

- A config and QR code for each device
- Fast and light
- Reach your home network from anywhere
- Use your home DNS, like AdGuard Home, on the go

## How to use

1. Forward UDP port 8527 on your router to your ZimaOS server.
2. Install the app, then open its logs to see a QR code for each device.
3. Scan the QR code with the WireGuard app on your phone, or use the file in /DATA/AppData/wireguard/config/peer_laptop.

## Before you install

Forward UDP port 8527 on your router to this server, or devices cannot connect from outside. Each device gets a QR code in the app logs and a config file in /DATA/AppData/wireguard/config. This is a VPN port, not a web page. For a web page to manage devices, use the wg-easy app instead.
