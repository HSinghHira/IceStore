---
site: https://sipcapture.org
source: https://github.com/sipcapture/homer
keywords: [SIP, VoIP, capture, HEP, troubleshooting, call quality, PCAP, Wireshark]
variables:
  - name: HOMER_COORDINATOR_JWT_SECRET
    group: Security
    default: ""
    description: >-
      Session signing secret. Blank uses the one HOMER made on the first start.
  - name: HOMER_INGEST_HEP_DEDUPLICATE
    group: Capture
    default: "false"
    description: >-
      Drop duplicate HEP packets.
  - name: HOMER_STORAGE_DUCKLAKE_TUNING_MEMORY_LIMIT
    group: Performance
    default: "4GB"
    description: >-
      Memory DuckDB may use when writing.
  - name: HOMER_STORAGE_DUCKLAKE_TUNING_THREADS
    group: Performance
    default: "2"
    description: >-
      DuckDB writer threads.
  - name: HOMER_PROMETHEUS_ENABLE
    group: Monitoring
    default: "false"
    description: >-
      Prometheus metrics endpoint.
  - name: HOMER_MCP_ENABLE
    group: AI
    default: "false"
    description: >-
      MCP server for AI assistants.
screenshots: [Demo dashboard]
---

# HOMER

HOMER is the open-source capture system telecom and VoIP teams use to troubleshoot calls. Capture agents such as heplify, Kamailio, OpenSIPS, FreeSWITCH and Asterisk send every SIP message, RTCP quality report, log line and DNS query to HOMER over the HEP protocol, and HOMER 11 stores it in a compact DuckDB lake. The web interface finds any call by number, Call-ID or time, draws the SIP ladder diagram, shows quality statistics and exports PCAPs.

## Features

- Search calls and registrations by number, Call-ID or time
- SIP ladder diagrams and full message details
- RTCP and RTP quality statistics
- PCAP and text export
- HEP from heplify, Kamailio, OpenSIPS, FreeSWITCH and Asterisk
- Embedded DuckDB storage, no external database

## How to use

1. Open the app logs and copy the bootstrap admin password from the first start (bootstrap_password).
2. Open the app and sign in as admin, then change the password.
3. Point a capture agent (for example heplify on your PBX) at [ZIMAOS-IP-ADDRESS] port 8445 and make a call.

## Before you install

HOMER makes an admin password on its very first start and prints it once in the app logs, in a line with bootstrap_password. Sign in as admin with it and change it right away. Capture agents send HEP to port 8445 (UDP or TCP) of your ZimaOS.
