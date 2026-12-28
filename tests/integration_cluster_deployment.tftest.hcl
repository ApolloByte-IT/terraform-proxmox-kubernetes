provider "proxmox" {
  insecure = true
}

variables {
  # Shared VM Configuration
  shared_vm_config = {
    all_nodes = {
      proxmox_pool = {
        name    = "tftest-k8s-cluster"
        comment = "tftest cluster"
      }
      networking = {
        nameservers = ["1.1.1.1", "8.8.8.8", "192.168.1.101"]
        subnet      = "192.168.1.0/24"
        domain      = "lan"
        gateway     = "192.168.1.1"
        cidr        = 24
        link_alias  = "primary"
      }
    }
    control_nodes = {
      resources = {
        memory      = 4096
        cpu_cores   = 2
        cpu_sockets = 1
        disk_size   = 15
      }
      metadata = {
        tag = "controller"
      }
    }
    worker_nodes = {
      resources = {
        memory      = 4096
        cpu_cores   = 1
        cpu_sockets = 1
        disk_size   = 15
      }
      metadata = {
        tag = "worker"
      }
    }
  }

  # Talos Configuration
  cluster_config = {
    versions = {
      talos      = "v1.12.6"
      kubernetes = "v1.35.0"
      etcd       = "v3.6.6"
    }
    cluster_name = "tftest-cluster"
    extensions = [
      "siderolabs/intel-ucode",
      "siderolabs/qemu-guest-agent",
      "siderolabs/iscsi-tools",
      "siderolabs/util-linux-tools"
    ]
    kernel_modules = [
      "virtio_pci",
      "virtio_net",
      "virtio_scsi",
      "virtio_blk",
      "virtio_rng",
      "sunrpc",
      "lockd",
      "nfs",
      "scsi_transport_iscsi",
      "iscsi_tcp"
    ]
    download_iso_to_all_nodes = false
  }

  node_configs = {
    control-1 = {
      metadata = {
        type         = "control"
        name         = "tftest-k8s-control-1"
        vm_id        = 1000
        proxmox_node = "pve1"
      }
      resources = {
        disk_datastore = "vm-storage"
        iso_datastore  = "iso"
      }
      networking = {
        desired_ipv4 = "192.168.1.250"
      }
    }
    worker-1 = {
      metadata = {
        type         = "worker"
        name         = "tftest-k8s-worker-1"
        vm_id        = 1001
        proxmox_node = "pve1"
      }
      resources = {
        disk_datastore = "vm-storage"
        iso_datastore  = "iso"
      }
      networking = {
        desired_ipv4 = "192.168.1.251"
      }
    }
    worker-2 = {
      metadata = {
        type         = "worker"
        name         = "tftest-k8s-worker-2"
        vm_id        = 1002
        proxmox_node = "pve2"
      }
      resources = {
        disk_datastore = "vm-storage"
        iso_datastore  = "iso"
      }
      networking = {
        desired_ipv4 = "192.168.1.252"
      }
    }
    worker-3 = {
      metadata = {
        type         = "worker"
        name         = "tftest-k8s-worker-3"
        vm_id        = 1003
        proxmox_node = "pve2"
      }
      resources = {
        disk_datastore = "vm-storage"
        iso_datastore  = "iso"
      }
      networking = {
        desired_ipv4 = "192.168.1.253"
      }
    }
  }

  ## Cluster Network Configuration
  cilium_config = {
    version = "1.18.5"
  }

  metallb_config = {
    version       = "0.15.3"
    pool_name     = "primary-pool"
    address_range = "192.168.1.240-192.168.1.249"
  }

  traefik_config = {
    enabled          = true
    version          = "v38.0.1"
    namespace        = "traefik"
    load_balancer_ip = "192.168.1.240"
  }
}

run "module_cluster_deployment" {
  command = apply
}
