---
site: https://github.com/mccutchen/go-httpbin
source: https://github.com/mccutchen/go-httpbin
keywords: [go-httpbin, httpbin, http, testing, webhooks, api, debugging]
variables:
  - name: MAX_BODY_SIZE
    group: Server
    default: "1048576"
    description: >-
      Largest request body it accepts, in bytes.
  - name: MAX_DURATION
    group: Server
    default: "10s"
    description: >-
      Longest delay a request may ask for.
  - name: EXCLUDE_HEADERS
    group: Server
    default: ""
    description: >-
      Headers to leave out of echoed responses, comma separated.
  - name: LOG_FORMAT
    group: Server
    default: "text"
    description: >-
      text or json.
---

# go-httpbin

go-httpbin is an HTTP request and response service for testing. Send it requests and it answers with what it received: headers, cookies, forms and JSON. It can also return any status code, redirects, delays, streams, gzip and auth challenges, which makes it handy for testing HTTP clients, webhooks and proxies on your own network.

## Features

- Echoes headers, cookies, query and body
- Any status code, redirects and delays
- Basic, bearer and digest auth tests
- Streams, chunks, gzip and deflate
- Compatible with httpbin.org

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8199 to see every endpoint.
2. Point your HTTP client or webhook at an endpoint, like /anything or /status/404.
3. Read what it sent back.

## Before you install

Start the installation. It is ready in a second. It keeps no data, so there is nothing to back up.
