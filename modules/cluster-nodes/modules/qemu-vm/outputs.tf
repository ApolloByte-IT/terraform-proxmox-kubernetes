locals {
  configured_mac_address = coalesce(
    var.mac_address,
    try(macaddress.this[0].address, null)
  )
}

output "name" {
  value = proxmox_virtual_environment_vm.qemu_vm.name
}

output "ipv4" {
  value = proxmox_virtual_environment_vm.qemu_vm.ipv4_addresses[index(
    [
      for mac in proxmox_virtual_environment_vm.qemu_vm.mac_addresses :
      lower(mac)
    ],
    lower(local.configured_mac_address)
  )][0]
}

output "mac_address" {
  value = local.configured_mac_address
}

output "current_node" {
  value = proxmox_virtual_environment_vm.qemu_vm.node_name
}

output "id" {
  value = proxmox_virtual_environment_vm.qemu_vm.id
}

output "static_ipv4" {
  value = var.static_ipv4
}

output "talos_machine_config_file_path" {
  description = "Path to the talos machine configuration file for this node."
  value       = var.talos_machine_config_file_path
}

output "disk_size" {
  description = "Disk size of the VM"
  value       = var.disk_size_gb
}

output "node_type" {
  description = "Cluster role type."
  value       = var.node_type
}
