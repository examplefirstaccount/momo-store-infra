output "k8s_cluster_endpoint" {
  value = module.k8s_cluster.master_public_ip
}

output "nexus_vault_ip" {
  value = module.nexus_vault.nat_ip_address
}

output "dev_deploy_ip" {
  value = module.dev_deploy.nat_ip_address
}