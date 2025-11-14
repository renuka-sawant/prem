variable "prefix" {}
variable "location" {}
variable "rg_name" {}
variable "vnet_cidr" {}
variable "subnets" {
  description = "Map of subnet_name => CIDR"
  type        = map(string)
}
