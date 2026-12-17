output "subnet_id_private_endpoint" {
  value = try(azurerm_private_endpoint.private_endpoint_key_vault[0].id,
  null)
  description = "Subnet Id used by Key Vault for Private Endpoint"
}

output "private_ip" {
  value = try(azurerm_private_endpoint.private_endpoint_key_vault[0].private_dns_zone_configs[0].record_sets[0].ip_addresses[0],
  null)
  description = "Key Vault Private Inbound Ip"
}
