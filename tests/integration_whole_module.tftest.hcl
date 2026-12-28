provider "proxmox" {
  insecure = true
}

variables {
  client_config_output_directory = "tests/output"
}

run "minimums_and_defaults" {
  command = apply

  variables {
    cluster_config = {
      versions = {
        talos      = "v1.12.6"
        kubernetes = "v1.35.0"
      }
      download_talos_iso_to_all_nodes = false
    }

    shared_vm_config = {
      proxmox_pool = {
        name = "tftest-k8s-cluster"
      }
      architecture = "amd64"
      networking = {
        subnet  = "192.168.1.0/24"
        domain  = "lan"
        gateway = "192.168.1.1"
        cidr    = 24
      }
    }

    node_configs = {
      control-1 = {
        metadata = {
          type         = "controller"
          name         = "c1-tftest"
          id           = 901
          proxmox_node = "pve1"
        }
        system = {
          tpm_enabled     = true
          keyboard_layout = "en-gb"
          bios_type       = "ovmf"
        }
        storage = {
          disk_datastore = "vm-storage"
          iso_datastore  = "iso"
        }
        networking = {
          desired_ipv4 = "192.168.1.111"
        }
      }
      worker-1 = {
        metadata = {
          type         = "worker"
          name         = "w1-tftest"
          id           = 911
          proxmox_node = "pve1"
        }
        system = {
          tpm_enabled     = true
          keyboard_layout = "en-gb"
          bios_type       = "ovmf"
        }
        storage = {
          disk_datastore = "vm-storage"
          iso_datastore  = "iso"
        }
        networking = {
          desired_ipv4 = "192.168.1.121"
        }
      }
      worker-2 = {
        metadata = {
          type         = "worker"
          name         = "w2-tftest"
          id           = 912
          proxmox_node = "pve2"
        }
        system = {
          tpm_enabled     = true
          keyboard_layout = "en-gb"
          bios_type       = "ovmf"
        }
        storage = {
          disk_datastore = "vm-storage"
          iso_datastore  = "iso"
        }
        networking = {
          desired_ipv4 = "192.168.1.122"
        }
      }
      worker-3 = {
        metadata = {
          type         = "worker"
          name         = "w3-tftest"
          id           = 913
          proxmox_node = "pve3"
        }
        system = {
          tpm_enabled     = true
          keyboard_layout = "en-gb"
          bios_type       = "ovmf"
        }
        storage = {
          disk_datastore = "vm-storage"
          iso_datastore  = "iso"
        }
        networking = {
          desired_ipv4 = "192.168.1.123"
        }
      }
    }
  }
}

run "custom_talos_config" {
  command = plan

  variables {
    cluster_config = {
      versions = {
        talos      = "v1.12.6"
        kubernetes = "v1.35.0"
      }
      download_talos_iso_to_all_nodes = false
    }

    shared_vm_config = {
      proxmox_pool = {
        name = "tftest-k8s-cluster"
      }
      architecture = "amd64"
      networking = {
        subnet  = "192.168.1.0/24"
        domain  = "lan"
        gateway = "192.168.1.1"
        cidr    = 24
      }
    }

    node_configs = {
      control-1 = {
        metadata = {
          type         = "controller"
          name         = "c1-tftest"
          id           = 901
          proxmox_node = "pve1"
          tags         = ["controller"]
        }
        system = {
          tpm_enabled     = true
          keyboard_layout = "en-gb"
          bios_type       = "ovmf"
        }
        storage = {
          disk_datastore = "vm-storage"
          iso_datastore  = "iso"
        }
        networking = {
          desired_ipv4 = "192.168.1.111"
        }
        talos_machine_config_file_path = "./tests/talos_configs/control-1.yaml"
      }
      worker-1 = {
        metadata = {
          type         = "worker"
          name         = "w1-tftest"
          id           = 911
          proxmox_node = "pve1"
          tags         = ["worker"]
        }
        system = {
          tpm_enabled     = true
          keyboard_layout = "en-gb"
          bios_type       = "ovmf"
        }
        storage = {
          disk_datastore = "vm-storage"
          iso_datastore  = "iso"
        }
        networking = {
          desired_ipv4 = "192.168.1.121"
        }
        talos_machine_config_file_path = "./tests/talos_configs/worker-1.yaml"
      }
      worker-2 = {
        metadata = {
          type         = "worker"
          name         = "w2-tftest"
          id           = 912
          proxmox_node = "pve2"
          tags         = ["worker"]
        }
        system = {
          tpm_enabled     = true
          keyboard_layout = "en-gb"
          bios_type       = "ovmf"
        }
        storage = {
          disk_datastore = "vm-storage"
          iso_datastore  = "iso"
        }
        networking = {
          desired_ipv4 = "192.168.1.122"
        }
        talos_machine_config_file_path = "./tests/talos_configs/worker-2.yaml"
      }
    }
  }
}

run "custom_ntp_servers" {
  command = plan

  variables {
    cluster_config = {
      versions = {
        talos      = "v1.12.6"
        kubernetes = "v1.35.0"
      }
      download_talos_iso_to_all_nodes = false
    }

    shared_vm_config = {
      proxmox_pool = {
        name = "tftest-k8s-cluster"
      }
      architecture = "amd64"
      networking = {
        subnet      = "192.168.1.0/24"
        domain      = "lan"
        gateway     = "192.168.1.1"
        cidr        = 24
        ntp_servers = ["0.ie.pool.ntp.org", "1.ie.pool.ntp.org"]
      }
    }

    node_configs = {
      control-1 = {
        metadata = {
          type         = "controller"
          name         = "c1-tftest"
          id           = 901
          proxmox_node = "pve1"
        }
        system = {
          tpm_enabled     = true
          keyboard_layout = "en-gb"
          bios_type       = "ovmf"
        }
        storage = {
          disk_datastore = "vm-storage"
          iso_datastore  = "iso"
        }
        networking = {
          desired_ipv4 = "192.168.1.111"
        }
      }
      worker-1 = {
        metadata = {
          type         = "worker"
          name         = "w1-tftest"
          id           = 911
          proxmox_node = "pve1"
        }
        system = {
          tpm_enabled     = true
          keyboard_layout = "en-gb"
          bios_type       = "ovmf"
        }
        storage = {
          disk_datastore = "vm-storage"
          iso_datastore  = "iso"
        }
        networking = {
          desired_ipv4 = "192.168.1.121"
        }
      }
      worker-2 = {
        metadata = {
          type         = "worker"
          name         = "w2-tftest"
          id           = 912
          proxmox_node = "pve2"
        }
        system = {
          tpm_enabled     = true
          keyboard_layout = "en-gb"
          bios_type       = "ovmf"
        }
        storage = {
          disk_datastore = "vm-storage"
          iso_datastore  = "iso"
        }
        networking = {
          desired_ipv4 = "192.168.1.122"
        }
      }
      worker-3 = {
        metadata = {
          type         = "worker"
          name         = "w3-tftest"
          id           = 913
          proxmox_node = "pve3"
        }
        system = {
          tpm_enabled     = true
          keyboard_layout = "en-gb"
          bios_type       = "ovmf"
        }
        storage = {
          disk_datastore = "vm-storage"
          iso_datastore  = "iso"
        }
        networking = {
          desired_ipv4 = "192.168.1.123"
        }
      }
    }
  }
}
