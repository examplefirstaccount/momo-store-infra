variable "zone" {
  description = "Y.Cloud zone for k8s cluster"
  type        = string
}

variable "folder_id" {
  description = "Y.Cloud folder id of the cloud"
  type        = string
  sensitive   = true
}

variable "v4_cidr_blocks" {
  description = "IPv4 address range for the subnet in CIDR notation"
  type        = string
  default     = "192.168.0.0/16" # "10.1.0.0/16"
}

variable "k8s_version" {
  description = "Version of kubernetes"
  type        = string
  default     = "1.21"
}

variable "platform_id" {
  description = "The type of virtual machine to create. More info here: https://yandex.cloud/en/docs/compute/concepts/vm-platforms"
  type        = string
  default     = "standard-v1"
}

variable "node_cores" {
  description = "Number of cores per node"
  type        = number
  default     = 2
}

variable "node_memory" {
  description = "RAM size in GB per node"
  type        = number
  default     = 3
}

variable "node_core_fraction" {
  description = "CPU core performance percentage for worker nodes"
  type        = number
  default     = 100
}

variable "disk_type" {
  description = "Permanent storage type"
  type        = string
  default     = "network-nvme"
}

variable "disk_size" {
  description = "Permanent storage size in GB"
  type        = number
  default     = 50
}

variable "nodes_count" {
  description = "Number of nodes in cluster"
  type        = number
  default     = 2
}