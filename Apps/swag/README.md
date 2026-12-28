---
site: https://docs.linuxserver.io/general/swag/
source: https://github.com/linuxserver/docker-swag
keywords: [reverse proxy, nginx, letsencrypt, ssl, https, certificates, fail2ban, traefik, caddy]
variables:
  - name: EMAIL
    group: Certificates
    default: ""
    description: >-
      An email for certificate notices. Needed for ZeroSSL.
  - name: CERTPROVIDER
    group: Certificates
    default: ""
    description: >-
      Set to zerossl to use ZeroSSL instead of Let's Encrypt.
  - name: ONLY_SUBDOMAINS
    group: Certificates
    default: "false"
    description: >-
      Set to true to get certificates only for the subdomains, not the
      main domain.
  - name: EXTRA_DOMAINS
    group: Certificates
    default: ""
    description: >-
      More domains for the certificate, comma separated.
  - name: STAGING
    group: Certificates
    default: "false"
    description: >-
      Set to true to test with Let's Encrypt staging certificates.
  - name: PROPAGATION
    group: Certificates
    default: ""
    description: >-
      Seconds to wait for DNS changes, for slow DNS providers.
  - name: CERT_PROFILE
    group: Certificates
    default: ""
    description: >-
      A certificate profile from the provider.
  - name: DISABLE_F2B
    group: Security
    default: ""
    description: >-
      Set to true to turn off fail2ban.
  - name: SWAG_AUTORELOAD
    group: nginx
    default: ""
    description: >-
      Set to true to reload nginx when its files change.
  - name: SWAG_AUTORELOAD_WATCHLIST
    group: nginx
    default: ""
    description: >-
      More folders to watch, separated by |.
---

# SWAG

SWAG (Secure Web Application Gateway) is linuxserver.io's nginx web server and reverse proxy. It gets and renews free HTTPS certificates from Let's Encrypt or ZeroSSL for your domain, blocks repeated bad logins with fail2ban, and comes with hundreds of ready-made proxy files for popular apps.

## Features

- Free HTTPS certificates that renew themselves
- Hundreds of ready-made proxy files for apps
- fail2ban blocks repeated bad logins
- PHP for simple websites
- HTTP or DNS validation, with wildcard certificates

## How to use

1. Set URL to your domain and pick VALIDATION and DNSPLUGIN.
2. For dns, put your DNS provider's token in /DATA/AppData/swag/config/dns-conf, then restart the app.
3. On your router, forward ports 443 and 80 to 8532 and 8533 on your server.
4. Turn on proxy files in /config/nginx/proxy-confs by removing .sample from their names.

## Before you install

You need your own domain. Set URL before you start the app. With dns validation, add your DNS provider's token to the file for it in /DATA/AppData/swag/config/dns-conf and restart. Forward ports 443 and 80 on your router to 8532 and 8533 on this server. ZimaOS already uses 80 and 443, so SWAG uses 8532 and 8533.
