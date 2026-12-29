resource "kubernetes_namespace_v1" "releaseguard" {
  metadata {
    name = var.namespace

    labels = {
      "app.kubernetes.io/part-of"    = "releaseguard"
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }
}

resource "kubernetes_resource_quota_v1" "releaseguard" {
  metadata {
    name      = "releaseguard-quota"
    namespace = kubernetes_namespace_v1.releaseguard.metadata[0].name
  }

  spec {
    hard = {
      pods              = "10"
      "requests.cpu"    = "1500m"
      "requests.memory" = "1Gi"
      "limits.cpu"      = "3"
      "limits.memory"   = "2Gi"
    }
  }
}
