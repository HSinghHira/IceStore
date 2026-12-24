---
site: https://traefik.io/traefik/
source: https://github.com/traefik/traefik
screenshots: [Dashboard, Dashboard with Docker]
keywords: [reverse proxy, load balancer, ssl, https, lets encrypt, docker labels, ingress, Nginx Proxy Manager, Caddy]
services:
  - { name: Dashboard, path: /dashboard/, icon: monitor }
---

# Traefik

Traefik is a modern reverse proxy and load balancer. It watches Docker and sends traffic for each domain to the right container as soon as the container has traefik labels, and it gets free Let's Encrypt certificates on its own. Routes for anything else go in small files in its config folder.

## Features

- Finds Docker containers by their traefik labels
- Routes files for apps outside Docker, reloaded on save
- Free SSL certificates from Let's Encrypt (resolver letsencrypt)
- Dashboard with every router, service and middleware
- Middlewares for basic auth, redirects, headers and rate limits
- HTTP, TCP and UDP routing

## How to use

1. Open Traefik from your dashboard to see its dashboard.
2. On your router, forward port 80 to 7556 and port 443 to 7557 on your ZimaOS.
3. Add a routes file in /DATA/AppData/traefik/dynamic, or traefik labels to a container, and use certresolver letsencrypt for HTTPS.

## Before you install

Traefik is set up with a Docker provider, a file provider and a Let's Encrypt resolver named `letsencrypt`. **ZimaOS uses ports 80 and 443 itself**, so Traefik listens on `7556` (HTTP) and `7557` (HTTPS): on your router, forward port 80 to 7556 and port 443 to 7557. The dashboard on `http://[ZIMAOS-IP-ADDRESS]:7555` has no password, so keep that port inside your home network. To route an app, put a YAML file in `/DATA/AppData/traefik/dynamic` (a router with your domain, `certResolver: letsencrypt`, and a service pointing at `http://<ZimaOS IP>:<app port>`), or add `traefik.enable=true` labels to a container. Traefik reads the Docker socket to find containers.
