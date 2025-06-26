storage "file" {
  path    = "/vault/file"
}

listener "tcp" {
  address       = "0.0.0.0:8200"
  tls_cert_file = "/opt/vault/tls/vault-cert.pem"
  tls_key_file  = "/opt/vault/tls/vault-key.pem"
}

disable_mlock = true

api_addr = "https://${DOMAIN}:8200"
cluster_addr = "https://${DOMAIN}:8201"

ui = true