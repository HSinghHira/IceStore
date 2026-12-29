---
site: https://pi-hole.net
source: https://github.com/pi-hole/pi-hole
screenshots: [Dashboard, Domains, Groups, DHCP]
keywords: [ad blocker, dns, dns server, tracker blocking, privacy, AdGuard]
services:
  - { name: Web page, path: /admin/, icon: globe }
variables:
  - name: FTLCONF_webserver_api_password
    group: Web page
    default: ""
    description: >-
      Your own password for the web page. Leave it out to keep the random one Pi-hole made on first start (shown in the logs). Never add it with an empty value: that turns the password off.
  - name: FTLCONF_dns_upstreams
    group: DNS
    default: "8.8.8.8;8.8.4.4"
    description: >-
      The DNS servers Pi-hole asks for names it doesn't block, separated by semicolons, like 1.1.1.1;1.0.0.1. You can also change them on the Settings > DNS page.
  - name: FTLCONF_dns_dnssec
    group: DNS
    default: "false"
    description: >-
      Set to true to check DNSSEC signatures on answers.
  - name: FTLCONF_dns_revServers
    group: DNS
    default: ""
    description: >-
      Conditional forwarding, so the query log shows device names from your router, like true,192.168.1.0/24,192.168.1.1,lan.
  - name: FTLCONF_dns_hosts
    group: DNS
    default: ""
    description: >-
      Your own local DNS records, separated by semicolons, like 192.168.1.20 nas.lan;192.168.1.30 printer.lan.
  - name: FTLCONF_webserver_interface_theme
    group: Web page
    default: "default-auto"
    description: >-
      The web page theme: default-auto, default-light, default-dark, default-darker or high-contrast.
  - name: FTLCONF_webserver_session_timeout
    group: Web page
    default: "1800"
    description: >-
      Seconds before you are signed out of the web page when you are not using it.
  - name: FTLCONF_misc_privacylevel
    group: Privacy
    default: "0"
    description: >-
      How much the query log keeps: 0 shows everything, 1 hides domains, 2 hides domains and devices, 3 keeps nothing.
  - name: FTLCONF_database_maxDBdays
    group: Privacy
    default: "91"
    description: >-
      How many days of queries the long-term database keeps.
  - name: FTLCONF_dhcp_active
    group: DHCP
    default: "false"
    description: >-
      Set to true to let Pi-hole hand out IP addresses. It also needs host networking and port 67; most people leave this to the router.
  - name: FTLCONF_ntp_ipv4_active
    group: Other
    default: "true"
    description: >-
      Set to false to turn off Pi-hole's own time server.
---

# Pi-hole

Pi-hole is a DNS sinkhole: it answers your devices' DNS questions and quietly drops the ones for ads, trackers and bad sites. Point your router at it and every phone, TV and laptop at home is covered, with no app to install on them.

## Features

- Blocks ads and trackers for the whole network
- Block lists, allow lists and your own rules, with groups per device
- Live query log and long-term statistics
- Local DNS records for your own devices
- Optional DHCP server and conditional forwarding
- Command line and REST API

## How to use

1. Open the app's logs and copy the password from the line "assigning random password".
2. Open `http://[ZIMAOS-IP-ADDRESS]:7281/admin` and sign in.
3. Set your router's DNS server to your server's IP, or set it on one device first to test.

## Before you install

Pi-hole needs port 53 for DNS, so stop any other DNS app first (like AdGuard Home or KyDNS), or the install fails. There is no default login: on the first start Pi-hole makes a random password and prints it in the app's logs ("assigning random password"). It is saved in `/DATA/AppData/pi-hole/etc-pihole/pihole.toml` and kept across restarts; to pick your own, add `FTLCONF_webserver_api_password` with a value in the app settings (never empty, which turns the password off), or run `pihole setpassword` in the app's terminal. Every Pi-hole setting can also be set as an `FTLCONF_` variable (the Variables tab lists the common ones); a setting given that way is locked on the web page. DHCP (67), NTP (123) and HTTPS (443) are not published. The app is ready about 20 seconds after it starts.
