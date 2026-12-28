---
site: https://www.kamailio.org/
source: https://github.com/kamailio/kamailio
keywords: [sip, voip, sip proxy, registrar, telephony, opensips, asterisk, freeswitch]
variables:
  - name: SIP_PORT
    group: SIP
    default: "8422"
    description: >-
      SIP port inside the container; change the published ports to the same
      number.
  - name: SHM_MEMORY
    group: Memory
    default: "64"
    description: >-
      Shared memory in MB.
  - name: PKG_MEMORY
    group: Memory
    default: "8"
    description: >-
      Private memory per process in MB.
---

# Kamailio

Kamailio is a SIP server used by telecom carriers and VoIP providers to route millions of calls. It works as a registrar, proxy, load balancer and router for SIP phones, softphones and PBXs like Asterisk and FreeSWITCH. This app starts it with the upstream default configuration, which lets SIP phones on your network register and call each other, and keeps kamailio.cfg in the data folder so you can turn on authentication, a database, NAT handling or TLS.

## Features

- SIP registrar, proxy and router
- Handles thousands of calls per second
- Load balancing and failover to PBXs
- Authentication, presence and NAT traversal modules
- Scripted routing in kamailio.cfg
- UDP and TCP on one port

## How to use

1. Set up two SIP softphones (for example Linphone or Zoiper) with any user name, domain [ZIMAOS-IP-ADDRESS] and port 8422.
2. Call one from the other by user name.
3. To require passwords, turn on WITH_AUTH and a database in /DATA/AppData/kamailio/data/kamailio.cfg, then restart the app.

## Before you install

Kamailio has no web page. Phones connect with SIP to port 8422 on your ZimaOS. The default setup lets any phone on your network register without a password. Keep the port closed on your router unless you turn on authentication.
