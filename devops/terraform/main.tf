terraform {
  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.9"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.20"
    }
  }
}

provider "helm" {
  kubernetes {
    config_path = "~/.kube/config"
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"
}

# Create namespaces
resource "kubernetes_namespace" "besu" {
  metadata {
    name = "besu-network"
  }
}

resource "kubernetes_namespace" "explorer" {
  metadata {
    name = "explorer"
  }
}

# Deploy Besu using Helm
resource "helm_release" "besu" {
  name      = "besu"
  chart     = "../besu-chart"
  namespace = kubernetes_namespace.besu.metadata[0].name

  values = [
    file("../besu-chart/values.yaml")
  ]

  depends_on = [kubernetes_namespace.besu]
}

# Deploy Simple Explorer using Helm
resource "helm_release" "simple_explorer" {
  name      = "simple-explorer"
  chart     = "../simple-explorer"
  namespace = kubernetes_namespace.explorer.metadata[0].name

  # Local charts don't always trigger upgrades when only templates change.
  # Force update ensures Helm applies template changes (ConfigMaps, nginx proxy, etc.).
  force_update = true

  # Helm provider doesn't always notice local chart template changes.
  # These hashes change when templates change, forcing a helm upgrade.
  set {
    name  = "terraformChartHash"
    value = filesha256("../simple-explorer/templates/configmap.yaml")
  }

  set {
    name  = "terraformNginxHash"
    value = filesha256("../simple-explorer/templates/nginx-configmap.yaml")
  }

  values = [
    file("../simple-explorer/values.yaml")
  ]

  depends_on = [kubernetes_namespace.explorer, helm_release.besu]
}