variable "keyvaults" {
  description = "Map of Key Vaults to create"
  type = map(object({
    name                       = string
    location                   = string
    resource_group_name        = string
    sku_name                   = string
    tenant_id                  = string
    soft_delete_retention_days = number
    purge_protection_enabled   = bool
    access_policies = optional(list(object({
      tenant_id               = string
      //object_id               = string
      key_permissions         = optional(list(string))
      secret_permissions      = optional(list(string))
      certificate_permissions = optional(list(string))
      storage_permissions     = optional(list(string))
    })))
    secrets = optional(map(string))
    tags    = optional(map(string))
  }))
}

variable "default_tags" {
  description = "Default tags for all resources"
  type        = map(string)
  default     = {}
}
