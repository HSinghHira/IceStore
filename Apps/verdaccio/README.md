---
site: https://verdaccio.org/
source: https://github.com/verdaccio/verdaccio
screenshots: [Package page]
keywords: [verdaccio, npm, registry, node, javascript, package cache, private registry]
---

# Verdaccio

Verdaccio is a lightweight private npm proxy registry. Publish your own packages to it and let it cache everything from npmjs, so installs are faster and keep working when the internet is down.

## Features

- Private npm packages
- Caches npmjs packages
- Works with npm yarn and pnpm
- Web page to browse packages
- Accounts with npm adduser

## How to use

1. Point npm at it: npm set registry http://[ZIMAOS-IP-ADDRESS]:7923/
2. Make an account with npm adduser --registry http://[ZIMAOS-IP-ADDRESS]:7923/
3. Publish with npm publish and browse packages at http://[ZIMAOS-IP-ADDRESS]:7923.

## Before you install

Start the installation. It is ready in a few seconds. Anyone who can reach the port can make an account with npm adduser, so keep it on your home network. Packages are stored in /DATA/AppData/verdaccio/storage.
