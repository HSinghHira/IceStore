---
site: https://ipfs.tech/
source: https://github.com/ipfs/kubo
keywords: [ipfs, p2p, decentralized storage, file sharing, pinning]
screenshots: [Web UI files, Node status, Peers map]
services:
  - { name: Web UI, path: /webui, icon: globe }
  - { name: RPC API, path: /api/v0/, icon: code }
variables:
  - name: IPFS_PROFILE
    group: Setup
    default: ""
    description: >-
      A profile for the first start, like lowpower or server (server
      stops local network discovery).
  - name: IPFS_SWARM_KEY_FILE
    group: Setup
    default: ""
    description: >-
      A swarm.key file for a private IPFS network.
  - name: GOLOG_LOG_LEVEL
    group: Advanced
    default: ""
    description: >-
      Log level, like info or debug.
---

# Kubo (IPFS)

Kubo is the reference IPFS node. Add files and folders to IPFS, pin the content you want to keep, and share it with anyone by its content ID. It comes with the IPFS Web UI to browse your files, see peers around the world and change settings, and a gateway to open IPFS content in any browser.

## Features

- Add, pin and share files and folders on IPFS
- IPFS Web UI with files, peers map and settings
- HTTP gateway to open IPFS and IPNS content in a browser
- IPNS names that always point to your latest version
- RPC API for apps and scripts

## How to use

1. Open the Web UI at http://[ZIMAOS-IP-ADDRESS]:7070/webui
2. Drag files into Files to add them to IPFS.
3. Share the CID, or open it through your gateway at http://[ZIMAOS-IP-ADDRESS]:7071/ipfs/<CID>

## Before you install

Ports: 7070 is the RPC API and Web UI (/webui), 7071 the HTTP gateway, 7072 TCP and UDP for other IPFS peers.

The RPC API has no password and anyone who reaches port 7070 controls your node. Keep 7070 on your home network; only 7072 needs forwarding on your router, and only if you want others to fetch your files from you directly.

Pinned content is kept in /DATA/AppData/kubo/ipfs and can grow large.
