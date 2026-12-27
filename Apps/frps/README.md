---
site: https://gofrp.org/
source: https://github.com/snowdreamtech/frp
keywords: [frp, frps, reverse proxy, tunnel, nat traversal, ngrok]
---

# frp Server

frp is a fast reverse proxy that makes a service behind a NAT or firewall reachable from the internet. frps is the server half: run it on a machine with a public address, and frpc clients connect to it and expose their local ports. This app has the frps dashboard and a token made for you.

## Features

- TCP, UDP, HTTP and HTTPS tunnels
- Token login for clients
- Web dashboard with traffic
- Virtual hosts for HTTP
- Very light

## How to use

1. Open the app's logs and find the CREDENTIALS box with the token.
2. On the other machine, set serverAddr, serverPort = 8340 and auth.token in frpc.toml.
3. Open http://[ZIMAOS-IP-ADDRESS]:8339 to see the dashboard.

## Before you install

frps is useful on a server people can reach from the internet. Forward port 8340 to it on your router. Open the app's logs and find the box marked CREDENTIALS with the dashboard password and the client token. Each port you want to share needs adding in the app settings too.
