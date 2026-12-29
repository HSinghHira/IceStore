---
site: https://technitium.com/dns/
source: https://github.com/TechnitiumSoftware/DnsServer
screenshots: [Dashboard, Forwarders]
keywords: [dns, dns server, ad blocker, dns over https, recursive resolver, dhcp, Pi-hole, AdGuard Home]
variables:
  - name: DNS_SERVER_ADMIN_PASSWORD
    group: Server
    default: ""
    description: >-
      The first admin password. Leave it out to get a random one, shown in
      the CREDENTIALS box in the log. Only used on the first start; after
      that, change it in the web console.
  - name: DNS_SERVER_FORWARDERS
    group: Server
    default: ""
    description: >-
      Upstream DNS servers to forward lookups to, comma separated, like
      1.1.1.1, 8.8.8.8. Leave it out to resolve names itself. Only read on
      the first start.
  - name: DNS_SERVER_FORWARDER_PROTOCOL
    group: Server
    default: "Udp"
    description: >-
      How to talk to the forwarders: Udp, Tcp, Tls, Https or Quic. Only
      read on the first start.
  - name: DNS_SERVER_RECURSION
    group: Server
    default: "AllowOnlyForPrivateNetworks"
    description: >-
      Who may use this server to look up any name: Allow, Deny,
      AllowOnlyForPrivateNetworks or UseSpecifiedNetworkACL. Only read on
      the first start.
  - name: DNS_SERVER_ENABLE_BLOCKING
    group: Blocking
    default: "false"
    description: >-
      Set to true to turn on ad blocking on the first start. You can also
      turn it on later in the web console.
  - name: DNS_SERVER_BLOCK_LIST_URLS
    group: Blocking
    default: ""
    description: >-
      Block list addresses, comma separated. Only read on the first start.
  - name: DNS_SERVER_PREFER_IPV6
    group: Server
    default: "false"
    description: >-
      Set to true to use IPv6 for lookups when it can. Only read on the
      first start.
  - name: DNS_SERVER_LOG_USING_LOCAL_TIME
    group: Logs
    default: "false"
    description: >-
      Set to true to write log times in your time zone instead of UTC.
      Only read on the first start.
---

# Technitium DNS Server

Technitium DNS Server is a full DNS server you run at home. It blocks ads and trackers for every device, answers for your own local names, and can forward your lookups over encrypted DNS so your internet provider can't read them.

## Features

- Ad and tracker blocking with block lists, for the whole network
- Your own zones and records, like nas.home or printer.lan
- Recursive resolver, or forwarding to any upstream over DNS-over-TLS, HTTPS or QUIC
- Query logs, a dashboard with stats and per-client details
- Apps for split horizon, geo answers, failover and more
- Optional DHCP server

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS. The user is admin.
2. Open Technitium DNS Server from the your dashboard and sign in.
3. Turn on blocking under Settings > Blocking, then point one device's DNS at your ZimaOS IP to test.

## Before you install

Technitium needs port 53 for DNS, so stop any other DNS app first (like AdGuard Home or Pi-hole), or the install fails. Upstream's default login is admin / admin; here every install gets its own password instead, shown in the app's logs in the box marked CREDENTIALS and saved in `/DATA/AppData/technitium-dns/config/.icestore-admin-password`. Sign in at `http://[ZIMAOS-IP-ADDRESS]:7540` and change it. The settings in the Variables tab are only read on the very first start, when Technitium makes its config; after that every setting lives in the web console. Encrypted DNS (853, 443) and DHCP (67) ports are not published; add them in the app settings if you use them. The app is ready about half a minute after it starts.
