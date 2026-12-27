---
site: https://mitmproxy.org/
source: https://github.com/mitmproxy/mitmproxy
keywords: [mitmproxy, proxy, https, debugging, charles, fiddler, traffic]
---

# mitmproxy

mitmproxy is an interactive proxy for HTTP and HTTPS. Set a device or app to use it as its proxy, and every request and response shows up in the mitmweb page, where you can inspect, change and replay them.

## Features

- See every HTTP and HTTPS request
- Change and replay requests
- Filters and search
- Export flows as HAR or curl
- Install its certificate from the mitm.it page

## How to use

1. Open the app's logs and copy the address with the token.
2. Set your device's proxy to [ZIMAOS-IP-ADDRESS], port 8265.
3. Open http://mitm.it on that device and install the certificate.

## Before you install

Open the app's logs and copy the mitmweb address with its token, then change 127.0.0.1:8081 to [ZIMAOS-IP-ADDRESS]:8264. Set your device's proxy to [ZIMAOS-IP-ADDRESS] on port 8265.
