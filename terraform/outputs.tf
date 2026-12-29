output "releaseguard_namespace" {
  description = "Namespace prepared for the ReleaseGuard deployment."
  value       = kubernetes_namespace_v1.releaseguard.metadata[0].name
}

output "releaseguard_resource_quota" {
  description = "Resource quota applied to the ReleaseGuard namespace."
  value       = kubernetes_resource_quota_v1.releaseguard.spec[0].hard
}
