variable "prefix" {}
variable "location" {}
variable "rg_name" {}
variable "admin_user" {}
variable "ssh_public_key" {}
variable "vms" {
  description = "VM configuration map"
  type = map(object({
    subnet_id = string
    size      = string
  }))
}
