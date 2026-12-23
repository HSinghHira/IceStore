---
site: https://zotregistry.dev
source: https://github.com/project-zot/zot
screenshots: [Image tags, Image layers]
keywords: [container registry, docker registry, OCI, images, vulnerability scanning, Harbor, Docker Hub]
services:
  - { name: Web App, path: /, icon: globe }
---

# zot

zot is a container image registry that follows the OCI standards. Push your own Docker images to it, pull them from your other machines, and browse, search and scan them for known vulnerabilities on its web page.

## Features

- Push and pull Docker and OCI images
- Web page to browse, search and see image details
- Vulnerability scanning of stored images
- Stores layers only once to save space
- Signatures, SBOMs and other artifacts next to images

## How to use

1. Open zot to see the web page.
2. On another machine, tag an image as [ZIMAOS-IP-ADDRESS]:7904/myimage:1.0 and push it.
3. Find it on the web page and see its scan results.

## Before you install

zot uses its built-in settings: the web page, search and vulnerability scanning are on, and there is no sign-in, so keep port 7904 on your home network. It answers over plain http, so each Docker machine that uses it needs `[ZIMAOS-IP-ADDRESS]:7904` in the `insecure-registries` list of its `daemon.json`.
