---
site: https://timmoth.github.io/RackPeek/
source: https://github.com/Timmoth/RackPeek
screenshots: [Home, Hardware tree, Services]
keywords: [homelab, inventory, documentation, servers, network map, CMDB, NetBox]
services:
  - { name: Web App, path: /, icon: globe }
---

# RackPeek

RackPeek documents your home lab. List your hardware, the systems on it, the services they run and how they connect, then see it all as a tree or a map. Everything is kept in one readable YAML file.

## Features

- Hardware, systems, services and networks
- Tree and topology views
- Everything in one YAML file you can edit
- Edit the YAML right in the page
- A command line tool in the same image
- Notes and tags for everything

## How to use

1. Open RackPeek from the your dashboard.
2. Add your servers, then the systems and services on them.
3. Look at the tree or the topology map.

## Before you install

Nothing needs to be set. Your inventory is one YAML file, `config.yaml`, in the data folder. RackPeek has no sign-in, so keep it on your home network.
