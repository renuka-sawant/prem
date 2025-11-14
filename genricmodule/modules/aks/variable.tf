variable "aks_clusters" {
  description = "Map of AKS clusters to deploy"
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    dns_prefix          = string
    kubernetes_version  = optional(string)

    default_node_pool = object({
      name                = string
      node_count          = number
      vm_size             = string
      os_disk_size_gb     = number
      enable_auto_scaling = optional(bool)
      min_count           = optional(number)
      max_count           = optional(number)
      node_labels         = optional(map(string))
    })

    identity = optional(object({
      type = string # SystemAssigned / UserAssigned
    }))

    additional_node_pools = optional(list(object({
      name                = string
      vm_size             = string
      node_count          = number
      enable_auto_scaling = optional(bool)
      min_count           = optional(number)
      max_count           = optional(number)
      mode                = optional(string)
      os_disk_size_gb     = optional(number)
      node_labels         = optional(map(string))
    })))

    rbac_enabled     = optional(bool)
    network_plugin   = optional(string)
    network_policy   = optional(string)
    tags             = optional(map(string))
  }))
}

variable "default_tags" {
  description = "Default tags for all AKS clusters"
  type        = map(string)
  default     = {}
}
