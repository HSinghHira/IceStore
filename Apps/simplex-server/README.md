---
site: https://simplex.chat
source: https://github.com/simplex-chat/simplexmq
keywords: [SimpleX, messenger, private chat, relay, SMP, Signal, end-to-end encryption]
---

# SimpleX SMP Server

SimpleX Chat is a private messenger with no user IDs at all, not even random numbers. Messages travel through SMP relay servers that only see encrypted packets and never know who talks to whom. This app runs your own SMP relay, so you and your contacts can send messages through a server you control instead of the public preset servers. On the first start it makes its own keys and prints the server address with its fingerprint.

## Features

- Your own relay for SimpleX Chat messages
- No user IDs, end-to-end encrypted, metadata-light
- Keys and certificate made on the first start
- Optional password for creating new queues
- Daily statistics and message expiry
- Works with the SimpleX apps on phone and desktop

## How to use

1. Before installing, set ADDR to your ZimaOS IP address or your domain.
2. Open the app logs and copy the Server address line (it starts with smp://).
3. In the SimpleX app, open Settings, Network and servers, SMP servers, add the address with :8452 after the IP or domain, test it and turn it on.

## Before you install

Before you install, open the settings and replace [ZIMAOS-IP-ADDRESS] in ADDR with your ZimaOS IP address (or your domain). The server writes it into its certificate on the first start. The server address is in the app logs, in the line that starts with Server address: smp:// . Add :8452 after the IP or domain when you enter it in the SimpleX app. To use the server from outside your home, forward port 8452 on your router and use your public IP or domain in ADDR.
