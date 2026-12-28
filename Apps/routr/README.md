---
site: https://routr.io
source: https://github.com/fonoster/routr
keywords: [SIP server, VoIP, SIP proxy, registrar, SIP trunk, telephony, PBX, Kamailio]
variables:
  - name: SIP_LOCALNETS
    group: SIP
    default: ""
    description: >-
      Networks Routr treats as local, comma separated (for example
      192.168.1.0/24). Blank reads them from the container.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info, warn or error.
  - name: SIP_TRACE
    group: Logs
    default: "false"
    description: >-
      true logs every SIP message, for finding problems.
---

# Routr

Routr is a modern SIP server. Phones and softphones register with it, it routes calls between them, and it connects them to SIP trunks from VoIP carriers so you can call regular phone numbers. You manage domains, agents, numbers, trunks and access rules with the rctl command line tool or the Node SDK, over the Data API. This app runs RoutrOne, the single-process build, with PostgreSQL inside.

## Features

- SIP registrar and proxy for phones and softphones
- SIP trunks to VoIP carriers, with numbers and routing
- Domains, agents, peers and access control lists
- Data API for the rctl tool and the Node SDK
- Passwords stored encrypted with a key made for this install
- PostgreSQL inside, nothing else to run

## How to use

1. Before installing, set EXTERNAL_ADDRESS to your ZimaOS IP address.
2. On your computer, install the tool with npm install -g @routr/ctl.
3. Set ROUTR_API_KEY to the API key from the app's log, and add --endpoint [ZIMAOS-IP-ADDRESS]:8500 --insecure to every rctl command.
4. Create a domain, then credentials and agents, with rctl domains create, rctl credentials create and rctl agents create.
5. Point your softphone at [ZIMAOS-IP-ADDRESS] and port 8499 with the agent's user name and password.

## Before you install

Before you install, open the settings and replace [ZIMAOS-IP-ADDRESS] in EXTERNAL_ADDRESS with your ZimaOS IP address. Routr writes it into every call it routes. Routr has no web page. The Open button shows only its health check (port 8501). You set it up with the rctl tool on your computer, and phones connect on SIP port 8499. The Data API key is in the app's log and in /DATA/AppData/routr/data/secrets.env. Keep it secret, because anyone with it can read and change your setup. Routr only carries the call setup. The sound flows straight between the phones, so phones outside your home need your router to allow it, or a trunk or relay in between.
