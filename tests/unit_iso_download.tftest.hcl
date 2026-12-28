provider "proxmox" {
  insecure = true
}

variables {
  shared_vm_config = {
    proxmox_pool = {
      name    = "tftest-k8s-cluster"
      comment = "tftest cluster"
    }
    architecture = "amd64"
    networking = {
      nameservers = ["1.1.1.1", "8.8.8.8", "192.168.1.101"]
      subnet      = "192.168.1.0/24"
      domain      = "lan"
      gateway     = "192.168.1.1"
      cidr        = 24
      link_alias  = "primary"
    }
  }

  iso_file_name = "talos_amd64_v1.12.6.iso"
}

run "single_download" {
  command = plan

  variables {
    cluster_config = {
      versions = {
        talos      = "v1.12.6"
        kubernetes = "v1.35.0"
        etcd       = "v3.6.6"
      }
      extensions = [
        "siderolabs/intel-ucode",
        "siderolabs/qemu-guest-agent",
        "siderolabs/iscsi-tools",
        "siderolabs/util-linux-tools"
      ]
      download_talos_iso_to_all_nodes = false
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
    }

    node_configs = {
      vm-1 = {
        metadata = {
          type         = "controller"
          name         = "vm-1"
          id           = 101
          proxmox_node = "pve1"
        }
        storage = {
          disk_datastore = "vm-storage"
          iso_datastore  = "iso"
        }
        networking = {
          desired_ipv4 = "192.168.1.111"
        }
      }
      vm-2 = {
        metadata = {
          type         = "worker"
          name         = "vm-2"
          id           = 102
          proxmox_node = "pve2"
        }
        storage = {
          disk_datastore = "vm-storage"
          iso_datastore  = "iso"
        }
        networking = {
          desired_ipv4 = "192.168.1.121"
        }
      }
      vm-3 = {
        metadata = {
          type         = "worker"
          name         = "vm-3"
          id           = 103
          proxmox_node = "pve3"
        }
        storage = {
          disk_datastore = "vm-storage"
          iso_datastore  = "iso"
        }
        networking = {
          desired_ipv4 = "192.168.1.122"
        }
      }
    }
  }

  assert {
    condition     = length(proxmox_download_file.talos_iso) == 1
    error_message = "Expected exactly 1 download resource when download_talos_iso_to_all_nodes is false"
  }
}

run "multiple_downloads_two_or_more_seperate_proxmox_nodes" {
  command = plan

  variables {
    cluster_config = {
      versions = {
        talos      = "v1.12.6"
        kubernetes = "v1.35.0"
        etcd       = "v3.6.6"
      }
      extensions = [
        "siderolabs/intel-ucode",
        "siderolabs/qemu-guest-agent",
        "siderolabs/iscsi-tools",
        "siderolabs/util-linux-tools"
      ]
      download_talos_iso_to_all_nodes = true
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
    }

    node_configs = {
      vm-1 = {
        metadata = {
          type         = "controller"
          name         = "vm-1"
          id           = 101
          proxmox_node = "pve1"
        }
        storage = {
          disk_datastore = "vm-storage"
          iso_datastore  = "iso"
        }
        networking = {
          desired_ipv4 = "192.168.1.111"
        }
      }
      vm-2 = {
        metadata = {
          type         = "worker"
          name         = "vm-2"
          id           = 102
          proxmox_node = "pve2"
        }
        storage = {
          disk_datastore = "vm-storage"
          iso_datastore  = "iso"
        }
        networking = {
          desired_ipv4 = "192.168.1.121"
        }
      }
    }
  }

  assert { # test that the number of proxmox_download_file storage matches the number of proxmox nodes
    condition = length(proxmox_download_file.talos_iso) == length(
      distinct(
        [
          for vm_name, vm_config in var.node_configs :
          vm_config.metadata.proxmox_node
        ]
      )
    )
    error_message = "Expected ${length(values(var.node_configs))} download storage when download_talos_iso_to_all_nodes is true."
  }
}
