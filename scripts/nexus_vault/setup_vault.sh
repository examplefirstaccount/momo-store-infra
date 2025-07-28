#!/bin/bash

# Init unseal keys and init root token
docker exec -it vault /bin/sh
vault status
vault operator init \
  -key-shares=5 \
  -key-threshold=3 \
  -format=json > vault-keys.json

# Unseal the Vault
vault operator unseal <unseal_key_1>  # From vault-keys.json
vault operator unseal <unseal_key_2>  # From vault-keys.json
vault operator unseal <unseal_key_3>  # From vault-keys.json

# Login with root token
export VAULT_TOKEN="hvs.abc123..."  # From vault-keys.json
vault login $VAULT_TOKEN

# Optional: Add user and password auth method and create admin user 
vault policy write admin - <<EOF
path "*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}
EOF
vault auth enable userpass
vault write auth/userpass/users/admin \
  password=password \
  policies=admin

# Add kubernetes auth method
vault auth enable kubernetes
vault write auth/kubernetes/config \
  token_reviewer_jwt="$SA_JWT_TOKEN" \
  kubernetes_host="$K8S_HOST" \
  kubernetes_ca_cert="$SA_CA_CRT"
  # issuer="$K8S_ISSUER"

# Enable kv-v2 at path kvv2/
vault secrets enable -path=kvv2 kv-v2

# Write Nexus creds for argocd
vault kv put kvv2/argocd/helm-repo \
  url="https://nexus.example.com/repository/helm/" \
  username="user" \
  password="pass"

# Create Vault policy for argocd
vault policy write argocd-policy - <<EOF
path "kvv2/data/argocd/*" {
    capabilities = ["read", "list"]
}
EOF

# Create Vault role for argocd
vault write auth/kubernetes/role/argocd-role \
  bound_service_account_names=eso-argocd-sa \
  bound_service_account_namespaces=argocd \
  token_policies=argocd-policy \
  ttl=24h

# Write Nexus cred for momo
vault kv put kvv2/momo/docker \
  registry="nexus.example.com" \
  username="user" \
  password="pass"

# Create Vault policy for momo
vault policy write momo-policy - <<EOF
path "kvv2/data/momo/*" {
    capabilities = ["read", "list"]
}
EOF

# Create Vault role for momo
vault write auth/kubernetes/role/momo-role \
  bound_service_account_names=eso-momo-sa \
  bound_service_account_namespaces=momo \
  token_policies=momo-policy \
  ttl=24h
