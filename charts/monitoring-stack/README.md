# Monitoring Stack Helm Chart

This Helm chart deploys a full monitoring stack for the **Momo Store** application, using **Prometheus**, **Grafana**, and **Loki + Promtail**. It includes built-in alerting rules, a Telegram integration for alerts, a preloaded Grafana dashboard, and secure access via TLS.

## Chart Structure

```
charts/monitoring-stack
├── Chart.yaml
├── values.yaml
├── templates/
│   └── certificate.yaml  # TLS certificate for Grafana
└── files/
    └── dashboards/
        └── momo-store.json  # Preconfigured Grafana dashboard
```

## Dependencies

This umbrella chart includes:

* **Prometheus** (metrics + Alertmanager)
* **Grafana** (dashboards, Prometheus/Loki datasources)
* **Loki + Promtail** (log aggregation)

## Installation

Install the chart:

```bash
helm dependency build
helm install monitoring charts/monitoring-stack -n monitoring
```

Or upgrade:

```bash
helm upgrade monitoring charts/monitoring-stack
```

## Configuration Overview

The `values.yaml` file contains detailed configurations. Key highlights:

### Prometheus

* Alertmanager enabled with Telegram integration
* Custom alert rules for:

  * Backend down
  * HTTP 500 errors
  * Latency above 100ms
  * Unexpected status codes on `/metrics`
* Kubernetes pod scraping with annotations
* Light resource limits for server

### Grafana

```yaml
grafana:
  adminUser: admin
  adminPassword: admin123        # ⚠️ Change this in production
  ingress:
    enabled: true
    hosts:
    - grafana.selnastol.ru
    tls:
    - secretName: grafana-general-tls
```

* Automatically connects to Prometheus and Loki
* Dashboards can be loaded via `files/dashboards/momo-store.json`

### Loki + Promtail

* Loki and Promtail enabled
* Promtail scrapes logs from all pods
* Pushes logs to Loki via HTTP

## Alerts via Telegram

Alertmanager sends alerts to a configured Telegram bot using:

```yaml
bot_token: <your-bot-token>
chat_id: <your-chat-id>
```

The default config includes:

* Resolved alerts
* Severity filtering (`critical|warning`)
* Custom alert messages

## Accessing Grafana

Grafana is accessible via:

**URL:** [https://grafana.selnastol.ru](https://grafana.selnastol.ru)
**Default login:** `admin / admin123` (⚠️ change it)

## Requirements

* Kubernetes 1.18+
* Helm 3.x
* NGINX Ingress Controller (for Grafana access)
* Proper TLS secret for `grafana-general-tls`
