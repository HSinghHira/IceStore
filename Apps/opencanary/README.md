---
site: https://opencanary.readthedocs.io/
source: https://github.com/thinkst/opencanary
keywords: [honeypot, intrusion detection, canary, deception, security, tripwire, alerts, Thinkst Canary, network security]
services:
  - { name: Fake NAS login (decoy), path: /, icon: globe }
variables:
  - name: OPENCANARY_SLACK_WEBHOOK_URL
    group: Alerts
    default: ""
    description: >-
      A Slack incoming webhook address. Every event is posted there.
      Discord works too: use the Discord webhook address with /slack
      added to the end.
  - name: OPENCANARY_TEAMS_WEBHOOK_URL
    group: Alerts
    default: ""
    description: >-
      A Microsoft Teams incoming webhook address. Every event is posted
      there.
  - name: OPENCANARY_IGNORE_IPS
    group: Alerts
    default: ""
    description: >-
      Addresses that never raise an event, separated by commas, for
      example a network scanner you run yourself. Ranges like
      192.168.1.0/24 work too. Added to ip.ignorelist in opencanary.conf.
---

# OpenCanary

OpenCanary is a network honeypot by Thinkst. It runs fake services, like a NAS login page and FTP, SSH and Telnet servers, that nobody on your network has a reason to use. When anyone connects or tries to log in, OpenCanary writes down who it was and what they tried, and can send you an alert. It is an early warning that someone, or some malware, is looking around inside your network.

## Features

- Fake NAS login page, FTP, SSH and Telnet servers out of the box
- More decoys in the config file: MySQL, MSSQL, Redis, RDP, VNC, SIP, SNMP, TFTP, NTP, Git, HTTP proxy, HTTPS and custom TCP banners
- Records the source address, user names and passwords tried
- Alerts to any webhook, Slack or Microsoft Teams, or by email and syslog from the config file
- No web interface to attack and very light on resources

## How to use

1. Install the app. The decoys start at once.
2. Open the fake NAS login page and type any name and password.
3. Look in the app's log, or `opencanary.log` in the data folder, to see the attempt.
4. Set a webhook in the app settings to get alerts.

## Before you install

OpenCanary has no settings page. The page it opens, `http://[ZIMAOS-IP-ADDRESS]:7473`, is a fake NAS login: the bait. Anything typed there is recorded as an attack. The other decoys are FTP on 7474, SSH on 7475 and Telnet on 7476; to look more real you can change their host ports to 21, 22 and 23 in the app settings when nothing else on ZimaOS uses them.

On first start the app writes `opencanary.conf` in `/DATA/AppData/opencanary/data`. It says which decoys are on, their banners and where events go (email, syslog and more are described in the [OpenCanary docs](https://opencanary.readthedocs.io/)). Edit it in the Files app and restart the app; the app never overwrites it, and deleting it gives you a fresh one. A decoy you turn on there also needs its port added in the app settings. The variables (`OPENCANARY_NODE_ID`, `OPENCANARY_WEBHOOK_URL` and those in the Variables tab) are added on top of the file at every start.

`OPENCANARY_WEBHOOK_URL` gets each event as a JSON POST, `{"message": "<event>"}`, where the event is itself JSON with `src_host`, `dst_port`, `logtype` and `logdata` (user name, password and so on).
