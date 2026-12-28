# -----------------------------------------------------------------------------
# Talos Image Factory Configurations
# -----------------------------------------------------------------------------

data "talos_image_factory_versions" "this" {
  filters = {
    stable_versions_only = true
  }
}

data "talos_image_factory_extensions_versions" "this" {
  talos_version = local.talos_version

  filters = {
    names = var.cluster_config.extensions
  }
}

data "talos_image_factory_urls" "this" {
  talos_version = data.talos_image_factory_extensions_versions.this.talos_version
  schematic_id  = talos_image_factory_schematic.this.id
  platform      = "metal"
  architecture  = var.shared_vm_config.architecture
}

# -----------------------------------------------------------------------------
# Talos Configurations
# -----------------------------------------------------------------------------

data "talos_machine_configuration" "controller" {
  for_each = local.control_nodes

  depends_on = [talos_machine_secrets.this]

  cluster_name     = var.cluster_config.cluster_name
  machine_type     = "controlplane"
  cluster_endpoint = local.control_plane_endpoint
  machine_secrets  = talos_machine_secrets.this.machine_secrets
  talos_version    = local.talos_version

  config_patches = [
    yamlencode({ # Machine & Cluster
      machine = {
        install = {
          image = data.talos_image_factory_urls.this.urls.installer
          diskSelector = {
            size = ">= ${each.value.disk_size}GB"
          }
          legacyBIOSSupport = false
        }
        kubelet = {
          image = "ghcr.io/siderolabs/kubelet:${var.cluster_config.versions.kubernetes}-fat"
          nodeIP = {
            validSubnets = [var.shared_vm_config.networking.subnet]
          }
        }
        certSANs = [
          each.value.static_ipv4,
          "localhost"
        ]
      }
      cluster = {
        network = {
          cni = {
            name = "none"
          }
        }
        adminKubeconfig = {
          certLifetime = "3000h0m0s"
        }
        etcd = {
          # image             = "registry.k8s.io/etcd:${var.cluster_config.versions.etcd}"
          advertisedSubnets = [var.shared_vm_config.networking.subnet]
        }
        proxy = {
          disabled = true
        }
        apiServer = {
          admissionControl = [
            {
              name     = "PodSecurity"
              "$patch" = "delete"
            }
          ]
        }
      }
    }),
    yamlencode({ # HostnameConfig
      apiVersion = "v1alpha1"
      kind       = "HostnameConfig"
      hostname   = each.value.name
      auto       = "off"
    }),
    yamlencode({ # LinkAliasConfig
      apiVersion = "v1alpha1"
      kind       = "LinkAliasConfig"
      name       = var.shared_vm_config.networking.link_alias
      selector = {
        match = "mac(link.permanent_addr) == \"${each.value.mac_address}\""
      }
    }),
    yamlencode({ # LinkConfig
      apiVersion = "v1alpha1"
      kind       = "LinkConfig"
      name       = var.shared_vm_config.networking.link_alias
      up         = true
      addresses = [
        {
          address = "${each.value.static_ipv4}/${var.shared_vm_config.networking.cidr}"
        }
      ]
      routes = [
        {
          gateway = var.shared_vm_config.networking.gateway
        }
      ]
    }),
    yamlencode({ # ResolverConfig
      apiVersion = "v1alpha1"
      kind       = "ResolverConfig"
      nameservers = [
        for server in var.shared_vm_config.networking.nameservers :
        {
          address = server
        }
      ]
      searchDomains = {
        domains = [var.shared_vm_config.networking.domain]
      }
    }),
    yamlencode({ # TimeSyncConfig
      apiVersion = "v1alpha1"
      kind       = "TimeSyncConfig"
      ntp = {
        servers = var.shared_vm_config.networking.ntp_servers
      }
    })
  ]
}

data "talos_machine_configuration" "worker" {
  for_each = local.worker_nodes

  depends_on = [talos_machine_secrets.this]

  cluster_name     = var.cluster_config.cluster_name
  machine_type     = "worker"
  cluster_endpoint = local.control_plane_endpoint
  machine_secrets  = talos_machine_secrets.this.machine_secrets
  talos_version    = local.talos_version

  config_patches = [
    yamlencode({ # machine & cluster
      machine = {
        install = {
          image = data.talos_image_factory_urls.this.urls.installer
          diskSelector = {
            size = ">= ${each.value.disk_size}GB"
          }
          legacyBIOSSupport = false
        }
        kubelet = {
          image = "ghcr.io/siderolabs/kubelet:${var.cluster_config.versions.kubernetes}-fat"
          nodeIP = {
            validSubnets = [var.shared_vm_config.networking.subnet]
          }
        }
        certSANs = [
          each.value.static_ipv4,
          "localhost"
        ]
        kernel = {
          modules = [
            for module in var.cluster_config.kernel_modules :
            {
              name = module
            }
          ]
        }
        sysctls = {
          "vm.max_map_count" = "262144"
        }
      }
      cluster = {
        network = {
          cni = {
            name = "none"
          }
        }
        proxy = {
          disabled = true
        }
      }
    }),
    yamlencode({ # HostnameConfig
      apiVersion = "v1alpha1"
      kind       = "HostnameConfig"
      hostname   = each.value.name
      auto       = "off"
    }),
    yamlencode({ # LinkAliasConfig
      apiVersion = "v1alpha1"
      kind       = "LinkAliasConfig"
      name       = var.shared_vm_config.networking.link_alias
      selector = {
        match = "mac(link.permanent_addr) == \"${each.value.mac_address}\""
      }
    }),
    yamlencode({ # LinkConfig
      apiVersion = "v1alpha1"
      kind       = "LinkConfig"
      name       = var.shared_vm_config.networking.link_alias
      up         = true
      addresses = [
        {
          address = "${each.value.static_ipv4}/${var.shared_vm_config.networking.cidr}"
        }
      ]
      routes = [
        {
          gateway = var.shared_vm_config.networking.gateway
        }
      ]
    }),
    yamlencode({ # ResolverConfig
      apiVersion = "v1alpha1"
      kind       = "ResolverConfig"
      nameservers = [
        for server in var.shared_vm_config.networking.nameservers :
        {
          address = server
        }
      ]
      searchDomains = {
        domains = [var.shared_vm_config.networking.domain]
      }
    }),
    yamlencode({ # TimeSyncConfig
      apiVersion = "v1alpha1"
      kind       = "TimeSyncConfig"
      ntp = {
        servers = var.shared_vm_config.networking.ntp_servers
      }
    })
  ]
}

data "talos_client_configuration" "this" {
  cluster_name         = var.cluster_config.cluster_name
  client_configuration = talos_machine_secrets.this.client_configuration
  endpoints            = ["https://${local.first_control_node.static_ipv4}:50000"]
  nodes                = [local.first_control_node.static_ipv4]
}
