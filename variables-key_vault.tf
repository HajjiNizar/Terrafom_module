variable "resource_group_name" {
  type        = string
  description = "Resource Group Name where deploy Key Vault Name"
}

variable "name" {
  type        = string
  description = "Key Vault Name"
}

variable "sku_name" {
  type        = string
  description = "Key Vault SKU"
  default     = "standard"
}

variable "enabled_for_deployment" {
  type        = bool
  description = "Key Vault Enabled for deployment status"
  default     = false
}

variable "enabled_for_disk_encryption" {
  type        = bool
  description = "Key Vault Enabled for disk enscryption status"
  default     = false
}

variable "enabled_for_template_deployment" {
  type        = bool
  description = "Key Vault Enabled for template deployment status"
  default     = false
}

variable "rbac_authorization_enabled" {
  type        = bool
  description = "Key Vault Enabled for RBAC authorization status"
  default     = true
}

variable "soft_delete_retention_days" {
  type        = number
  description = "Key Vault Soft delete retention in days (from 7 to 30)"
  default     = 7
}

variable "network_acls" {
  type = object(
    {
      bypass                     = optional(string, "None"),
      default_action             = optional(string, "Deny"),
      ip_rules                   = optional(list(string)),
      virtual_network_subnet_ids = optional(list(string))
    }
  )
  description = "Key Vault ACLs. Object with attributes: `bypass`, `default_action`, `ip_rules`, `virtual_network_subnet_ids`. Not set to disable. See https://www.terraform.io/docs/providers/azurerm/r/key_vault.html#bypass for more information."
  default     = null
}

variable "tags" {
  type        = map(any)
  description = "Key Vault Tags"
  default     = null
}

variable "wait_dns_synchronization" {
  type        = bool
  description = "Boolean to wait for dns propagation"
  default     = false
}