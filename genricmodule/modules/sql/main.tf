resource "azurerm_mssql_server" "sql" {
  for_each = var.sql_servers

  name                         = each.value.name
  resource_group_name          = each.value.resource_group_name
  location                     = each.value.location
  version                      = lookup(each.value, "version", "12.0")
  administrator_login          = each.value.administrator_login
  administrator_login_password = each.value.administrator_login_password

  tags = merge(var.default_tags, lookup(each.value, "tags", {}))
}

resource "azurerm_mssql_database" "sql_db" {
  for_each = {
    for db in flatten([
      for server_key, server in var.sql_servers : [
        for db_name, db_config in lookup(server, "databases", {}) : {
          server_key   = server_key
          db_name      = db_name
          db_config    = db_config
          server_id    = azurerm_mssql_server.sql[server_key].id
        }
      ]
    ]) : "${db.server_key}-${db.db_name}" => db
  }

  name           = each.value.db_name
  server_id      = each.value.server_id
  collation      = lookup(each.value.db_config, "collation", "SQL_Latin1_General_CP1_CI_AS")
  max_size_gb    = lookup(each.value.db_config, "max_size_gb", 250)
  sku_name       = lookup(each.value.db_config, "sku_name", "S1")
  
  tags = merge(var.default_tags, lookup(each.value.db_config, "tags", {}))
}

resource "azurerm_mssql_firewall_rule" "sql_fw" {
  for_each = {
    for rule in flatten([
      for server_key, server in var.sql_servers : [
        for rule_name, rule_config in lookup(server, "firewall_rules", {}) : {
          server_key   = server_key
          rule_name    = rule_name
          rule_config  = rule_config
          server_id    = azurerm_mssql_server.sql[server_key].id
        }
      ]
    ]) : "${rule.server_key}-${rule.rule_name}" => rule
  }

  name             = each.value.rule_name
  server_id        = each.value.server_id
  start_ip_address = each.value.rule_config.start_ip_address
  end_ip_address   = each.value.rule_config.end_ip_address
}