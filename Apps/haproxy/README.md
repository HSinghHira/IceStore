---
site: https://www.haproxy.org/
source: https://github.com/haproxy/haproxy
keywords: [load balancer, reverse proxy, proxy, tcp proxy, high availability, nginx, Traefik]
variables:
  - name: STATS_PASSWORD
    group: Statistics
    default: ""
    description: >-
      Your own statistics page password. Blank uses the one made on the first
      start.
---

# HAProxy

HAProxy is the load balancer and proxy that runs in front of many of the busiest sites on the internet. It spreads TCP and HTTP traffic across servers, checks their health, rewrites requests, limits rates and terminates TLS. This app starts it with a statistics page and one example front end, and reads its settings from a haproxy.cfg file in the data folder that you can change.

## Features

- HTTP and TCP load balancing
- Health checks and automatic failover
- Live statistics page
- ACLs, header rewrites and rate limits
- TLS termination and HTTP/2
- Very low memory and CPU use

## How to use

1. Open the app and sign in to the statistics page with the login from the CREDENTIALS box in the app log.
2. Set BACKEND_ADDRESS to a service on your network to try the example front end on port 8399.
3. Edit /DATA/AppData/haproxy/data/haproxy.cfg in the Files app for your own front ends and back ends.
4. Publish any new ports in the app settings and restart the app.

## Before you install

The statistics page login is in the CREDENTIALS box of the app log. In BACKEND_ADDRESS replace [ZIMAOS-IP-ADDRESS] with the IP address of the server you want to reach. Until then the example front end shows the statistics page.
