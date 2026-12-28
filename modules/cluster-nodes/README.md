# Talos Cluster Proxmox Terraform Module

Terraform module for provisioning a Talos Linux Kubernetes cluster on Proxmox VE.

The module creates:

- Proxmox VM pools
- Talos Linux installation media
- Control-plane VMs
- Worker VMs
- Talos machine configurations
- Talos cluster bootstrap
- Kubernetes kubeconfig
- `talosctl` configuration
- Client configuration files

***
# Requirements

The Proxmox environment must provide:

- API access
- A datastore for the Talos ISO
- A datastore for VM disks
- Network connectivity between all cluster nodes

***
# Usage

```hcl
provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = var.proxmox_api_token
}

module "kubernetes_cluster" {
  source = "git::https://github.com/ApolloByte-IT/terraform-proxmox-kubernetes-cluster.git//modules/cluster-nodes?ref=v1.0.0"

  shared_vm_config = {
    proxmox_pool = {
      name = "k8s-cluster"
    }
    networking = {
      subnet  = "192.168.1.0/24"
      gateway = "192.168.1.1"
      cidr    = 24
      domain  = "lan"
    }
  }

  cluster_config = {
    cluster_name = "talos-cluster"
    versions = {
      talos      = "v1.12.6"
      kubernetes = "v1.35.0"
    }
    download_talos_iso_to_all_nodes = false
  }

  node_configs = {
    control-1 = {
      metadata = {
        type         = "controller"
        name         = "k8s-control-1"
        id           = 801
        proxmox_node = "pve1"
      }
      storage = {
        disk_size_gb   = 50
        disk_datastore = "vm-storage"
        iso_datastore  = "iso"
      }
      networking = {
        desired_ipv4 = "192.168.1.171"
      }
    }
    worker-1 = {
      metadata = {
        type         = "worker"
        name         = "k8s-worker-1"
        id           = 811
        proxmox_node = "pve1"
      }
      storage = {
        disk_size_gb   = 50
        disk_datastore = "vm-storage"
        iso_datastore  = "iso"
      }
      networking = {
        desired_ipv4 = "192.168.1.181"
      }
    }
  }
}
```

***

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.15.8 |
| <a name="requirement_local"></a> [local](#requirement\_local) | 2.9.0 |
| <a name="requirement_proxmox"></a> [proxmox](#requirement\_proxmox) | 0.111.1 |
| <a name="requirement_talos"></a> [talos](#requirement\_talos) | 0.10.1 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_local"></a> [local](#provider\_local) | 2.9.0 |
| <a name="provider_proxmox"></a> [proxmox](#provider\_proxmox) | 0.111.1 |
| <a name="provider_talos"></a> [talos](#provider\_talos) | 0.10.1 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_cluster_nodes"></a> [cluster\_nodes](#module\_cluster\_nodes) | ./modules/qemu-vm | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [local_file.config_files](https://registry.terraform.io/providers/hashicorp/local/2.9.0/docs/resources/file) | resource |
| [proxmox_download_file.talos_iso](https://registry.terraform.io/providers/bpg/proxmox/0.111.1/docs/resources/download_file) | resource |
| [proxmox_virtual_environment_pool.talos_vms](https://registry.terraform.io/providers/bpg/proxmox/0.111.1/docs/resources/virtual_environment_pool) | resource |
| [talos_cluster_kubeconfig.this](https://registry.terraform.io/providers/siderolabs/talos/0.10.1/docs/resources/cluster_kubeconfig) | resource |
| [talos_image_factory_schematic.this](https://registry.terraform.io/providers/siderolabs/talos/0.10.1/docs/resources/image_factory_schematic) | resource |
| [talos_machine_bootstrap.bootstrap_controllers](https://registry.terraform.io/providers/siderolabs/talos/0.10.1/docs/resources/machine_bootstrap) | resource |
| [talos_machine_configuration_apply.controller](https://registry.terraform.io/providers/siderolabs/talos/0.10.1/docs/resources/machine_configuration_apply) | resource |
| [talos_machine_configuration_apply.worker](https://registry.terraform.io/providers/siderolabs/talos/0.10.1/docs/resources/machine_configuration_apply) | resource |
| [talos_machine_secrets.this](https://registry.terraform.io/providers/siderolabs/talos/0.10.1/docs/resources/machine_secrets) | resource |
| [talos_client_configuration.this](https://registry.terraform.io/providers/siderolabs/talos/0.10.1/docs/data-sources/client_configuration) | data source |
| [talos_image_factory_extensions_versions.this](https://registry.terraform.io/providers/siderolabs/talos/0.10.1/docs/data-sources/image_factory_extensions_versions) | data source |
| [talos_image_factory_urls.this](https://registry.terraform.io/providers/siderolabs/talos/0.10.1/docs/data-sources/image_factory_urls) | data source |
| [talos_image_factory_versions.this](https://registry.terraform.io/providers/siderolabs/talos/0.10.1/docs/data-sources/image_factory_versions) | data source |
| [talos_machine_configuration.controller](https://registry.terraform.io/providers/siderolabs/talos/0.10.1/docs/data-sources/machine_configuration) | data source |
| [talos_machine_configuration.worker](https://registry.terraform.io/providers/siderolabs/talos/0.10.1/docs/data-sources/machine_configuration) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_client_config_output_directory"></a> [client\_config\_output\_directory](#input\_client\_config\_output\_directory) | Directory to place the kubectl and talosctl config files for remote connections. | `string` | `null` | no |
| <a name="input_cluster_config"></a> [cluster\_config](#input\_cluster\_config) | Talos Linux configuration values, including the version to deploy, the cluster name, and the extensions to install on the Talos Linux nodes. | <pre>object({<br/>    versions = object({<br/>      talos      = string<br/>      kubernetes = string<br/>      etcd       = optional(string)<br/>    })<br/>    cluster_name = optional(string, "talos-cluster")<br/>    extensions = optional(list(string),<br/>      [<br/>        "siderolabs/intel-ucode",<br/>        "siderolabs/qemu-guest-agent",<br/>        "siderolabs/util-linux-tools"<br/>      ]<br/>    )<br/>    kernel_modules = optional(list(string),<br/>      [<br/>        "virtio_pci",<br/>        "virtio_net",<br/>        "virtio_blk",<br/>        "virtio_rng"<br/>      ]<br/>    )<br/>    download_talos_iso_to_all_nodes = bool<br/>  })</pre> | n/a | yes |
| <a name="input_node_configs"></a> [node\_configs](#input\_node\_configs) | The configuration for all nodes in the Kubernetes cluster. Can either be "control" or "worker". | <pre>map(object({<br/>    metadata = object({<br/>      type         = string<br/>      name         = string<br/>      id           = number<br/>      proxmox_node = string<br/>      tags         = optional(list(string))<br/>    })<br/>    system = optional(object({<br/>      tpm_enabled     = bool<br/>      keyboard_layout = string<br/>      bios_type       = string<br/>      }),<br/>      {<br/>        tpm_enabled     = true<br/>        keyboard_layout = "en-gb"<br/>        bios_type       = "ovmf"<br/>    })<br/>    compute = optional(object({<br/>      cpu_cores   = number<br/>      cpu_sockets = number<br/>      cpu_type    = string<br/>      memory_mb   = number<br/>      }),<br/>      {<br/>        cpu_cores   = 2<br/>        cpu_sockets = 1<br/>        cpu_type    = "x86-64-v2-AES"<br/>        memory_mb   = 4096<br/>    })<br/>    storage = object({<br/>      disk_interface = optional(string, "virtio0")<br/>      disk_size_gb   = optional(number, 10)<br/>      disk_datastore = string<br/>      iso_datastore  = string<br/>    })<br/>    networking = object({<br/>      bridge          = optional(string, "vmbr0")<br/>      interface_model = optional(string, "virtio")<br/>      desired_ipv4    = string<br/>      mac_address     = optional(string)<br/>    })<br/>    talos_machine_config_file_path = optional(string)<br/>  }))</pre> | n/a | yes |
| <a name="input_shared_vm_config"></a> [shared\_vm\_config](#input\_shared\_vm\_config) | The shared configuration for both control and worker node VMs. | <pre>object({<br/>    proxmox_pool = object({<br/>      name    = optional(string, "my-k8s-cluster")<br/>      comment = optional(string, "terraform managed kubernetes cluster")<br/>    })<br/>    architecture = optional(string, "amd64")<br/>    networking = object({<br/>      nameservers = optional(list(string), ["1.1.1.1", "1.0.0.1"])<br/>      subnet      = string<br/>      ntp_servers = optional(list(string),<br/>        [<br/>          "0.uk.pool.ntp.org",<br/>          "1.uk.pool.ntp.org",<br/>          "2.uk.pool.ntp.org",<br/>          "3.uk.pool.ntp.org"<br/>        ]<br/>      )<br/>      domain     = string<br/>      gateway    = string<br/>      cidr       = number<br/>      link_alias = optional(string, "primary")<br/>    })<br/>  })</pre> | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_k8s_control_host"></a> [k8s\_control\_host](#output\_k8s\_control\_host) | The Kubernetes control node host to configure the Helm provider with |
| <a name="output_kubectl_config"></a> [kubectl\_config](#output\_kubectl\_config) | The configuration to use with the kubectl CLI tool to manage the Kubernetes cluster. |
| <a name="output_kubernetes_client_configuration"></a> [kubernetes\_client\_configuration](#output\_kubernetes\_client\_configuration) | Configuration used to connect to the Kubernetes cluster. |
| <a name="output_node_ips"></a> [node\_ips](#output\_node\_ips) | All node IPs in the cluster. |
| <a name="output_talos_client_configuration"></a> [talos\_client\_configuration](#output\_talos\_client\_configuration) | Configuration used to connect to the Talos cluster. |
<!-- END_TF_DOCS -->