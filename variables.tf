# -----------------------------------------------------------------------------
# General Configurations
# -----------------------------------------------------------------------------

variable "client_config_output_directory" {
  description = "Directory to place the kubectl and talosctl config files for remote connections."
  type        = string
  default     = null
}

# -----------------------------------------------------------------------------
# Cluster Configurations
# -----------------------------------------------------------------------------

variable "shared_vm_config" {
  description = "The shared configuration for both control and worker node VMs."
  type = object({
    proxmox_pool = object({
      name    = optional(string, "my-k8s-cluster")
      comment = optional(string, "terraform managed kubernetes cluster")
    })
    architecture = optional(string, "amd64")
    networking = object({
      nameservers = optional(list(string), ["1.1.1.1", "1.0.0.1"])
      subnet      = string
      ntp_servers = optional(list(string),
        [
          "0.uk.pool.ntp.org",
          "1.uk.pool.ntp.org",
          "2.uk.pool.ntp.org",
          "3.uk.pool.ntp.org"
        ]
      )
      domain     = string
      gateway    = string
      cidr       = number
      link_alias = optional(string, "primary")
    })
  })

  validation { # domain: valid name
    condition     = can(regex("^([A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?)(\\.([A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?))*$", var.shared_vm_config.networking.domain))
    error_message = "domain must be a valid DNS domain name."
  }

  validation { # subnet: valid subnet with cidr notation
    condition     = can(cidrnetmask(var.shared_vm_config.networking.subnet))
    error_message = "subnet must be a valid network address, plus cidr notation. e.g. 192.168.1.0/24"
  }

  validation { # gateway: valid ipv4 address
    condition     = can(regex(local.ipv4_validation_regex, var.shared_vm_config.networking.gateway))
    error_message = "gateway must be a valid IPv4 address, e.g. 192.168.1.1"
  }

  validation { # valid cidr number 
    condition     = can(regex("^[0-9]{1,2}$", var.shared_vm_config.networking.cidr))
    error_message = "cidr must be valid cidr notation, e.g. 24"
  }
}

variable "cluster_config" {
  description = "Talos Linux configuration values, including the version to deploy, the cluster name, and the extensions to install on the Talos Linux nodes."
  type = object({
    versions = object({
      talos      = string
      kubernetes = string
      etcd       = optional(string)
    })
    cluster_name = optional(string, "talos-cluster")
    extensions = optional(list(string),
      [
        "siderolabs/intel-ucode",
        "siderolabs/qemu-guest-agent",
        "siderolabs/util-linux-tools"
      ]
    )
    kernel_modules = optional(list(string),
      [
        "virtio_pci",
        "virtio_net",
        "virtio_blk",
        "virtio_rng"
      ]
    )
    download_talos_iso_to_all_nodes = bool
  })

  validation { # version syntax check
    condition = alltrue([
      can(regex("^v[0-9]+\\.[0-9]+\\.[0-9]+$", var.cluster_config.versions.talos)),
      can(regex("^v[0-9]+\\.[0-9]+\\.[0-9]+$", var.cluster_config.versions.kubernetes)),
      var.cluster_config.versions.etcd == null ? true : can(regex("^v[0-9]+\\.[0-9]+\\.[0-9]+$", var.cluster_config.versions.etcd))
    ])
    error_message = "versions follow the 'v0.0.0' syntax"
  }
}

variable "node_configs" {
  description = "The configuration for all nodes in the Kubernetes cluster. Can either be \"control\" or \"worker\"."
  type = map(object({
    metadata = object({
      type         = string
      name         = string
      id           = number
      proxmox_node = string
      tags         = optional(list(string))
    })
    system = optional(object({
      tpm_enabled     = bool
      keyboard_layout = string
      bios_type       = string
      }),
      {
        tpm_enabled     = true
        keyboard_layout = "en-gb"
        bios_type       = "ovmf"
    })
    compute = optional(object({
      cpu_cores   = number
      cpu_sockets = number
      cpu_type    = string
      memory_mb   = number
      }),
      {
        cpu_cores   = 2
        cpu_sockets = 1
        cpu_type    = "x86-64-v2-AES"
        memory_mb   = 4096
    })
    storage = object({
      disk_interface = optional(string, "virtio0")
      disk_size_gb   = optional(number, 10)
      disk_datastore = string
      iso_datastore  = string
    })
    networking = object({
      bridge          = optional(string, "vmbr0")
      interface_model = optional(string, "virtio")
      desired_ipv4    = string
      mac_address     = optional(string)
    })
    talos_machine_config_file_path = optional(string)
  }))

  validation { # type: either control or worker
    condition = alltrue([
      for node in var.node_configs :
      node.metadata.type == "controller" || node.metadata.type == "worker"
    ])
    error_message = "node_configs type can only be either \"controller\" or \"worker\""
  }

  validation { # 1 control and 1 worker node are configured
    condition = (
      anytrue([for node in var.node_configs : node.metadata.type == "controller"]) &&
      anytrue([for node in var.node_configs : node.metadata.type == "worker"])
    )

    error_message = "node_configs must contain at least one control node and one worker node."
  }

  validation { # desired_ipv4: valid ipv4 address
    condition = alltrue([
      for node in var.node_configs :
      can(regex(local.ipv4_validation_regex, node.networking.desired_ipv4))
    ])
    error_message = "each node desired_ipv4 must be a valid IPv4 address, e.g. 192.168.1.143"
  }

  validation { # vm_id: valid value
    condition = alltrue([
      for node in var.node_configs :
      can(regex("^[1-9][0-9]{2,8}$", tostring(node.metadata.id)))
    ])

    error_message = "Each node vm_id must be within the 100-999999999 range."
  }

  validation { # minimum requirement: control node cpu_cores
    condition = alltrue([
      for node in var.node_configs :
      (try(node.resources.cpu_cores, null) == null ? true : node.resources.cpu_cores >= 2)
      if node.metadata.type == "controller"
    ])
    error_message = "control cpu_cores must be >= 2"
  }

  validation { # minimum requirement: control node cpu_sockets
    condition = alltrue([
      for node in var.node_configs :
      (try(node.resources.cpu_sockets, null) == null ? true : node.resources.cpu_sockets >= 1)
      if node.metadata.type == "controller"
    ])
    error_message = "control cpu_sockets must be > 0"
  }

  validation { # minimum requirement: control node memory_gb
    condition = alltrue([
      for node in var.node_configs :
      (try(node.resources.memory_mb, null) == null ? true : node.resources.memory_mb >= 4096)
      if node.metadata.type == "controller"
    ])
    error_message = "control memory must be >= 4096 MB"
  }

  validation { # minimum requirement: control node disk_size_gb
    condition = alltrue([
      for node in var.node_configs :
      (try(node.resources.disk_size_gb, null) == null ? true : node.resources.disk_size_gb >= 10)
      if node.metadata.type == "controller"
    ])
    error_message = "control disk_size must be >= 10 GB"
  }

  validation { # minimum requirement: worker node cpu_cores
    condition = alltrue([
      for node in var.node_configs :
      (try(node.resources.cpu_cores, null) == null ? true : node.resources.cpu_cores >= 1)
      if node.metadata.type == "worker"
    ])
    error_message = "worker cpu_cores must be >= 1"
  }

  validation { # minimum requirement: worker node cpu_sockets
    condition = alltrue([
      for node in var.node_configs :
      (try(node.resources.cpu_sockets, null) == null ? true : node.resources.cpu_sockets >= 1)
      if node.metadata.type == "worker"
    ])
    error_message = "worker cpu_sockets must be > 1"
  }

  validation { # minimum requirement: worker node memory_gb
    condition = alltrue([
      for node in var.node_configs :
      (try(node.resources.memory_mb, null) == null ? true : node.resources.memory_mb >= 4096)
      if node.metadata.type == "worker"
    ])
    error_message = "worker memory must be >= 4096 MB"
  }

  validation { # minimum requirement: worker node disk_size_gb
    condition = alltrue([
      for node in var.node_configs :
      (try(node.resources.disk_size_gb, null) == null ? true : node.resources.disk_size_gb >= 10)
      if node.metadata.type == "worker"
    ])
    error_message = "worker disk_size must be >= 10 GB"
  }

  validation { # talos_machine_config_file: file exists
    condition = alltrue([
      for node in var.node_configs :
      node.talos_machine_config_file_path == null ||
      node.talos_machine_config_file_path == "" ||
      fileexists(node.talos_machine_config_file_path)
    ])
    error_message = "Talos machine config file does not exist"
  }

  validation { # storage: disk_interface is correct type
    condition = alltrue([
      for node in var.node_configs :
      can(regex("^(virtio|scsi|sata)[0-9]+$", node.storage.disk_interface))
    ])
    error_message = "node_configs.storage.disk_interface must start with virtio, scsi, or sata and end in a number."
  }
}

# -----------------------------------------------------------------------------
# Cluster Network Configuration
# -----------------------------------------------------------------------------

variable "deploy_network_stack" {
  description = "Deploy module default networking stack."
  type        = bool
  default     = true
}

variable "cilium_config" {
  description = "Configuration values for Cilium."
  type = object({
    version   = string
    namespace = optional(string)
  })
}

variable "metallb_config" {
  description = "Configuration values for MetalLB."
  type = object({
    version          = string
    namespace        = optional(string)
    pool_name        = string
    address_range    = string
    helm_values_file = optional(string)
  })
}

variable "traefik_config" {
  description = "Configuration values for Traefik."
  type = object({
    enabled          = bool
    version          = optional(string)
    namespace        = optional(string)
    load_balancer_ip = optional(string)
    helm_values_file = optional(string)
  })
}
