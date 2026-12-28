---
site: https://opensips.org/
source: https://github.com/OpenSIPS/opensips
keywords: [sip, voip, sip proxy, registrar, telephony, kamailio, sbc, asterisk]
---

# OpenSIPS

OpenSIPS is an open-source SIP server that works as a proxy, registrar, load balancer, session border controller and router for voice, video and messaging. Carriers, VoIP providers and businesses use it in front of their PBXs. This app runs it with the upstream sample configuration, so SIP phones on your network can register and call each other, and keeps opensips.cfg in the data folder for your own routing.

## Features

- SIP proxy, registrar and router
- Load balancing and dispatching to PBXs
- NAT traversal and topology hiding
- Authentication and database modules
- Scripted routing in opensips.cfg
- High call rates on little hardware

## How to use

1. Set up two SIP softphones with domain [ZIMAOS-IP-ADDRESS] and port 8423 (UDP).
2. Register them and call one from the other by user name.
3. Edit /DATA/AppData/opensips/data/opensips.cfg for authentication, a database or routing to your PBX, then restart the app.

## Before you install

OpenSIPS has no web page. Phones connect with SIP over UDP to port 8423 on your ZimaOS. The sample setup lets any phone on your network register without a password. Keep the port closed on your router until you add authentication.
