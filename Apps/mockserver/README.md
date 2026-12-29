---
site: https://www.mock-server.com/
source: https://github.com/mock-server/mockserver
screenshots: [Dashboard, Request log, Expectations]
keywords: [mockserver, api mocking, testing, http mock, proxy, wiremock]
variables:
  - name: MOCKSERVER_LOG_LEVEL
    group: Server
    default: "INFO"
    description: >-
      Log level: TRACE, DEBUG, INFO or WARN.
  - name: MOCKSERVER_MAX_EXPECTATIONS
    group: Server
    default: ""
    description: >-
      Most expectations kept in memory.
  - name: MOCKSERVER_INITIALIZATION_JSON_PATH
    group: Server
    default: ""
    description: >-
      A JSON file of expectations to load on start.
---

# MockServer

MockServer mocks HTTP and HTTPS APIs for testing. Tell it which requests to expect and what to answer, or let it proxy to a real service and record the traffic. Its dashboard shows every request and match as it happens.

## Features

- Mock any HTTP or HTTPS API
- Proxy and record real traffic
- Verify which requests were made
- Live dashboard
- REST API and Java, JavaScript and Python clients

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8187/mockserver/dashboard.
2. Send expectations to http://[ZIMAOS-IP-ADDRESS]:8187/mockserver/expectation.
3. Point the app you test at http://[ZIMAOS-IP-ADDRESS]:8187.

## Before you install

Start the installation. It is ready in a few seconds. The dashboard is at /mockserver/dashboard. Expectations are kept in memory.
