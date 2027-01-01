---
screenshots: [Alerts in the CrowdSec Console]
site: https://www.crowdsec.net/
keywords: [security, intrusion detection, ips, firewall, brute force, block list, waf, fail2ban]
services:
  - { name: Local API health, path: /health, icon: server }
variables:
  - name: BOUNCER_KEY_firewall
    group: Bouncers
    default: ""
    description: >-
      Makes a bouncer with this key on start, so you can give the same key to
      your bouncer without running cscli. Change "firewall" to any name, like
      BOUNCER_KEY_npm for Nginx Proxy Manager.
  - name: PARSERS
    group: Hub
    default: ""
    description: >-
      Extra Hub parsers to install, separated by spaces.
  - name: SCENARIOS
    group: Hub
    default: ""
    description: >-
      Extra Hub scenarios to install, separated by spaces.
  - name: POSTOVERFLOWS
    group: Hub
    default: ""
    description: >-
      Extra Hub postoverflows (whitelists and enrichers) to install,
      separated by spaces.
  - name: CONTEXTS
    group: Hub
    default: ""
    description: >-
      Extra Hub alert contexts to install, separated by spaces.
  - name: APPSEC_CONFIGS
    group: Hub
    default: ""
    description: >-
      AppSec (web application firewall) configs to install, like
      crowdsecurity/appsec-default. You also need an appsec entry in
      acquis.yaml and a bouncer that supports AppSec.
  - name: APPSEC_RULES
    group: Hub
    default: ""
    description: >-
      Extra AppSec rules to install, separated by spaces.
  - name: DISABLE_COLLECTIONS
    group: Hub
    default: ""
    description: >-
      Collections to remove, separated by spaces.
  - name: DISABLE_PARSERS
    group: Hub
    default: ""
    description: >-
      Parsers to remove, separated by spaces.
  - name: DISABLE_SCENARIOS
    group: Hub
    default: ""
    description: >-
      Scenarios to remove, separated by spaces.
  - name: NO_HUB_UPGRADE
    group: Hub
    default: "false"
    description: >-
      Set to true so the Hub items are not updated on every start.
  - name: ENROLL_TAGS
    group: Console
    default: ""
    description: >-
      Tags this server gets in the CrowdSec Console, separated by spaces.
  - name: ENABLE_CONSOLE_MANAGEMENT
    group: Console
    default: "false"
    description: >-
      Set to true so you can add and remove decisions and block lists from
      the Console.
  - name: ENABLE_CONSOLE_CONTEXT
    group: Console
    default: "false"
    description: >-
      Set to true to send alert context (like the URL or user name) to the
      Console.
  - name: DISABLE_ONLINE_API
    group: Server
    default: "false"
    description: >-
      Set to true to stop talking to the CrowdSec Central API. You then get
      no community block list and no Console.
  - name: DISABLE_AGENT
    group: Server
    default: "false"
    description: >-
      Set to true to run only the Local API, for example when other CrowdSec
      agents send their alerts here.
  - name: AGENT_USERNAME
    group: Server
    default: ""
    description: >-
      A user name for another CrowdSec agent to sign in to this Local API.
      Use it with AGENT_PASSWORD.
  - name: AGENT_PASSWORD
    group: Server
    default: ""
    description: >-
      The password for AGENT_USERNAME.
  - name: CUSTOM_HOSTNAME
    group: Server
    default: localhost
    description: >-
      The machine name of the built-in agent.
  - name: USE_WAL
    group: Server
    default: "false"
    description: >-
      Set to true to use SQLite write-ahead logging, which is faster on busy
      servers.
  - name: LEVEL_INFO
    group: Logs
    default: "false"
    description: >-
      Set to true for normal logs. LEVEL_DEBUG and LEVEL_TRACE give more,
      LEVEL_WARN and LEVEL_ERROR give less.
  - name: LEVEL_DEBUG
    group: Logs
    default: "false"
    description: >-
      Set to true for debug logs, to find out why a log is not parsed.
---

# CrowdSec

CrowdSec reads your server and app logs, spots attacks like password guessing, scans and bad bots, and shares what it sees with a crowd of other users. It then gives a block list to bouncers, small add-ons for your firewall or reverse proxy that stop those IPs. This is the security engine with its Local API; it has no web page of its own.

## Features

- Detects brute force, port scans, web attacks and more from logs
- Thousands of parsers and scenarios on the CrowdSec Hub, installed with one variable
- Community block list of IPs already seen attacking others
- Local API that bouncers for nginx, Traefik, Caddy, Nginx Proxy Manager and firewalls connect to
- Optional free CrowdSec Console to see alerts in your browser

## How to use

1. Open the Files app and go to `/DATA/AppData/crowdsec/config`.
2. Edit `acquis.yaml` and list the log files to read (see below).
3. Restart CrowdSec from your dashboard.
4. Open the app's terminal and run `cscli bouncers add my-bouncer` to get a key for a bouncer.
5. Give that key and `http://[ZIMAOS-IP-ADDRESS]:8631` to your bouncer.
6. Run `cscli alerts list` and `cscli decisions list` to see what CrowdSec found.

## Before you install

CrowdSec has no web page: you use it with `cscli` in the app's terminal, or with the free [CrowdSec Console](https://app.crowdsec.net) once you put your enrollment key in `ENROLL_KEY`. Add the collections for the logs you have to `COLLECTIONS` (for example `crowdsecurity/nginx`). The first start takes about a minute while it downloads its rules. More settings, like ready-made bouncer keys and log level, are in the Variables tab and are added in the app settings.

### Telling CrowdSec which logs to read

The host's `/var/log` folder is shared read-only at `/var/log/host`. Replace the contents of `acquis.yaml` with the files you want, one block per log type, for example:

```yaml
filenames:
  - /var/log/host/auth.log
  - /var/log/host/syslog
labels:
  type: syslog
```

To read another app's logs (like a reverse proxy), add a read-only volume for that app's log folder in CrowdSec's settings, then add a block with its path and type (`nginx`, `traefik`, `caddy`, ...). The [acquisition docs](https://docs.crowdsec.net/docs/next/log_processor/data_sources/intro) list every log source.
