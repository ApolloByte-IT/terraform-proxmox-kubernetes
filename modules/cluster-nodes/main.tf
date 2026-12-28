# -----------------------------------------------------------------------------
# Talos Configuration
# -----------------------------------------------------------------------------
# Talos Image
# --------------------------

resource "talos_image_factory_schematic" "this" {
  schematic = yamlencode(
    {
      customization = {
        systemExtensions = {
          officialExtensions = data.talos_image_factory_extensions_versions.this.extensions_info[*].name
        }
      }
    }
  )
}

resource "proxmox_download_file" "talos_iso" {
  for_each = local.download_talos_iso_to_all_nodes ? local.nodes_to_download_iso_to : local.first_node_only

  content_type = "iso"
  datastore_id = each.value.storage.iso_datastore
  file_name    = local.iso_file_name
  node_name    = each.value.metadata.proxmox_node

  url                 = data.talos_image_factory_urls.this.urls.iso
  overwrite_unmanaged = true
}

# --------------------------
# Cluster Configuration
# --------------------------

resource "talos_machine_secrets" "this" {
}

resource "talos_cluster_kubeconfig" "this" {
  depends_on = [talos_machine_bootstrap.bootstrap_controllers]

  node                 = local.first_control_node.static_ipv4
  client_configuration = data.talos_client_configuration.this.client_configuration
}

# -----------------------------------------------------------------------------
# Cluster Nodes Configurations
# -----------------------------------------------------------------------------

module "cluster_nodes" {
  source = "./modules/qemu-vm"

  depends_on = [proxmox_download_file.talos_iso]

  for_each = var.node_configs

  # Metadata
  node_type         = each.value.metadata.type
  vm_id             = each.value.metadata.id
  name              = each.value.metadata.name
  target_node       = each.value.metadata.proxmox_node
  tags              = each.value.metadata.tags
  proxmox_pool_name = proxmox_virtual_environment_pool.talos_vms.pool_id

  # System
  bios_type       = each.value.system.bios_type
  tpm_enabled     = each.value.system.tpm_enabled
  keyboard_layout = each.value.system.keyboard_layout

  # Compute
  cpu_cores   = each.value.compute.cpu_cores
  cpu_sockets = each.value.compute.cpu_sockets
  memory_gb   = each.value.compute.memory_mb
  cpu_type    = each.value.compute.cpu_type

  # Storage
  disk_interface = each.value.storage.disk_interface
  disk_size_gb   = each.value.storage.disk_size_gb
  disk_datastore = each.value.storage.disk_datastore
  iso            = "${each.value.storage.iso_datastore}:iso/${local.iso_file_name}"

  # Networking
  bridge          = each.value.networking.bridge
  interface_model = each.value.networking.interface_model
  static_ipv4     = each.value.networking.desired_ipv4
  mac_address     = each.value.networking.mac_address

  # Config File
  talos_machine_config_file_path = each.value.talos_machine_config_file_path
}

# --------------------------
# Control Nodes
# --------------------------


resource "talos_machine_configuration_apply" "controller" {
  for_each = local.control_nodes

  depends_on = [talos_machine_secrets.this]

  node                 = each.value.ipv4
  client_configuration = data.talos_client_configuration.this.client_configuration

  machine_configuration_input = (
    each.value.talos_machine_config_file_path == null
    ? data.talos_machine_configuration.controller[each.key].machine_configuration
    : file(each.value.talos_machine_config_file_path)
  )
}

resource "talos_machine_bootstrap" "bootstrap_controllers" {
  depends_on = [talos_machine_configuration_apply.controller]

  node                 = local.first_control_node.static_ipv4
  client_configuration = data.talos_client_configuration.this.client_configuration
}

# --------------------------
# Worker Nodes
# --------------------------

resource "talos_machine_configuration_apply" "worker" {
  for_each = local.worker_nodes

  depends_on = [
    data.talos_machine_configuration.worker,
    talos_machine_secrets.this
  ]

  node                 = each.value.ipv4
  client_configuration = data.talos_client_configuration.this.client_configuration

  machine_configuration_input = (
    each.value.talos_machine_config_file_path == null
    ? data.talos_machine_configuration.worker[each.key].machine_configuration
    : file(each.value.talos_machine_config_file_path)
  )
}

# -----------------------------------------------------------------------------
# Misc Resources
# -----------------------------------------------------------------------------

resource "proxmox_virtual_environment_pool" "talos_vms" {
  pool_id = var.shared_vm_config.proxmox_pool.name
  comment = var.shared_vm_config.proxmox_pool.comment
}

resource "local_file" "config_files" {
  for_each = var.client_config_output_directory != null ? {
    "talosctl_config_${var.cluster_config.cluster_name}.yaml" = local.talosctl_config
    "kubectl_config_${var.cluster_config.cluster_name}.yaml"  = local.kubectl_config
  } : {}

  filename             = "${var.client_config_output_directory}/${each.key}"
  content              = each.value
  file_permission      = "0660"
  directory_permission = "0660"
}
