variable "network_private" {
  type        = bool
  description = "Function App Deployment in Private"
  default     = "false"
}

variable "network_resource_group_name" {
  type        = string
  description = "Vnet Resource Group Name"
  default     = null
}

variable "network_virtual_network_name" {
  type        = string
  description = "VNet Name"
  default     = null
}

variable "network_virtual_network_subnet_name_private_endpoint" {
  type        = string
  description = "SubNet Name for Private Endpoint"
  default     = null
}

variable "network_private_dns_zone_id" {
  type        = string
  description = "Private DNS Zone 'privatelink.vaultcore.azure.net' Id"
  default     = null
}
