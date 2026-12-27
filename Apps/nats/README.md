---
site: https://nats.io/
source: https://github.com/nats-io/nats-server
keywords: [nats, messaging, pub sub, jetstream, message broker, microservices]
---

# NATS Server

NATS is a light, very fast messaging server. Apps publish and subscribe to subjects, make requests and replies, and with JetStream keep messages in streams, key-value buckets and object stores. This app runs one NATS server with JetStream on and its monitoring page.

## Features

- Publish and subscribe, request and reply
- JetStream streams and replay
- Key-value and object stores
- Clients for 40+ languages
- Monitoring page

## How to use

1. Point your NATS clients at nats://[ZIMAOS-IP-ADDRESS]:8284.
2. Open http://[ZIMAOS-IP-ADDRESS]:8283 for the monitoring page.
3. Use the nats command-line tool to make streams.

## Before you install

Clients connect to nats://[ZIMAOS-IP-ADDRESS]:8284 and the monitoring page is at http://[ZIMAOS-IP-ADDRESS]:8283 on your network. There is no password at first, so keep it on your home network or add a config file with users.
