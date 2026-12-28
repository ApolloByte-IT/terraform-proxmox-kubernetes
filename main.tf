module "kubernetes_cluster" {
  source = "./modules/cluster-nodes"

  # Cluster Configuration
  shared_vm_config = var.shared_vm_config
  node_configs     = var.node_configs
  cluster_config   = var.cluster_config

  # Generic Configuration
  client_config_output_directory = var.client_config_output_directory
}

module "kubernetes_networking" {
  count = var.deploy_network_stack ? 1 : 0

  source = "./modules/networking"

  node_ips                   = module.kubernetes_cluster.node_ips
  talos_client_configuration = module.kubernetes_cluster.talos_client_configuration

  kubectl_config = module.kubernetes_cluster.kubectl_config
  dns_servers    = var.shared_vm_config.networking.nameservers

  cilium_config = {
    version = var.cilium_config.version
  }

  metallb_config = {
    version       = var.metallb_config.version
    pool_name     = var.metallb_config.pool_name
    address_range = var.metallb_config.address_range
  }

  traefik_config = {
    enabled          = true
    version          = var.traefik_config.version
    load_balancer_ip = var.traefik_config.load_balancer_ip
  }
}
