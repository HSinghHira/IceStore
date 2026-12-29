---
site: https://ui.docs.kafbat.io/
source: https://github.com/kafbat/kafka-ui
screenshots: [Dashboard]
keywords: [kafka ui, kafbat, apache kafka, kafka, topics, messages, admin]
variables:
  - name: AUTH_TYPE
    group: Login
    default: ""
    description: >-
      Set to LOGIN_FORM to ask for a login, with
      SPRING_SECURITY_USER_NAME and SPRING_SECURITY_USER_PASSWORD.
  - name: SPRING_SECURITY_USER_NAME
    group: Login
    default: ""
    description: >-
      Username for LOGIN_FORM.
  - name: SPRING_SECURITY_USER_PASSWORD
    group: Login
    default: ""
    description: >-
      Password for LOGIN_FORM.
  - name: KAFKA_CLUSTERS_0_NAME
    group: Cluster
    default: ""
    description: >-
      Name of a cluster set by variables instead of the page.
  - name: KAFKA_CLUSTERS_0_BOOTSTRAPSERVERS
    group: Cluster
    default: ""
    description: >-
      Its bootstrap servers, like 192.168.1.20:9092.
---

# Kafbat UI

Kafbat UI (formerly UI for Apache Kafka) is a web page for managing Apache Kafka clusters. See brokers, topics, partitions and consumer groups, read and send messages, and manage schemas and connectors.

## Features

- Brokers, topics and partitions
- Read, search and send messages
- Consumer groups and lag
- Schema Registry and Kafka Connect
- Several clusters

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8189.
2. Click Configure new cluster and enter your Kafka bootstrap servers.
3. Browse topics and messages.

## Before you install

Start the installation. It is ready in about half a minute. Add your Kafka clusters in the web page. They are saved in /DATA/AppData/kafka-ui/config. The page has no login by default.
