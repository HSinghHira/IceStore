---
site: https://github.com/passteque/gluetun
source: https://github.com/passteque/gluetun
keywords: [VPN, WireGuard, OpenVPN, proxy, Mullvad, NordVPN, ProtonVPN, kill switch, privacy]
services:
  - { name: HTTP proxy, path: /, icon: server }
variables:
  - name: SHADOWSOCKS
    group: Proxy
    default: "off"
    description: >-
      on starts the Shadowsocks server on port 7930.
  - name: SHADOWSOCKS_PASSWORD
    group: Proxy
    default: ""
    description: >-
      The Shadowsocks password. Set one when you turn it on.
  - name: HTTPPROXY_USER
    group: Proxy
    default: ""
    description: >-
      A user name the HTTP proxy asks for. Empty means no sign-in.
  - name: HTTPPROXY_PASSWORD
    group: Proxy
    default: ""
    description: >-
      The password for HTTPPROXY_USER.
  - name: SERVER_CITIES
    group: Servers
    default: ""
    description: >-
      Cities to connect to, separated by commas.
  - name: SERVER_HOSTNAMES
    group: Servers
    default: ""
    description: >-
      Exact servers to connect to.
  - name: OPENVPN_PROTOCOL
    group: OpenVPN
    default: "udp"
    description: >-
      udp or tcp.
  - name: WIREGUARD_PRESHARED_KEY
    group: WireGuard
    default: ""
    description: >-
      The preshared key, for providers that use one.
  - name: VPN_PORT_FORWARDING
    group: Ports
    default: "off"
    description: >-
      on asks the provider for a forwarded port (PIA, ProtonVPN and
      others).
  - name: FIREWALL_OUTBOUND_SUBNETS
    group: Firewall
    default: ""
    description: >-
      Your home network, like 192.168.1.0/24, so devices there stay
      reachable.
  - name: DNS_ADDRESS
    group: DNS
    default: ""
    description: >-
      Another DNS server to use instead of the built-in DNS over TLS.
  - name: BLOCK_MALICIOUS
    group: DNS
    default: "on"
    description: >-
      Block known bad sites through DNS.
  - name: BLOCK_ADS
    group: DNS
    default: "off"
    description: >-
      Block ads through DNS.
  - name: UPDATER_PERIOD
    group: Servers
    default: ""
    description: >-
      How often to refresh the server list, like 24h.
  - name: LOG_LEVEL
    group: General
    default: "info"
    description: >-
      debug, info, warning or error.
---

# Gluetun

Gluetun is a small VPN client that connects to Mullvad, NordVPN, ProtonVPN, Surfshark, Private Internet Access, Windscribe, AirVPN and many more, over WireGuard or OpenVPN. It has a kill switch so nothing leaks when the VPN drops. Use its HTTP proxy or Shadowsocks server to send any browser, phone or app on your network through the VPN.

## Features

- Over 30 VPN providers, plus any custom WireGuard or OpenVPN server
- Kill switch: traffic is blocked when the VPN is down
- HTTP proxy and Shadowsocks server that go through the VPN
- DNS over TLS with ad and malware blocking
- Port forwarding for providers that offer it

## How to use

1. Set VPN_SERVICE_PROVIDER, VPN_TYPE and your VPN keys or user and password in the app settings.
2. Open the app logs and wait for the line that shows your new public IP.
3. In a browser or app, set the HTTP proxy to [ZIMAOS-IP-ADDRESS] port 7929. Its traffic now goes through the VPN.

## Before you install

Gluetun needs an account with a VPN provider. Fill in `VPN_SERVICE_PROVIDER`, `VPN_TYPE` and either `WIREGUARD_PRIVATE_KEY` (and for some providers `WIREGUARD_ADDRESSES`) or `OPENVPN_USER` and `OPENVPN_PASSWORD` before you start it; the [Gluetun wiki](https://github.com/qdm12/gluetun-wiki/tree/main/setup/providers) lists what each provider needs. It has no web page: other devices and apps use its HTTP proxy at `[ZIMAOS-IP-ADDRESS]` port 7929, or Shadowsocks on 7930 after `SHADOWSOCKS=on`. The proxy has no sign-in unless you set `HTTPPROXY_USER` and `HTTPPROXY_PASSWORD`. It needs the NET_ADMIN permission and the `/dev/net/tun` device, both set here.
