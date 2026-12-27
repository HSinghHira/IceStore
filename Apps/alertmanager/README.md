---
site: https://prometheus.io/docs/alerting/latest/alertmanager/
source: https://github.com/prometheus/alertmanager
keywords: [alertmanager, prometheus, alerts, monitoring, notifications, pagerduty]
---

# Prometheus Alertmanager

Alertmanager receives alerts from Prometheus and other tools, groups and removes duplicates, and sends them to email, Slack, PagerDuty, webhooks and more. Its web page shows active alerts and lets you silence them.

## Features

- Grouping and de-duplication
- Email, Slack, PagerDuty and webhooks
- Silences and inhibition rules
- Web page for alerts
- High availability

## How to use

1. Edit alertmanager.yml in /DATA/AppData/alertmanager/config with your receivers.
2. Point Prometheus at [ZIMAOS-IP-ADDRESS]:8328.
3. Open http://[ZIMAOS-IP-ADDRESS]:8328 to see alerts.

## Before you install

Put alertmanager.yml in /DATA/AppData/alertmanager/config before the first start; the project's example works as a start. Open http://[ZIMAOS-IP-ADDRESS]:8328 to see alerts. The page has no login, so keep it on your home network.
