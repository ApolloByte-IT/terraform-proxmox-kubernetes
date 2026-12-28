output "kubectl_config" {
  description = "The configuration to use with the kubectl CLI tool to manage the Kubernetes cluster."
  value       = local.kubectl_config
  sensitive   = true
}

output "k8s_control_host" {
  description = "The Kubernetes control node host to configure the Helm provider with"
  value       = talos_cluster_kubeconfig.this.kubernetes_client_configuration.host
}

output "node_ips" {
  description = "All node IPs in the cluster."
  value = {
    control_nodes = [
      for node in local.control_nodes :
      node.static_ipv4
    ]
    worker_nodes = [
      for node in local.worker_nodes :
      node.static_ipv4
    ]
  }
}

output "kubernetes_client_configuration" {
  description = "Configuration used to connect to the Kubernetes cluster."
  value       = talos_cluster_kubeconfig.this.kubernetes_client_configuration
  sensitive   = true
}

output "talos_client_configuration" {
  description = "Configuration used to connect to the Talos cluster."
  value       = talos_cluster_kubeconfig.this.client_configuration
  sensitive   = true
}
