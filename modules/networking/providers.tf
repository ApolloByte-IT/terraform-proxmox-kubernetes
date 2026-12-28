terraform {
  required_version = "~> 1.15.8"

  required_providers {
    talos = {
      source  = "siderolabs/talos"
      version = "0.10.1"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "3.1.1"
    }
    ansible = {
      source  = "ansible/ansible"
      version = "~> 1.4.0"
    }
  }
}
