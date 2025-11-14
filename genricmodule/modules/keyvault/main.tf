# -------------------
# Create multiple Key Vaults
# -------------------
resource "azurerm_key_vault" "this" {
  for_each = var.keyvaults

  name                        = each.value.name
  location                    = each.value.location
  resource_group_name         = each.value.resource_group_name
  sku_name                    = each.value.sku_name
  tenant_id                   = each.value.tenant_id
  soft_delete_retention_days  = each.value.soft_delete_retention_days
  purge_protection_enabled    = each.value.purge_protection_enabled

  # Optional access policies using dynamic blocks
 /* dynamic "access_policy" {
    for_each = lookup(each.value, "access_policies", [])
    content {
      tenant_id = access_policy.value.tenant_id
      object_id = access_policy.value.object_id

      key_permissions         = lookup(access_policy.value, "key_permissions", [])
      secret_permissions      = lookup(access_policy.value, "secret_permissions", [])
      certificate_permissions = lookup(access_policy.value, "certificate_permissions", [])
      storage_permissions     = lookup(access_policy.value, "storage_permissions", [])
    }
  }

  tags = merge(var.default_tags, lookup(each.value, "tags", {}))*/
}

# -------------------
# Optional: Create secrets dynamically inside each Key Vault
# -------------------
locals {
  kv_secrets = merge(flatten([
    for kv_name, kv in var.keyvaults : [
      for secret_name, secret_value in lookup(kv, "secrets", {}) : {
        "${kv_name}-${secret_name}" = {
          kv_name = kv_name
          name    = secret_name
          value   = secret_value
        }
      }
    ]
  ])...)
}
resource "azurerm_key_vault_secret" "secrets" {
  for_each = local.kv_secrets

  name         = each.value.name
  value        = each.value.value
  key_vault_id = azurerm_key_vault.this[each.value.kv_name].id
}


