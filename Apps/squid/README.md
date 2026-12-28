---
site: https://www.squid-cache.org/
source: https://github.com/squid-cache/squid
keywords: [proxy, web proxy, http proxy, caching proxy, forward proxy, content filter]
---

# Squid

Squid is the long-standing caching proxy server. Point a browser, a phone or a whole network at it and it fetches web pages on their behalf, caches what it can and logs every request. This app is Canonical's Ubuntu build of Squid, set up to serve the devices on your local network.

## Features

- HTTP and HTTPS (CONNECT) proxy
- Memory cache for repeat requests
- Access log of every request
- Allows your local network, blocks the rest
- Standard squid.conf rules

## How to use

1. In your browser or device network settings, set a manual proxy.
2. Use your ZimaOS IP address as the proxy host and 8378 as the port.
3. Browse as usual. Requests show in the app's log.

## Before you install

Squid has no web page. Open your browser's or device's proxy settings and use your ZimaOS IP address with port 8378. Only devices on private (home) network addresses may use it.
