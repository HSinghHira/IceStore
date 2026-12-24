---
site: https://konghq.com/products/kong-gateway
source: https://github.com/Kong/kong
keywords: [api gateway, reverse proxy, rate limiting, authentication, plugins, microservices, nginx]
services:
  - { name: Web page, path: /, icon: globe }
---

# Kong Gateway

Kong Gateway sits in front of your APIs and services. Add a service and a route, then put plugins on it for keys, rate limits, CORS, logging and more. Kong Manager is the web page to set it all up, and the Admin API does the same for scripts. PostgreSQL runs inside the app.

## Features

- Services, routes and upstreams with load balancing
- Plugins for auth, rate limiting, CORS, logging and transforms
- Kong Manager web page and Admin API
- Consumers with API keys, JWT or basic auth
- Health checks for your upstream servers

## How to use

1. Open Kong Manager from the your dashboard.
2. Add a gateway service that points at one of your apps, then a route for it.
3. Send requests to the proxy on port 7763 and add plugins as you need.

## Before you install

`KONG_ADMIN_GUI_API_URL` must be the Admin API address as your browser sees it, like `http://192.168.1.20:7762`. The Admin API and Kong Manager have no password in this free edition, so keep ports 7761 and 7762 on your home network. Your routes answer on port 7763.
