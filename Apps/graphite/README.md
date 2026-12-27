---
site: https://graphiteapp.org/
source: https://github.com/graphite-project/docker-graphite-statsd
keywords: [graphite, statsd, metrics, time series, carbon, grafana]
---

# Graphite

Graphite stores numeric time-series data and draws graphs of it. This image bundles Graphite-web, Carbon and StatsD, so your apps can send metrics over the plaintext protocol or StatsD and you can graph them, or use it as a Grafana data source.

## Features

- Carbon plaintext and pickle protocols
- StatsD built in
- Graphite-web for graphs
- Functions for maths on series
- Grafana data source

## How to use

1. Send metrics to [ZIMAOS-IP-ADDRESS] port 8332, or StatsD to UDP port 8333.
2. Open http://[ZIMAOS-IP-ADDRESS]:8331.
3. Add Graphite in Grafana with this address.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8331 after installing. Apps send metrics to port 8332 (Carbon) or UDP port 8333 (StatsD).
