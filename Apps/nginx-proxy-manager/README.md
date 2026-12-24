---
site: https://nginxproxymanager.com
source: https://github.com/NginxProxyManager/nginx-proxy-manager
screenshots: [Proxy hosts, Add proxy host, Certificates, Dashboard]
keywords: [reverse proxy, ssl, https, lets encrypt, certificates, domains, nginx, Caddy, Traefik]
services:
  - { name: Admin, path: /, icon: monitor }
variables:
  - name: INITIAL_ADMIN_EMAIL
    group: Sign-up and accounts
    default: ""
    description: >-
      Email for the first admin user. Set it with INITIAL_ADMIN_PASSWORD to
      skip the setup page; leave both out to make the admin on the setup
      page.
  - name: INITIAL_ADMIN_PASSWORD
    group: Sign-up and accounts
    default: ""
    description: >-
      Password for the first admin user, used only while there are no users
      yet.
  - name: DISABLE_IPV6
    group: Network
    default: "false"
    description: >-
      Set to true if your network has no IPv6.
  - name: IP_RANGES_FETCH_ENABLED
    group: Network
    default: "true"
    description: >-
      Set to false to stop fetching the CloudFront and Cloudflare IP lists
      on start.
  - name: X_FRAME_OPTIONS
    group: Network
    default: "deny"
    description: >-
      The X-Frame-Options header for the admin page, like sameorigin.
  - name: DB_SQLITE_FILE
    group: Database
    default: "/data/database.sqlite"
    description: >-
      Where the SQLite database lives inside the container.
---

# Nginx Proxy Manager

Nginx Proxy Manager puts your apps behind your own domain names. Pick a domain, pick the app it should reach, and it sets up Nginx and a free Let's Encrypt SSL certificate for you, all from a web page.

## Features

- Proxy hosts, redirects, 404 hosts and TCP/UDP streams
- Free SSL certificates from Let's Encrypt, also wildcard certificates with DNS challenges
- Access lists with passwords and IP rules
- Several users with their own permissions and an audit log
- Custom Nginx settings per host
- A setup page to make the first admin user

## How to use

1. Open Nginx Proxy Manager from your dashboard.
2. Make your admin account on the setup page.
3. On your router, forward port 80 to 7553 and port 443 to 7554 on your ZimaOS.
4. Add a proxy host: your domain, the ZimaOS IP and the app's port, then ask for an SSL certificate.

## Before you install

Nginx Proxy Manager is the door to your apps from the internet. **ZimaOS uses ports 80 and 443 itself**, so this app listens on `7553` (HTTP) and `7554` (HTTPS): on your router, forward port 80 to 7553 and port 443 to 7554 on your ZimaOS. Open `http://[ZIMAOS-IP-ADDRESS]:7552` and make the admin account on the setup page. To reach an app, add a proxy host with the ZimaOS IP and the app's port (not `localhost`, which is the proxy's own container). Every other setting is optional and listed in the Variables tab.
