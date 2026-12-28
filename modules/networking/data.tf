data "talos_cluster_health" "api_readiness_test" {
  client_configuration   = var.talos_client_configuration
  control_plane_nodes    = var.node_ips.control_nodes
  worker_nodes           = var.node_ips.worker_nodes
  endpoints              = var.node_ips.control_nodes
  skip_kubernetes_checks = true

  timeouts = {
    read = "20m"
  }
}
