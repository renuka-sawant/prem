variable "default_tags" {
  description = "Default tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "bastions" {
  description = "Map of Bastion Host configurations"
  type = map(object({
    name                 = string
    location             = string
    resource_group_name  = string
    public_ip_name       = string
    subnet_id            = string
    copy_paste_enabled   = optional(bool)
    file_copy_enabled    = optional(bool)
    ip_connect_enabled   = optional(bool)
    shareable_link_enabled = optional(bool)
    tunneling_enabled    = optional(bool)
    kerberos_enabled     = optional(bool)
    session_recording_enabled = optional(bool)
    tags                 = optional(map(string))
  }))
}