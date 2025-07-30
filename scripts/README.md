# Infrastructure Setup Scripts

This folder contains utility scripts and configuration files to help **set up and manage the infrastructure** for the Momo Store project. These scripts are intended as **guides and automation helpers**—they may require manual steps or adjustments depending on your environment.

---

## Folder Overview

### `docker/`

* **`setup_docker.sh`** – Installs Docker and configures it for use on the host.

### `k3s/`

Scripts and manifests to set up a **local K3s Kubernetes cluster** with all required components.

* **`setup_k3s_cluster.sh`** – Sets up:

  * K3s
  * Helm
  * MetalLB (LoadBalancer)
  * NGINX Ingress Controller
  * Cert Manager
  * ArgoCD
  * External Secrets Operator

* **`argocd/secretstore.yaml`** – External Secrets configuration for ArgoCD.

* **`momo/secretstore.yaml`** – External Secrets configuration for the Momo Store app.

### `nexus/`

Sets up **Nexus Repository Manager** via Docker Compose.

* **`docker-compose.yml`** – Nexus setup with volume mounts.
* **`init-letsencrypt.sh`** – Script to issue TLS certificates using Let's Encrypt.
* **`nginx.conf`** – NGINX reverse proxy config.
* **`setup_nexus.sh`** – Automates the deployment and configuration.

### `nexus_vault/`

Combined setup for **Nexus + HashiCorp Vault** via Docker Compose.
Recommended for **low-resource environments**.

* Includes configs for both services and automated TLS setup.
* **`setup.sh`** – Orchestrates full stack startup.
* **`setup_vault.sh`** – Vault-specific setup.

### `vault/`

Deploys **Vault as a Linux service**, using the Docker image under the hood.

* **`vault.service`** – Systemd service definition.
* **`setup_vault.sh`** – Script to configure and enable Vault.
* **`config.hcl`** – Vault server configuration.

---

## Notes

* These scripts **may not run end-to-end automatically** on all systems.
* Review and adapt scripts to your environment (e.g., networking, OS, DNS).
* Certificates and secrets are **not managed securely by default**—do not use in production as-is.
* Ensure dependencies like `docker`, `helm`, `kubectl`, and `openssl` are installed where required.
