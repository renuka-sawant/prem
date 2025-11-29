resource "azurerm_resource_group" "monu_rg" {
  for_each = var.rgvar
  name     = each.value.name
  location = each.value.location

}