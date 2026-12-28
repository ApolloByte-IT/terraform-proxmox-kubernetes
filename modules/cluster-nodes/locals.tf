locals { # Module Variables
  control_nodes = {
    for node in module.cluster_nodes :
    node.name => node
    if node.node_type == "controller"
  }

  worker_nodes = {
    for node in module.cluster_nodes :
    node.name => node
    if node.node_type == "worker"
  }

  first_control_node     = values(local.control_nodes)[0]
  control_plane_endpoint = "https://${local.first_control_node.static_ipv4}:6443"

  iso_file_name = "talos_amd64_${local.talos_version}.iso"

  ipv4_validation_regex = "^((25[0-5]|2[0-4]\\d|1\\d\\d|[1-9]?\\d)\\.){3}(25[0-5]|2[0-4]\\d|1\\d\\d|[1-9]?\\d)$"

  download_talos_iso_to_all_nodes = var.cluster_config.download_talos_iso_to_all_nodes
  talosctl_config                 = data.talos_client_configuration.this.talos_config

  nodes_to_download_iso_to = {
    for node, vm in
    {
      for vm_name, vm_config in var.node_configs :
      vm_config.metadata.proxmox_node => vm_config...
    } : node => vm[0]
  }

  first_node_only = {
    for node in [keys(local.nodes_to_download_iso_to)[0]] :
    node => local.nodes_to_download_iso_to[node]
  }

  talos_version = [
    for version in data.talos_image_factory_versions.this.talos_versions :
    version if version == var.cluster_config.versions.talos
  ][0]

  kubectl_config = talos_cluster_kubeconfig.this.kubeconfig_raw
}
