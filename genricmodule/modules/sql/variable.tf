variable "default_tags" {
  description = "Default tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "sql_servers" {
  description = "Map of SQL Server configurations"
  type = map(object({
    name                         = string
    resource_group_name          = string
    location                     = string
    administrator_login          = string
    administrator_login_password = string
    version                      = optional(string)
    
    databases = optional(map(object({
      collation   = optional(string)
      max_size_gb = optional(number)
      sku_name    = optional(string)
      tags        = optional(map(string))
    })))
    
    firewall_rules = optional(map(object({
      start_ip_address = string
      end_ip_address   = string
    })))
    
    tags = optional(map(string))
  }))
}