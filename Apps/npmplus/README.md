---
site: https://github.com/ZoeyVid/NPMplus
source: https://github.com/ZoeyVid/NPMplus
keywords: [reverse proxy, nginx, SSL, Let's Encrypt, HTTPS, HTTP/3, domain, Nginx Proxy Manager, Traefik, Caddy]
services:
  - { name: Admin page, path: /, icon: server }
variables:
  - name: ACME_SERVER
    group: Certificates
    default: "https://acme-v02.api.letsencrypt.org/directory"
    description: >-
      Certificate authority: Let's Encrypt (default), ZeroSSL (https://acme.zerossl.com/v2/DV90) or Google (https://dv.acme-v02.api.pki.goog/directory).
  - name: ACME_EAB_KID
    group: Certificates
    default: ""
    description: >-
      External account key ID, needed for Google's CA and optional for ZeroSSL.
  - name: ACME_EAB_HMAC_KEY
    group: Certificates
    default: ""
    description: >-
      External account HMAC key, needed for Google's CA and optional for ZeroSSL.
  - name: ACME_KEY_TYPE
    group: Certificates
    default: "ecdsa"
    description: >-
      Key type of new certificates: ecdsa or rsa.
  - name: CERTBOT_RUN_INTERVAL
    group: Certificates
    default: "3"
    description: >-
      Hours between certificate renewal checks.
  - name: INITIAL_ADMIN_EMAIL
    group: Admin
    default: ""
    description: >-
      Email of the first admin, made on the first start together with INITIAL_ADMIN_PASSWORD. Blank uses the setup wizard.
  - name: INITIAL_ADMIN_PASSWORD
    group: Admin
    default: ""
    description: >-
      Password of the first admin, used only with INITIAL_ADMIN_EMAIL on the first start.
  - name: COOKIE_SECRET
    group: Admin
    default: ""
    description: >-
      Secret that signs admin sign-ins. Blank uses the one made on the first start (/data/.icestore-cookie-secret).
  - name: DISABLE_GRAVATAR
    group: Admin
    default: "false"
    description: >-
      Set to true to stop loading Gravatar pictures.
  - name: OIDC_ISSUER_URL
    group: Sign in with OIDC
    default: ""
    description: >-
      Issuer address of your OIDC provider, to sign in to the admin page with it.
  - name: OIDC_CLIENT_ID
    group: Sign in with OIDC
    default: ""
    description: >-
      OIDC client ID.
  - name: OIDC_CLIENT_SECRET
    group: Sign in with OIDC
    default: ""
    description: >-
      OIDC client secret.
  - name: OIDC_REDIRECT_DOMAIN
    group: Sign in with OIDC
    default: ""
    description: >-
      Address the admin page is opened at, without https:// and path, like 192.168.1.20:7659. The callback is https://<this>/api/oidc/callback.
  - name: OIDC_DISABLE_PASSWORD
    group: Sign in with OIDC
    default: "false"
    description: >-
      Set to true to allow only OIDC sign-in.
  - name: TRUST_IP
    group: Network
    default: ""
    description: >-
      Space-separated IPs or subnets of proxies in front of NPMplus, so it sees the real visitor addresses.
  - name: TRUST_CLOUDFLARE
    group: Network
    default: "false"
    description: >-
      Set to true to trust Cloudflare's addresses for the real visitor IP. Read upstream's Cloudflare notes first.
  - name: DISABLE_IPV6
    group: Network
    default: "false"
    description: >-
      Set to true to turn IPv6 off.
  - name: DISABLE_H3_QUIC
    group: Network
    default: "false"
    description: >-
      Set to true to turn HTTP/3 off.
  - name: INITIAL_DEFAULT_PAGE
    group: Network
    default: "congratulations"
    description: >-
      What unknown addresses get on the first start: 404, 444, redirect, congratulations or html.
  - name: AUTH_REQUEST_AUTHELIA_UPSTREAM
    group: Auth helpers
    default: ""
    description: >-
      Address of your Authelia, like http://192.168.1.20:9091, to protect hosts with it.
  - name: AUTH_REQUEST_AUTHENTIK_UPSTREAM
    group: Auth helpers
    default: ""
    description: >-
      Address of your Authentik (embedded outpost).
  - name: AUTH_REQUEST_TINYAUTH_UPSTREAM
    group: Auth helpers
    default: ""
    description: >-
      Address of your tinyauth.
  - name: AUTH_REQUEST_OAUTH2PROXY_UPSTREAM
    group: Auth helpers
    default: ""
    description: >-
      Address of your oauth2-proxy.
  - name: GOA
    group: Logs
    default: "false"
    description: >-
      Set to true for GoAccess statistics at /goaccess on the admin page (turns on LOGROTATE).
  - name: LOGROTATE
    group: Logs
    default: "false"
    description: >-
      Set to true to write access logs to /data/nginx/logs and rotate them daily.
  - name: LOGROTATIONS
    group: Logs
    default: "3"
    description: >-
      How many rotated logs to keep.
  - name: NGINX_LOG_NOT_FOUND
    group: Logs
    default: "false"
    description: >-
      Set to true to log 404 errors.
---

# NPMplus

NPMplus puts your self-hosted apps on your own domain names with free HTTPS certificates, from a simple web page. It is a fork of Nginx Proxy Manager with many extras: HTTP/3 (QUIC), stronger TLS settings, OIDC sign-in for the admin page, CrowdSec and auth helpers like Authelia or Authentik, GoAccess statistics and more.

## Features

- Proxy hosts, redirections, streams and 404 hosts
- Free certificates from Let's Encrypt, ZeroSSL or Google, also wildcard ones with DNS checks
- HTTP/3 and QUIC, ECH, modern TLS
- Access lists, OIDC sign-in, two-factor sign-in
- Works with Authelia, Authentik, tinyauth and oauth2-proxy
- GoAccess traffic statistics

## How to use

1. Open the admin page with https and accept the self-signed certificate.
2. Make your admin account in the setup wizard.
3. Forward ports 80 and 443 in your router to 7660 and 7661, then add a proxy host for each app.

## Before you install

The admin page is **HTTPS only**: open `https://[ZIMAOS-IP-ADDRESS]:7659` and accept the browser's certificate warning, then make the first admin in the setup wizard. Set `ACME_EMAIL` to your email for the certificates.

NPMplus is meant to answer on ports 80 and 443, but ZimaOS's own dashboard already uses port 80. So IceStore publishes them as **7660** (HTTP) and **7661** (HTTPS, TCP and UDP for HTTP/3). In your router, forward port 80 to 7660 and port 443 (TCP and UDP) to 7661 on your ZimaOS box; visitors and Let's Encrypt then reach NPMplus on the usual ports. To proxy another app on the same box, use `http://[ZIMAOS-IP-ADDRESS]:<its port>` as the forward address. The cookie secret is made on the first start, so admin sign-ins survive restarts. OIDC, CrowdSec helpers, trusted proxies and logs are in the Variables tab.
