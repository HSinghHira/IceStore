---
site: https://tinyproxy.github.io/
source: https://github.com/tinyproxy/tinyproxy
keywords: [proxy, http proxy, https proxy, forward proxy, squid, privoxy]
variables:
  - name: AUTH_USER
    group: Login
    default: "proxy"
    description: >-
      The proxy username.
  - name: AUTH_PASSWORD
    group: Login
    default: ""
    description: >-
      The proxy password. Leave it out to use the one made on first start,
      shown in the CREDENTIALS box.
  - name: ALLOWED_NETWORKS
    group: Access
    default: ""
    description: >-
      Networks that may use the proxy, separated by spaces, like
      192.168.1.0/24 10.0.0.0/8. Leave it out to allow any address that
      logs in.
  - name: MAX_CLIENTS
    group: Access
    default: ""
    description: >-
      How many clients can use the proxy at once. Default 100.
  - name: TIMEOUT
    group: Access
    default: ""
    description: >-
      Seconds before an idle connection is closed. Default 600.
  - name: DISABLE_VIA_HEADER
    group: Privacy
    default: ""
    description: >-
      Set to yes to leave out the Via header, so sites can't see a proxy
      was used.
  - name: STAT_HOST
    group: Privacy
    default: ""
    description: >-
      A made-up host name, like tinyproxy.stats, that shows the proxy's
      status page when you open it through the proxy.
  - name: LOG_LEVEL
    group: Server
    default: ""
    description: >-
      How much to log: Critical, Error, Warning, Notice, Connect or Info.
      Default Info.
---

# Tinyproxy

Tinyproxy is a small, fast HTTP and HTTPS proxy. Point a browser, phone, script or app at it to send their web traffic through your home server, for example to reach your home network from outside or to give devices one way out. IceStore's image asks for a username and password so the proxy is never open to anyone.

## Features

- HTTP proxy with HTTPS through CONNECT
- Username and password made for you on first start
- Limit who may use it to your own networks
- Optional status page and a switch to hide the Via header
- Very small, uses a few megabytes of memory

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. In your browser or system network settings, set the HTTP and HTTPS proxy to [ZIMAOS-IP-ADDRESS] port 7594.
3. Enter the username and password from the CREDENTIALS box when asked.

## Before you install

The proxy needs a username and password. They are made on first start and shown in the app's logs in the box marked CREDENTIALS (the username is `proxy`). Set ALLOWED_NETWORKS to keep the proxy to your own network.
