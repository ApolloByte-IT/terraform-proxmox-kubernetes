# -----------------------------------------------------------------------------
# Variable Validation
# -----------------------------------------------------------------------------

locals {
  ipv4_validation_regex = "^((25[0-5]|2[0-4]\\d|1\\d\\d|[1-9]?\\d)\\.){3}(25[0-5]|2[0-4]\\d|1\\d\\d|[1-9]?\\d)$"
}

# -----------------------------------------------------------------------------
# Kubernetes Variables
# -----------------------------------------------------------------------------

variable "kubectl_config" {
  description = "The configuration to use with the kubectl CLI tool to manage the Kubernetes cluster."
  type        = string
}

variable "talos_client_configuration" {
  description = "Configuration used to connect to the Kubernetes cluster."
  type = object({
    ca_certificate     = string
    client_certificate = string
    client_key         = string
  })
}

variable "node_ips" {
  description = "All node IPs in the cluster."
  type = object({
    control_nodes = list(string)
    worker_nodes  = list(string)
  })
}

# -----------------------------------------------------------------------------
# Network Configuration
# -----------------------------------------------------------------------------

variable "dns_servers" {
  description = "The dns_servers for the Kubernetes cluster."
  type        = list(string)

  validation {
    condition     = alltrue([for dns_server in var.dns_servers : can(regex(local.ipv4_validation_regex, dns_server))])
    error_message = "dns_servers must contain valid IPv4 addresses, e.g. [\"1.1.1.1\", \"8.8.8.8\"]"
  }
}

# -----------------------------------------------------------------------------
# Cluster Network Components
# -----------------------------------------------------------------------------

variable "cilium_config" {
  description = "Configuration values for Cilium."
  type = object({
    version   = string
    namespace = optional(string)
  })
}

variable "metallb_config" {
  description = "Configuration values for MetalLB."
  type = object({
    version          = string
    namespace        = optional(string)
    pool_name        = string
    address_range    = string
    helm_values_file = optional(string)
  })

  validation {
    condition = (
      length(split("-", var.metallb_config.address_range)) == 2 &&
      alltrue([
        for ip_address in split("-", var.metallb_config.address_range) :
        can(regex(
          local.ipv4_validation_regex,
          ip_address
        ))
      ])
    )
    error_message = "the ip addresses in the address_range must be valid IPv4 address, e.g. 192.168.1.143"
  }
}

variable "traefik_config" {
  description = "Configuration values for Traefik."
  type = object({
    enabled          = bool
    version          = optional(string)
    namespace        = optional(string)
    load_balancer_ip = optional(string)
    helm_values_file = optional(string)
  })

  validation {
    condition = !(
      var.traefik_config.enabled == true &&
      (
        var.traefik_config.version == null ||
        var.traefik_config.load_balancer_ip == null
      )
    )
    error_message = "if traefik is enabled, then version and load_balancer_ip are required."
  }

  validation {
    condition     = can(regex(local.ipv4_validation_regex, var.traefik_config.load_balancer_ip))
    error_message = "the ip address for load_balancer_ip must be a valid IPv4 address, e.g. 192.168.1.143"
  }
}