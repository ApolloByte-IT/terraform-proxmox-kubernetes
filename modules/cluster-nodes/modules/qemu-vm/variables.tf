# -----------------------------------------------------------------------------
# Metadata
# -----------------------------------------------------------------------------

variable "name" {
  description = "Name of the Proxmox VM."
  type        = string
}

variable "vm_id" {
  description = "ID of the Proxmox VM."
  type        = number
}

variable "tags" {
  description = "Tag to give the Proxmox VM."
  type        = list(string)
}

variable "target_node" {
  description = "The node to deploy the Proxmox VM onto."
  type        = string
}

variable "proxmox_pool_name" {
  description = "The name for the Proxmox QEMU VM pool that the VM will be a member of."
  type        = string
}

variable "node_type" {
  description = "Controller or Worker"
  type        = string
}

# -----------------------------------------------------------------------------
# System
# -----------------------------------------------------------------------------

variable "keyboard_layout" {
  description = "Keyboard layout for the VM"
  type        = string
}

variable "tpm_enabled" {
  description = "Enable TPM support"
  type        = bool
}

# -----------------------------------------------------------------------------
# Compute
# -----------------------------------------------------------------------------

variable "memory_gb" {
  description = "Memory in MB to give the Proxmox VM."
  type        = number
}

variable "cpu_cores" {
  description = "CPU cores to give the Proxmox VM."
  type        = number
}

variable "cpu_sockets" {
  description = "CPU sockets to give the Proxmox VM."
  type        = number
}

variable "bios_type" {
  description = "BIOS to give the Proxmox VM."
  type        = string
}

variable "cpu_type" {
  description = "cpu type of the VM"
  type        = string
}

# -----------------------------------------------------------------------------
# Storage
# -----------------------------------------------------------------------------

variable "disk_size_gb" {
  description = "Disk size in GB of VM."
  type        = number
}

variable "disk_datastore" {
  description = "The Proxmox storage pool where VM disk will be stored on."
  type        = string
}

variable "disk_interface" {
  description = "The interface name of the VM disk."
  type        = string
}

variable "iso" {
  description = "The ISO file located in a Proxmox ISO datastore to use for the VM."
  type        = string
}

# -----------------------------------------------------------------------------
# Networking
# -----------------------------------------------------------------------------

variable "mac_address" {
  description = "Optional: Manual MAC address to assign to the VM."
  type        = string
  default     = null
}

variable "static_ipv4" {
  description = "Static IPv4 to apply Proxmox VM. This is not used directly in the module, but as a way to pass the desired static IPv4 back to the calling module for configuration"
  type        = string
}

variable "bridge" {
  description = "Name of the bridge to connect the VM to"
  type        = string
}

variable "interface_model" {
  description = "Interface model for the network interface"
  type        = string
}

# -----------------------------------------------------------------------------
# Other
# -----------------------------------------------------------------------------

variable "talos_machine_config_file_path" {
  description = "Path to the talos machine configuration file for this node."
  type        = string
}
