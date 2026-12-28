resource "proxmox_virtual_environment_vm" "qemu_vm" {
  name      = var.name
  vm_id     = var.vm_id
  node_name = var.target_node
  bios      = var.bios_type
  pool_id   = var.proxmox_pool_name
  boot_order = [
    var.disk_interface,
    "sata0"
  ]
  on_boot         = true
  keyboard_layout = var.keyboard_layout
  tags            = var.tags
  machine         = "pc"
  started         = true

  operating_system {
    type = "l26"
  }

  cpu {
    cores   = var.cpu_cores
    sockets = var.cpu_sockets
    type    = var.cpu_type
  }

  memory {
    dedicated = var.memory_gb
    floating  = var.memory_gb
  }

  agent {
    enabled = true

    wait_for_ip {
      disabled = false
      ipv4     = true
    }
  }

  vga {
    type = "std"
  }

  network_device {
    bridge      = var.bridge
    model       = var.interface_model
    mac_address = var.mac_address == null ? macaddress.this[0].address : var.mac_address
  }

  rng {
    source = "/dev/urandom"
  }

  disk {
    interface    = var.disk_interface
    size         = var.disk_size_gb
    datastore_id = var.disk_datastore
  }

  cdrom {
    file_id   = var.iso
    interface = "sata0"
  }

  dynamic "tpm_state" {
    for_each = var.tpm_enabled ? [1] : []

    content {
      version      = "v2.0"
      datastore_id = var.disk_datastore
    }
  }

  dynamic "efi_disk" {
    for_each = var.bios_type == "ovmf" ? [1] : []

    content {
      type              = "4m"
      pre_enrolled_keys = "false"
      datastore_id      = var.disk_datastore
    }
  }
}

resource "macaddress" "this" {
  count = var.mac_address == null ? 1 : 0
}
