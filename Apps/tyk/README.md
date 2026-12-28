---
site: https://tyk.io
source: https://github.com/TykTechnologies/tyk
keywords: [API gateway, rate limiting, API keys, JWT, OAuth, GraphQL, Kong, proxy]
variables:
  - name: TYK_GW_SECRET
    group: Security
    default: ""
    description: >-
      Key for the /tyk management API. Blank uses the one made on the first start.
  - name: TYK_GW_ENABLEANALYTICS
    group: Analytics
    default: "false"
    description: >-
      true records request analytics in Redis (for Tyk Pump).
  - name: TYK_GW_HASHKEYS
    group: Security
    default: "true"
    description: >-
      Store API keys hashed in Redis.
  - name: TYK_GW_ALLOWMASTERKEYS
    group: Security
    default: "false"
    description: >-
      true allows keys that work for every API.
  - name: TYK_GW_LOGLEVEL
    group: Logging
    default: "info"
    description: >-
      Log level (debug, info, warn, error).
---

# Tyk Gateway

Tyk Gateway is a fast open source API gateway written in Go. Put it in front of your REST, GraphQL, gRPC and TCP services to add API keys, JWT, OAuth 2.0 and mutual TLS, rate limits and quotas, caching, request and response transforms, versioning and analytics. You define APIs and policies as JSON (or OpenAPI) through the gateway's own management API, and Tyk keeps keys and counters in Redis, which runs as a second container.

## Features

- Auth with API keys, JWT, OAuth 2.0, OIDC and mTLS
- Rate limits, quotas and caching
- REST, GraphQL, gRPC and TCP proxying
- Request and response transforms and plugins
- OpenAPI-based API definitions and versioning
- Management API for APIs, keys and policies

## How to use

1. Read the gateway secret in the app's data folder (TYK_GW_SECRET in .icestore-secrets.env).
2. Create an API with POST http://[ZIMAOS-IP-ADDRESS]:8463/tyk/apis and the header x-tyk-authorization set to the secret, then call /tyk/reload.
3. Call your API through http://[ZIMAOS-IP-ADDRESS]:8463/your-listen-path/.

## Before you install

Tyk Gateway has no web page. You manage it with its REST API at /tyk/ using the gateway secret, which is made on the first start and kept in the data folder (TYK_GW_SECRET in .icestore-secrets.env). /hello shows if it is healthy.
