variable "prefix" {}
variable "location" {}
variable "rg_name" {}
variable "storage_accounts" {
  description = "Map of storage accounts"
  type = map(object({
    tier        = string
    replication = string
  }))
}
