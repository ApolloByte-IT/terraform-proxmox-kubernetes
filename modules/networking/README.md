# Kubernetes Networking Terraform Module

Terraform module for deploying and configuring Kubernetes networking components with Helm and Ansible.

The module deploys:

- Cilium CNI
- MetalLB load balancer - optionally configurable
- Optional Traefik ingress controller - optionally configurable
- CoreDNS LAN DNS forwarding
- MetalLB CRDs and IP address pools
- Kubernetes readiness checks

## Requirements

A Kubernetes cluster must already exist before applying this module.

***
# Usage

The calling module must configure the Helm provider with access to the cluster. This example uses the outputs of the `cluster-nodes` module.

```hcl
provider "helm" {
  kubernetes = {
    host                   = module.kubernetes_cluster.k8s_control_host
    client_certificate     = base64decode(module.kubernetes_cluster.kubernetes_client_configuration.client_certificate)
    client_key             = base64decode(module.kubernetes_cluster.kubernetes_client_configuration.client_key)
    cluster_ca_certificate = base64decode(module.kubernetes_cluster.kubernetes_client_configuration.ca_certificate)
  }
}

module "kubernetes_networking" {
  source = "git::https://github.com/ApolloByte-IT/terraform-proxmox-kubernetes-cluster.git//modules/networking?ref=v1.0.0"

  node_ips                   = module.kubernetes_cluster.node_ips
  talos_client_configuration = module.kubernetes_cluster.talos_client_configuration
  kubectl_config             = module.kubernetes_cluster.kubectl_config
  dns_servers                = ["1.1.1.1", "1.0.0.1"]

  cilium_config = {
    version = "1.18.5"
  }

  metallb_config = {
    version       = "0.15.3"
    pool_name     = "primary-pool"
    address_range = "192.168.1.100-192.168.1.150"
  }

  traefik_config = {
    enabled          = true
    version          = "v38.0.1"
    load_balancer_ip = "192.168.1.100"
  }
}
```

***

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.15.8 |
| <a name="requirement_ansible"></a> [ansible](#requirement\_ansible) | ~> 1.4.0 |
| <a name="requirement_helm"></a> [helm](#requirement\_helm) | 3.1.1 |
| <a name="requirement_talos"></a> [talos](#requirement\_talos) | 0.10.1 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_helm"></a> [helm](#provider\_helm) | 3.1.1 |
| <a name="provider_talos"></a> [talos](#provider\_talos) | 0.10.1 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [helm_release.cilium](https://registry.terraform.io/providers/hashicorp/helm/3.1.1/docs/resources/release) | resource |
| [helm_release.metallb](https://registry.terraform.io/providers/hashicorp/helm/3.1.1/docs/resources/release) | resource |
| [helm_release.traefik](https://registry.terraform.io/providers/hashicorp/helm/3.1.1/docs/resources/release) | resource |
| [talos_cluster_health.api_readiness_test](https://registry.terraform.io/providers/siderolabs/talos/0.10.1/docs/data-sources/cluster_health) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_cilium_config"></a> [cilium\_config](#input\_cilium\_config) | Configuration values for Cilium. | <pre>object({<br/>    version   = string<br/>    namespace = optional(string)<br/>  })</pre> | n/a | yes |
| <a name="input_dns_servers"></a> [dns\_servers](#input\_dns\_servers) | The dns\_servers for the Kubernetes cluster. | `list(string)` | n/a | yes |
| <a name="input_kubectl_config"></a> [kubectl\_config](#input\_kubectl\_config) | The configuration to use with the kubectl CLI tool to manage the Kubernetes cluster. | `string` | n/a | yes |
| <a name="input_metallb_config"></a> [metallb\_config](#input\_metallb\_config) | Configuration values for MetalLB. | <pre>object({<br/>    version          = string<br/>    namespace        = optional(string)<br/>    pool_name        = string<br/>    address_range    = string<br/>    helm_values_file = optional(string)<br/>  })</pre> | n/a | yes |
| <a name="input_node_ips"></a> [node\_ips](#input\_node\_ips) | All node IPs in the cluster. | <pre>object({<br/>    control_nodes = list(string)<br/>    worker_nodes  = list(string)<br/>  })</pre> | n/a | yes |
| <a name="input_talos_client_configuration"></a> [talos\_client\_configuration](#input\_talos\_client\_configuration) | Configuration used to connect to the Kubernetes cluster. | <pre>object({<br/>    ca_certificate     = string<br/>    client_certificate = string<br/>    client_key         = string<br/>  })</pre> | n/a | yes |
| <a name="input_traefik_config"></a> [traefik\_config](#input\_traefik\_config) | Configuration values for Traefik. | <pre>object({<br/>    enabled          = bool<br/>    version          = optional(string)<br/>    namespace        = optional(string)<br/>    load_balancer_ip = optional(string)<br/>    helm_values_file = optional(string)<br/>  })</pre> | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->