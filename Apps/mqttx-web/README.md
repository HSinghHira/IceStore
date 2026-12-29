---
site: https://mqttx.app
source: https://github.com/emqx/MQTTX
screenshots: [Connection]
keywords: [mqtt, mqtt client, iot, websocket, broker, smart home, MQTT Explorer]
---

# MQTTX Web

MQTTX Web is the browser version of the MQTTX client from EMQ. Connect to any MQTT broker over WebSocket, subscribe to topics, send messages and watch them arrive in a chat-style view. It is handy for testing a smart home broker or an IoT project.

## Features

- Connect to MQTT 3.1, 3.1.1 and 5.0 brokers over WebSocket (ws and wss)
- Subscribe to many topics, each with its own color
- Send messages as plain text, JSON, Base64 or hex
- Chat-style view of sent and received messages
- Connections and messages are kept in your browser

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8556 in your browser.
2. Click New Connection and type your broker's address and WebSocket port.
3. Click Connect, then New Subscription to pick a topic.
4. Type a message at the bottom and send it.

## Before you install

MQTTX Web talks to brokers over WebSocket only, so your broker must have a WebSocket listener (Mosquitto and EMQX can). It has no login, and saves connections in your browser.
