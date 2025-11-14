resource "azurerm_storage_account" "sa" {
  for_each = var.storage_accounts

  name                     = each.key
  resource_group_name      = var.rg_name
  location                 = var.location
  account_tier             = each.value.tier
  account_replication_type = each.value.replication
}

output "storage_names" {
  value = [for s in azurerm_storage_account.sa : s.name]
}
