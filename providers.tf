terraform {
  required_version = "~> 1.15.8"

  required_providers {
    # Kept so that callers and tests configuring this provider resolve to bpg/proxmox.
    # tflint-ignore: terraform_unused_required_providers
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.111.1"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "3.1.1"
    }
  }
}

provider "helm" {
  kubernetes = {
    host                   = module.kubernetes_cluster.k8s_control_host
    client_certificate     = base64decode(module.kubernetes_cluster.kubernetes_client_configuration.client_certificate)
    client_key             = base64decode(module.kubernetes_cluster.kubernetes_client_configuration.client_key)
    cluster_ca_certificate = base64decode(module.kubernetes_cluster.kubernetes_client_configuration.ca_certificate)
  }
}
