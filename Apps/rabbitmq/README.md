---
site: https://www.rabbitmq.com/
source: https://github.com/rabbitmq/rabbitmq-server
keywords: [rabbitmq, message broker, amqp, queues, messaging, mqtt]
variables:
  - name: RABBITMQ_DEFAULT_USER
    group: Login
    default: "admin"
    description: >-
      The admin username, used on the first start only.
  - name: RABBITMQ_DEFAULT_PASS
    group: Login
    default: ""
    description: >-
      The admin password, used on the first start only. Leave it out to
      use the one made on first start, shown in the CREDENTIALS box.
  - name: RABBITMQ_DEFAULT_VHOST
    group: Login
    default: "/"
    description: >-
      The first virtual host.
---

# RabbitMQ

RabbitMQ is a popular message broker. Apps send messages to its queues over AMQP, MQTT or STOMP, and other apps pick them up, so work can be spread out and services stay loosely coupled. This app includes the management web page to watch queues, connections and users.

## Features

- AMQP 0-9-1 and AMQP 1.0
- Queues, exchanges and streams
- Management web page
- Users, virtual hosts and permissions
- MQTT and STOMP plugins

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open http://[ZIMAOS-IP-ADDRESS]:8220 and sign in.
3. Point your apps at amqp://[ZIMAOS-IP-ADDRESS]:8221.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the admin login. Apps connect with AMQP on port 8221.
