output "master_public_ip" {
  description = "Public IP address of the Kubernetes master node"
  value       = yandex_kubernetes_cluster.k8s_zonal_cluster.master[0].external_v4_address
}

output "master_internal_ip" {
  description = "Internal IP address of the Kubernetes master node"
  value       = yandex_kubernetes_cluster.k8s_zonal_cluster.master[0].internal_v4_address
}