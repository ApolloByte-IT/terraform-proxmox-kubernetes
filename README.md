# Kubernetes Cluster

Terraform configuration for provisioning a Talos Linux Kubernetes cluster on Proxmox.

The configuration combines two Terraform modules:

- Proxmox VM and Talos/Kubernetes cluster provisioning
- Kubernetes networking and ingress components

***
# Architecture

The cluster runs on Proxmox and consists of:

- Talos Linux control-plane nodes
- Talos Linux worker nodes
- Cilium CNI
- MetalLB load balancer
- Optional Traefik ingress controller
- Terraform-managed Helm releases

The root Terraform module is responsible for wiring the infrastructure and networking modules together.

***
# Usage

You need a Proxmox API token, a datastore for VM disks, a datastore that accepts ISO images, and Ansible with the `kubernetes.core` collection installed on the machine that runs Terraform.

```hcl
provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = var.proxmox_api_token
}

module "kubernetes_cluster" {
  source = "git::https://github.com/ApolloByte-IT/terraform-proxmox-kubernetes-cluster.git?ref=v1.0.0"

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

Set `deploy_network_stack = false` to create the cluster without Cilium, MetalLB and Traefik. The cluster has no CNI until you install one.

Set `client_config_output_directory` to write the `kubectl` and `talosctl` config files to disk. See [Security considerations](#security-considerations) first.

## Known limitations

- Traefik is always installed with the network stack. The root module ignores `traefik_config.enabled`.
- The root module ignores the `namespace` and `helm_values_file` inputs for Cilium, MetalLB and Traefik.

***
# Repository structure

```text
.
├── main.tf
├── variables.tf
├── providers.tf
├── locals.tf
├── modules/
│   ├── cluster-nodes/      # Proxmox VMs and Talos cluster
│   │   └── modules/
│   │       └── qemu-vm/    # Single Proxmox VM
│   └── networking/         # Cilium, MetalLB, Traefik and CoreDNS
└── tests/
```

***

# Running the tests

The tests read the Proxmox connection details from environment variables:

```bash
export PROXMOX_VE_ENDPOINT="https://proxmox.example.com:8006/"
export PROXMOX_VE_API_TOKEN="user@realm!token-name=token-secret"

terraform init
terraform test
```

**Warning:** the integration tests create real VMs on your Proxmox host. Node names, datastores and IP addresses are set in the test files, so change them to suit your environment first. Never commit a real token.

The files in `tests/talos_configs` contain placeholder secrets. They can't be used to build a cluster.

***

# Security considerations

Review these before using the module for anything beyond a home lab:

- **Terraform state contains secrets.** It holds the cluster's private keys, join tokens and admin credentials. Use an encrypted backend with restricted access, and never commit state files.
- **Client config files contain admin credentials.** If you set `client_config_output_directory`, keep that directory out of version control.
- **Pod Security admission is disabled.** The module removes the default Talos `PodSecurity` admission configuration, so privileged pods are not blocked. Add your own policy if you run untrusted workloads.
- **The Traefik dashboard has no authentication.** It is served over plain HTTP on the `web` entry point for the host `traefik-web.lan`. Anyone who can reach the load balancer IP can view it, so don't expose that IP to the internet.
- **Use a dedicated Proxmox API token.** Give it only the permissions it needs rather than using a `root@pam` token, and pass it in through a variable or environment variable.

***

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.15.8 |
| <a name="requirement_helm"></a> [helm](#requirement\_helm) | 3.1.1 |
| <a name="requirement_proxmox"></a> [proxmox](#requirement\_proxmox) | 0.111.1 |

## Providers

No providers.

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_kubernetes_cluster"></a> [kubernetes\_cluster](#module\_kubernetes\_cluster) | ./modules/cluster-nodes | n/a |
| <a name="module_kubernetes_networking"></a> [kubernetes\_networking](#module\_kubernetes\_networking) | ./modules/networking | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_cilium_config"></a> [cilium\_config](#input\_cilium\_config) | Configuration values for Cilium. | <pre>object({<br/>    version   = string<br/>    namespace = optional(string)<br/>  })</pre> | n/a | yes |
| <a name="input_client_config_output_directory"></a> [client\_config\_output\_directory](#input\_client\_config\_output\_directory) | Directory to place the kubectl and talosctl config files for remote connections. | `string` | `null` | no |
| <a name="input_cluster_config"></a> [cluster\_config](#input\_cluster\_config) | Talos Linux configuration values, including the version to deploy, the cluster name, and the extensions to install on the Talos Linux nodes. | <pre>object({<br/>    versions = object({<br/>      talos      = string<br/>      kubernetes = string<br/>      etcd       = optional(string)<br/>    })<br/>    cluster_name = optional(string, "talos-cluster")<br/>    extensions = optional(list(string),<br/>      [<br/>        "siderolabs/intel-ucode",<br/>        "siderolabs/qemu-guest-agent",<br/>        "siderolabs/util-linux-tools"<br/>      ]<br/>    )<br/>    kernel_modules = optional(list(string),<br/>      [<br/>        "virtio_pci",<br/>        "virtio_net",<br/>        "virtio_blk",<br/>        "virtio_rng"<br/>      ]<br/>    )<br/>    download_talos_iso_to_all_nodes = bool<br/>  })</pre> | n/a | yes |
| <a name="input_deploy_network_stack"></a> [deploy\_network\_stack](#input\_deploy\_network\_stack) | Deploy module default networking stack. | `bool` | `true` | no |
| <a name="input_metallb_config"></a> [metallb\_config](#input\_metallb\_config) | Configuration values for MetalLB. | <pre>object({<br/>    version          = string<br/>    namespace        = optional(string)<br/>    pool_name        = string<br/>    address_range    = string<br/>    helm_values_file = optional(string)<br/>  })</pre> | n/a | yes |
| <a name="input_node_configs"></a> [node\_configs](#input\_node\_configs) | The configuration for all nodes in the Kubernetes cluster. Can either be "control" or "worker". | <pre>map(object({<br/>    metadata = object({<br/>      type         = string<br/>      name         = string<br/>      id           = number<br/>      proxmox_node = string<br/>      tags         = optional(list(string))<br/>    })<br/>    system = optional(object({<br/>      tpm_enabled     = bool<br/>      keyboard_layout = string<br/>      bios_type       = string<br/>      }),<br/>      {<br/>        tpm_enabled     = true<br/>        keyboard_layout = "en-gb"<br/>        bios_type       = "ovmf"<br/>    })<br/>    compute = optional(object({<br/>      cpu_cores   = number<br/>      cpu_sockets = number<br/>      cpu_type    = string<br/>      memory_mb   = number<br/>      }),<br/>      {<br/>        cpu_cores   = 2<br/>        cpu_sockets = 1<br/>        cpu_type    = "x86-64-v2-AES"<br/>        memory_mb   = 4096<br/>    })<br/>    storage = object({<br/>      disk_interface = optional(string, "virtio0")<br/>      disk_size_gb   = optional(number, 10)<br/>      disk_datastore = string<br/>      iso_datastore  = string<br/>    })<br/>    networking = object({<br/>      bridge          = optional(string, "vmbr0")<br/>      interface_model = optional(string, "virtio")<br/>      desired_ipv4    = string<br/>      mac_address     = optional(string)<br/>    })<br/>    talos_machine_config_file_path = optional(string)<br/>  }))</pre> | n/a | yes |
| <a name="input_shared_vm_config"></a> [shared\_vm\_config](#input\_shared\_vm\_config) | The shared configuration for both control and worker node VMs. | <pre>object({<br/>    proxmox_pool = object({<br/>      name    = optional(string, "my-k8s-cluster")<br/>      comment = optional(string, "terraform managed kubernetes cluster")<br/>    })<br/>    architecture = optional(string, "amd64")<br/>    networking = object({<br/>      nameservers = optional(list(string), ["1.1.1.1", "1.0.0.1"])<br/>      subnet      = string<br/>      ntp_servers = optional(list(string),<br/>        [<br/>          "0.uk.pool.ntp.org",<br/>          "1.uk.pool.ntp.org",<br/>          "2.uk.pool.ntp.org",<br/>          "3.uk.pool.ntp.org"<br/>        ]<br/>      )<br/>      domain     = string<br/>      gateway    = string<br/>      cidr       = number<br/>      link_alias = optional(string, "primary")<br/>    })<br/>  })</pre> | n/a | yes |
| <a name="input_traefik_config"></a> [traefik\_config](#input\_traefik\_config) | Configuration values for Traefik. | <pre>object({<br/>    enabled          = bool<br/>    version          = optional(string)<br/>    namespace        = optional(string)<br/>    load_balancer_ip = optional(string)<br/>    helm_values_file = optional(string)<br/>  })</pre> | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->
***

# Licence

Released under the [Apache License 2.0](LICENSE).
