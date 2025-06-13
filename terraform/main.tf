module "network" {
  source     = "./modules/yc-network"
}

module "k8s_cluster" {
  source     = "./modules/yc-k8s-cluster"
  zone       = var.zone
  folder_id  = var.folder_id
}

module "nexus_vault" {
  source       = "./modules/yc-compute-instance"
  name         = "nexus-vault"
  zone         = var.zone
  subnet_id    = module.network.yandex_vpc_subnets[var.zone].id
  ssh_pub_file = "~/.ssh/id_personal.pub"
  cores        = 2
  memory       = 4
}

module "dev_deploy" {
  source       = "./modules/yc-compute-instance"
  name         = "dev-deploy"
  zone         = var.zone
  subnet_id    = module.network.yandex_vpc_subnets[var.zone].id
  ssh_pub_file = "~/.ssh/id_personal.pub"
  cores        = 2
  memory       = 4
}