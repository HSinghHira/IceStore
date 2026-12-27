---
site: https://joxit.dev/docker-registry-ui/
source: https://github.com/Joxit/docker-registry-ui
screenshots: [Repositories]
keywords: [docker registry ui, docker registry, container images, registry, tags, harbor]
variables:
  - name: DELETE_IMAGES
    group: Registry
    default: "false"
    description: >-
      Set to true to allow deleting tags.
  - name: SHOW_CONTENT_DIGEST
    group: Registry
    default: "false"
    description: >-
      Show the digest of each tag.
  - name: THEME
    group: Display
    default: "auto"
    description: >-
      light, dark or auto.
---

# Docker Registry UI

Docker Registry UI is a web page for a private Docker registry. Browse repositories and tags, see image sizes, layers and history, and delete tags if the registry allows it.

## Features

- Browse repositories and tags
- Image details, sizes and history
- Delete tags
- Several registries
- Light and dark themes

## How to use

1. Set NGINX_PROXY_PASS_URL to your registry, like http://192.168.1.20:5000.
2. Open http://[ZIMAOS-IP-ADDRESS]:8215.
3. Browse your images.

## Before you install

Before you install, set NGINX_PROXY_PASS_URL to your Docker registry, like http://192.168.1.20:5000. To delete tags, turn on deletes in the registry and set DELETE_IMAGES to true.
