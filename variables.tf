variable "subscription_id" {
  type        = string
  description = "Azure subscription used for this lab."
}

variable "location" {
  type        = string
  description = "Azure region. I used eastus because it is cheap and usually has AKS quota."
  default     = "eastus"
}

variable "name_prefix" {
  type        = string
  description = "Short prefix for resource names. Keep it boring."
  default     = "aksplat"
}

variable "kubernetes_version" {
  type        = string
  description = "Leave empty to let Azure pick a supported default."
  default     = null
}

variable "node_count" {
  type        = number
  default     = 1
}

variable "node_vm_size" {
  type        = string
  # Small on purpose. Bump this only if the cluster actually needs it.
  default     = "Standard_B2s"
}

variable "tags" {
  type = map(string)
  default = {
    project = "azure-aks-platform"
    owner   = "iran-ribeiro"
    purpose = "lab"
  }
}
