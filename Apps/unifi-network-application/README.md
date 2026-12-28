---
site: https://ui.com/download/releases/network-server
source: https://github.com/linuxserver/docker-unifi-network-application
keywords: [unifi, ubiquiti, unifi controller, network controller, wifi, access points, cloud key, networking]
variables:
  - name: MEM_LIMIT
    group: Java
    default: "1024"
    description: >-
      The most memory UniFi may use, in MB.
  - name: MEM_STARTUP
    group: Java
    default: ""
    description: >-
      The memory UniFi starts with, in MB.
---

# UniFi Network Application

The UniFi Network Application (once called the UniFi Controller) is Ubiquiti's software for adopting, setting up and watching UniFi access points, switches and gateways. This app runs it with its MongoDB database inside, so it is one app with one folder and you don't need a Cloud Key.

## Features

- Adopt and set up UniFi access points, switches and gateways
- Wi-Fi networks, VLANs and firewall rules
- Client and traffic statistics
- Firmware updates and backups
- MongoDB built in, no extra app needed

## How to use

1. Install the app and wait a few minutes for the first start.
2. Open https://[ZIMAOS-IP-ADDRESS]:8538, accept the certificate warning, and follow the setup to make your admin account.
3. Adopt devices: in UniFi, under Settings, System, Advanced, set the Inform Host to your ZimaOS IP. For devices it does not find, SSH into each one and run set-inform http://[ZIMAOS-IP-ADDRESS]:8539/inform

## Before you install

The first start can take several minutes while the database is set up. Open the https address and accept the warning about the self-signed certificate. Devices check in on port 8539, not 8080. Set the Inform Host to your ZimaOS IP in UniFi, and use set-inform http://<your ZimaOS IP>:8539/inform for devices it does not find on its own. Moving from another controller? Restore your backup file in the setup.
