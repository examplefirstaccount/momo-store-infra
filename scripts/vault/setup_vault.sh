#!/bin/bash
set -e

DOMAIN="yourdomain.com"
EMAIL="you@example.com"
VAULT_VERSION="1.11.3"
VAULT_PORT=8200

sudo apt update
sudo apt install -y certbot
sudo certbot certonly --standalone --preferred-challenges http \
  -d $DOMAIN --agree-tos --email $EMAIL --non-interactive

sudo mkdir -p /opt/vault/{config,file,logs,tls}

sudo cp /etc/letsencrypt/live/$DOMAIN/fullchain.pem /opt/vault/tls/vault-cert.pem
sudo cp /etc/letsencrypt/live/$DOMAIN/privkey.pem /opt/vault/tls/vault-key.pem
sudo chmod 644 /opt/vault/tls/vault-*.pem
sudo chown root:docker /opt/vault/tls/vault-*.pem

sudo tee /etc/systemd/system/vault.service > /dev/null << EOF
[Unit]
Description=HashiCorp Vault Service (Docker container)
After=network-online.target docker.service
Wants=network-online.target
Requires=docker.service

[Service]
TimeoutStartSec=0
Restart=always
Environment=VAULT_VERSION=$VAULT_VERSION
Environment=VAULT_PORT=$VAULT_PORT

ExecStartPre=-/usr/bin/docker exec vault stop
ExecStartPre=-/usr/bin/docker rm vault
ExecStartPre=/usr/bin/docker pull vault:${VAULT_VERSION}

ExecStart=/usr/bin/docker run --rm --name vault \
    --cap-add=IPC_LOCK \
    -v /opt/vault/config:/vault/config \
    -v /opt/vault/file:/vault/file \
    -v /opt/vault/logs:/vault/logs \
    -v /opt/vault/tls/vault-cert.pem:/opt/vault/tls/vault-cert.pem:ro \
    -v /opt/vault/tls/vault-key.pem:/opt/vault/tls/vault-key.pem:ro \
    -e VAULT_ADDR="https://0.0.0.0:${VAULT_PORT}" \
    -p ${VAULT_PORT}:${VAULT_PORT} \
    vault:${VAULT_VERSION} server

[Install]
WantedBy=default.target
EOF

sudo tee /opt/vault/config/config.hcl > /dev/null << EOF
storage "file" {
  path    = "/vault/file"
}

listener "tcp" {
  address       = "0.0.0.0:${VAULT_PORT}"
  tls_cert_file = "/opt/vault/tls/vault-cert.pem"
  tls_key_file  = "/opt/vault/tls/vault-key.pem"
}

disable_mlock = true

api_addr = "https://${DOMAIN}:8200"
cluster_addr = "https://${DOMAIN}:8201"

ui = true
EOF

sudo systemctl daemon-reload
sudo systemctl enable vault --now
sudo systemctl status vault --no-pager

sudo tee /etc/letsencrypt/renewal-hooks/deploy/restart-vault.sh > /dev/null << 'EOF'
#!/bin/bash
systemctl restart vault
EOF
sudo chmod +x /etc/letsencrypt/renewal-hooks/deploy/restart-vault.sh

echo "Monitor logs with: sudo journalctl -u vault -f"
