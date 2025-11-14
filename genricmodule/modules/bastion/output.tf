output "bastion_ids" {
  description = "The IDs of the Bastion Hosts"
  value       = { for k, v in azurerm_bastion_host.bastion : k => v.id }
}

output "bastion_dns_name" {
  description = "The DNS names of the Bastion Hosts"
  value       = { for k, v in azurerm_bastion_host.bastion : k => v.dns_name }
}

output "public_ip_addresses" {
  description = "The public IP addresses of the Bastion Hosts"
  value       = { for k, v in azurerm_public_ip.bastion : k => v.ip_address }
}

output "public_ip_fqdns" {
  description = "The FQDNs of the public IPs"
  value       = { for k, v in azurerm_public_ip.bastion : k => v.fqdn }
}