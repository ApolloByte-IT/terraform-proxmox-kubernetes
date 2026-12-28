locals {
  default_network_namespace = "kube-net"
}

resource "helm_release" "cilium" {
  depends_on = [data.talos_cluster_health.api_readiness_test]
  timeout    = 600

  name              = "cilium"
  repository        = "https://helm.cilium.io/"
  chart             = "cilium"
  version           = var.cilium_config.version
  namespace         = var.cilium_config.namespace == null ? local.default_network_namespace : var.cilium_config.namespace
  create_namespace  = true
  cleanup_on_fail   = true
  dependency_update = true

  set = [
    {
      name  = "kubeProxyReplacement"
      value = "true"
      type  = "auto"
    },
    {
      name  = "k8sServiceHost"
      value = var.node_ips.control_nodes[0]
      type  = "string"
    },
    {
      name  = "k8sServicePort"
      value = "6443"
      type  = "auto"
    },
    {
      name  = "securityContext.privileged"
      value = "true"
      type  = "auto"
    },
    {
      name  = "securityContext.allowPrivilegeEscalation"
      value = "true"
      type  = "auto"
    }
  ]

  lifecycle {
    action_trigger {
      events = [after_create, after_update]

      actions = [
        action.ansible_playbook_run.configure_coredns
      ]
    }
  }
}

resource "helm_release" "metallb" {
  depends_on = [helm_release.cilium]
  timeout    = 600

  name              = "metallb"
  repository        = "https://metallb.github.io/metallb"
  chart             = "metallb"
  version           = var.metallb_config.version
  namespace         = var.metallb_config.namespace == null ? local.default_network_namespace : var.metallb_config.namespace
  create_namespace  = true
  cleanup_on_fail   = true
  dependency_update = true

  values = [file(var.metallb_config.helm_values_file == null ? "${path.module}/resources/metallb/helm-values.yaml" : var.metallb_config.helm_values_file)]

  lifecycle {
    action_trigger {
      events = [after_create, after_update]

      actions = [
        action.ansible_playbook_run.install_metallb_crds
      ]
    }
  }
}

resource "helm_release" "traefik" {
  count = var.traefik_config.enabled ? 1 : 0

  depends_on = [helm_release.metallb]
  timeout    = 600

  name              = "traefik"
  repository        = "https://traefik.github.io/charts"
  chart             = "traefik"
  version           = var.traefik_config.version
  namespace         = var.traefik_config.namespace == null ? local.default_network_namespace : var.traefik_config.namespace
  create_namespace  = true
  cleanup_on_fail   = true
  dependency_update = true

  values = [templatefile(var.traefik_config.helm_values_file == null ? "${path.module}/resources/traefik/helm-values.yaml.tmpl" : var.traefik_config.helm_values_file,
    {
      load_balancer_ip = var.traefik_config.load_balancer_ip
    })
  ]
}

action "ansible_playbook_run" "install_metallb_crds" {
  config {
    playbooks = ["${path.module}/resources/metallb/install-crds.yaml"]

    extra_vars = {
      kubeconfig            = base64encode(var.kubectl_config)
      networking_namespace  = var.metallb_config.namespace == null ? local.default_network_namespace : var.metallb_config.namespace
      metallb_pool_name     = var.metallb_config.pool_name
      metallb_address_range = var.metallb_config.address_range
    }
  }
}

action "ansible_playbook_run" "configure_coredns" {
  config {
    playbooks = ["${path.module}/resources/coredns/configure-coredns.yaml"]

    extra_vars = {
      kubeconfig         = base64encode(var.kubectl_config)
      lan_dns_forwarders = join(" ", var.dns_servers)
    }
  }
}
