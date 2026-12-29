variable "kubeconfig_path" {
  description = "Path to the local kubeconfig file."
  type        = string
  default     = "~/.kube/config"
}

variable "kubeconfig_context" {
  description = "Kubernetes context Terraform is allowed to manage."
  type        = string
  default     = "kind-releaseguard"
}

variable "namespace" {
  description = "Namespace reserved for ReleaseGuard."
  type        = string
  default     = "releaseguard"
}
