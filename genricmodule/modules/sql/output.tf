output "sql_server_ids" {
  description = "The IDs of the SQL Servers"
  value       = { for k, v in azurerm_mssql_server.sql : k => v.id }
}

output "sql_server_fqdns" {
  description = "The FQDNs of the SQL Servers"
  value       = { for k, v in azurerm_mssql_server.sql : k => v.fully_qualified_domain_name }
}

output "sql_database_ids" {
  description = "The IDs of the SQL Databases"
  value       = { for k, v in azurerm_mssql_database.sql_db : k => v.id }
}