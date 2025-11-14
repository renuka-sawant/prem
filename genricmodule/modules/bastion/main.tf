resource "azurerm_public_ip" "bastion" {
  for_each = var.bastions

  name                = each.value.public_ip_name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = merge(var.default_tags, lookup(each.value, "tags", {}))
}

resource "azurerm_bastion_host" "bastion" {
  for_each = var.bastions

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name

  ip_configuration {
    name                 = "configuration"
    subnet_id            = each.value.subnet_id
    public_ip_address_id = azurerm_public_ip.bastion[each.key].id
  }

  copy_paste_enabled           = lookup(each.value, "copy_paste_enabled", true)
  file_copy_enabled            = lookup(each.value, "file_copy_enabled", false)
  ip_connect_enabled           = lookup(each.value, "ip_connect_enabled", false)
  shareable_link_enabled       = lookup(each.value, "shareable_link_enabled", false)
  tunneling_enabled            = lookup(each.value, "tunneling_enabled", false)
  kerberos_enabled             = lookup(each.value, "kerberos_enabled", false)
 // session_recording_enabled    = lookup(each.value, "session_recording_enabled", false)

  tags = merge(var.default_tags, lookup(each.value, "tags", {}))
}