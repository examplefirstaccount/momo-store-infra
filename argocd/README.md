# ArgoCD Configurations

Contains ArgoCD application and repository configurations.

## Files

- **`externalsecret-repo.yaml`**  
  ExternalSecret that pulls Helm repo credentials from Vault and creates an ArgoCD-compatible repository secret.

- **`momo-store.yaml`**  
  ArgoCD Application that deploys the `momo-store` Helm chart from Nexus repository (version `0.1.*`) to the `momo` namespace.

## Quick Start

```bash
kubectl apply -f externalsecret-repo.yaml
kubectl apply -f momo-store.yaml
```

**Requirements:**  
- ArgoCD installed  
- External Secrets Operator  
