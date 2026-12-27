---
site: https://prometheus.io/
source: https://github.com/prometheus/pushgateway
keywords: [pushgateway, prometheus, metrics, batch jobs, cron, monitoring]
---

# Prometheus Pushgateway

The Prometheus Pushgateway lets batch and cron jobs push their metrics when they finish. Prometheus then scrapes them from the Pushgateway like any other target.

## Features

- Push metrics with a simple HTTP call
- Groups metrics by job and instance
- Web page to see and delete groups
- Scraped by Prometheus
- Small and fast

## How to use

1. Push metrics with curl to http://[ZIMAOS-IP-ADDRESS]:8124/metrics/job/myjob.
2. Add [ZIMAOS-IP-ADDRESS]:8124 as a scrape target with honor_labels true in prometheus.yml.
3. Open http://[ZIMAOS-IP-ADDRESS]:8124 to see the pushed groups.

## Before you install

Start the installation. It is ready in a second. Pushed metrics are kept in memory, so they are gone after a restart. The page has no login, so keep it on your home network.
