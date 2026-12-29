---
site: https://swagger.io/tools/swagger-ui/
source: https://github.com/swagger-api/swagger-ui
screenshots: [API docs, Operation details]
keywords: [swagger ui, openapi, api docs, swagger, rest api, documentation]
variables:
  - name: URLS
    group: API
    default: ""
    description: >-
      Several API files as JSON, like [{url: "...", name: "API 1"}].
  - name: DEEP_LINKING
    group: Display
    default: "true"
    description: >-
      Links to each operation.
  - name: BASE_URL
    group: Server
    default: "/"
    description: >-
      A path to serve under.
---

# Swagger UI

Swagger UI shows an OpenAPI description as interactive API docs. See every endpoint, its parameters and responses, and try calls straight from the page.

## Features

- Interactive docs from OpenAPI 2 and 3
- Try calls from the page
- Models and examples
- Several API descriptions

## How to use

1. Set SWAGGER_JSON_URL to your openapi.json address, or leave the demo.
2. Open http://[ZIMAOS-IP-ADDRESS]:8217.
3. Paste another address in the box at the top to explore it.

## Before you install

Start the installation. It is ready in a second. Set SWAGGER_JSON_URL to the address of your openapi.json, or paste one into the page.
