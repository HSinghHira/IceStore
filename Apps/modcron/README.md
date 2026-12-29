---
site: https://modcron.com
source: https://github.com/modcron/modcron-docker
screenshots: [Agent flow, Sensor flow, Script node]
keywords: [automation, workflows, flows, scheduler, cron, webhooks, Node-RED, n8n, Zapier]
services:
  - { name: Modcron UI, path: /, icon: globe }
  - { name: Flow HTTP, path: /hooks/default/, icon: plug, port: 7513 }
variables:
  - name: MODCRON_INSTALLATION_STATISTICS_SEND
    group: Privacy
    default: "true"
    description: >-
      Set to false so the server never sends its anonymous daily
      installation statistics to api.modcron.com.
  - name: MODCRON_EXAMPLES
    group: Server
    default: "true"
    description: >-
      Set to false to start a new server without the three example flows.
  - name: MODCRON_HEAP
    group: Server
    default: ""
    description: >-
      The Java heap, like 256m or 1g. Empty picks one from the memory
      limit.
  - name: MODCRON_PLUGINS_DOWNLOADS
    group: Plugins
    default: "true"
    description: >-
      Set to false so the server never fetches the plugin catalogue or
      downloads plugins.
  - name: MODCRON_PLUGINS_NATIVE_ACCESS
    group: Plugins
    default: ""
    description: >-
      Comma separated plugin ids that may use native code (for hardware).
  - name: MODCRON_PROXY_PASSWORD
    group: Network
    default: ""
    description: >-
      The password for an outbound proxy set with HTTPS_PROXY.
---

# Modcron

Modcron is an automation server: flows of nodes pass messages to each other. A trigger (a schedule, an HTTP request, a click) makes a message, and each node changes it and sends it on, a bit like Node-RED or n8n. It is a beta (0.3.x) for evaluation and non-commercial use; an upgrade may not keep your data.

## Features

- Flows built from nodes in the web UI
- Schedule, HTTP In and manual triggers
- File read, write and watch nodes on a files area
- Plugins from a catalogue
- Server API for bots and scripts

## How to use

1. Open Modcron from your dashboard.
2. Sign in with the first access key from `/DATA/AppData/modcron/data/first-access-key.txt` (open it with the Files app).
3. Look at the example flows in the Examples namespace, then make your own.

## Before you install

**You must set `MODCRON_PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7512`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7512`, or the UI refuses changes. The first start takes about two minutes. The sign-in key is made on the first start in `/DATA/AppData/modcron/data/first-access-key.txt`; it can configure the whole server, so keep it private. HTTP In nodes answer on `http://[ZIMAOS-IP-ADDRESS]:7513/hooks/<namespace ID>/<path>`. Modcron is a pre-release for evaluation and non-commercial use only, and by default it sends anonymous installation statistics once a day (`MODCRON_INSTALLATION_STATISTICS_SEND=false` turns that off). More settings are in the Variables tab and are added in the app settings.
