# Momo Store Helm Chart

This Helm chart deploys the **Momo Store** application, which includes a **frontend** and a **backend** service. It supports configuration for resource limits, horizontal pod autoscaling, ingress, and external secrets.

## Structure

```
charts/momo-store/
├── charts/
│   ├── backend/       # Helm subchart for the backend service
│   └── frontend/      # Helm subchart for the frontend service
├── templates/         # Global templates (e.g., external secrets)
├── Chart.yaml
├── values.yaml
```

## Installation

To install the chart with the release name `momo-store`:

```bash
helm install momo-store charts/momo-store -n momo
```

Or to upgrade an existing release:

```bash
helm upgrade momo-store charts/momo-store
```

## Configuration

All configuration values are set in `values.yaml`. Below are the key configurable parameters.

### Backend

```yaml
backend:
  image:
    repository: nexus.selnastol.ru/momo-backend
    tag: 1.0.21390-d216bae5
    pullPolicy: IfNotPresent
    pullSecrets: nexus-credentials
  replicas: 2
  resources:
    requests:
      cpu: 250m
      memory: 256Mi
    limits:
      cpu: 1000m
      memory: 500Mi
  hpa:
    enabled: true
    minReplicas: 2
    maxReplicas: 5
    cpuUtilization: 75
```

### Frontend

```yaml
frontend:
  image:
    repository: nexus.selnastol.ru/momo-frontend
    tag: 1.0.21428-76e8cb5e
    pullPolicy: IfNotPresent
    pullSecrets: nexus-credentials
  replicas: 1
  resources:
    requests:
      cpu: 100m
      memory: 64Mi
    limits:
      cpu: 200m
      memory: 128Mi
  ingress:
    enabled: true
    host: momo.selnastol.ru
```

### External Secrets

The root `templates/externalsecret-docker.yaml` is used for docker image pull secrets.

## Requirements

* Kubernetes 1.18+
* Helm 3.x
* Access to private container registry (`nexus.selnastol.ru`)
